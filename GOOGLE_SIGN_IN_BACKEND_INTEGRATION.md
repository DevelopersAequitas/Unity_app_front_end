# Peers Unity — Google Sign-In Direct Backend Integration (No Firebase Middleware)

This document provides complete instructions and ready-to-use PHP / Laravel code for verifying Google Sign-In directly on your backend without any Firebase middleware.

---

## 1. Flow Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                       Flutter App                           │
│  (google_sign_in package - prompts native Google account)   │
└──────────────────────────────┬──────────────────────────────┘
                               │
                               │ 1. User selects Google account
                               │ 2. App receives Google ID Token
                               ▼
┌─────────────────────────────────────────────────────────────┐
│             POST /api/v1/auth/google/login                  │
│       Payload: { id_token, email, name, photo_url }         │
└──────────────────────────────┬──────────────────────────────┘
                               │
                               │ 3. Direct verification call
                               ▼
┌─────────────────────────────────────────────────────────────┐
│                 Google OAuth2 Tokeninfo API                 │
│        https://oauth2.googleapis.com/tokeninfo              │
│       (Validates signature, audience, and email)            │
└──────────────────────────────┬──────────────────────────────┘
                               │
                               │ 4. Verified payload { sub, email, name, picture }
                               ▼
┌─────────────────────────────────────────────────────────────┐
│                     Laravel Backend                         │
│  - Finds or creates user by email / google_id               │
│  - Issues Peers Unity JWT Bearer session token              │
└─────────────────────────────────────────────────────────────┘
```

---

## 2. API Contract Specification

### Endpoint
- **URL:** `POST /api/v1/auth/google/login`
- **Authentication:** Public
- **Headers:**
  ```http
  Content-Type: application/json
  Accept: application/json
  ```

### Request Payload Sent by Flutter App
```json
{
  "id_token": "eyJhbGciOiJSUzI1NiIsImtpZCI6Ij...",
  "access_token": "ya29.a0AfH6SMB...",
  "server_auth_code": "4/0AVMBs8...",
  "email": "sarah.connor@example.com",
  "name": "Sarah Connor",
  "photo_url": "https://lh3.googleusercontent.com/a/ACg8oc...",
  "device_token": "fcm_token_optional",
  "platform": "mobile"
}
```

---

## 3. Laravel Implementation

### Step 1: Add Route in `routes/api.php`
```php
use App\Http\Controllers\Api\AuthController;

Route::prefix('v1/auth')->group(function () {
    Route::post('/google/login', [AuthController::class, 'googleLogin']);
});
```

---

### Step 2: Verification Controller Logic (Zero External Dependencies)

Using Laravel's built-in `Http` facade (calls Google's official public `tokeninfo` endpoint):

```php
namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Validator;

class AuthController extends Controller
{
    public function googleLogin(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'id_token' => 'required|string',
            'email'    => 'nullable|email',
            'name'     => 'nullable|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status'  => false,
                'message' => 'Validation error',
                'errors'  => $validator->errors(),
            ], 422);
        }

        $idToken = $request->input('id_token');

        // 1. Verify ID Token directly with Google's public endpoint
        $googleResponse = Http::get('https://oauth2.googleapis.com/tokeninfo', [
            'id_token' => $idToken,
        ]);

        if ($googleResponse->failed()) {
            return response()->json([
                'status'  => false,
                'message' => 'Invalid or expired Google token.',
            ], 401);
        }

        $googlePayload = $googleResponse->json();

        // 2. Extract verified Google data
        $googleId = $googlePayload['sub'] ?? null;
        $email    = $googlePayload['email'] ?? $request->input('email');
        $name     = $googlePayload['name'] ?? $request->input('name', 'Google Member');
        $avatar   = $googlePayload['picture'] ?? $request->input('photo_url');

        if (!$email) {
            return response()->json([
                'status'  => false,
                'message' => 'Could not retrieve email from Google credential.',
            ], 400);
        }

        // 3. Find or Create user immediately in database
        $user = User::where('google_id', $googleId)
                    ->orWhere('email', $email)
                    ->first();

        $isNewUser = false;

        if (!$user) {
            // Create user account immediately so their details are captured even if they drop off
            $user = User::create([
                'name'      => $name,
                'email'     => $email,
                'google_id' => $googleId,
                'avatar'    => $avatar,
                'status'    => 'active',
                'password'  => bcrypt(str()->random(24)),
            ]);
            $isNewUser = true;
        } else if (empty($user->google_id) && $googleId) {
            $user->google_id = $googleId;
            $user->save();
        }

        // Generate user's auth token (Sanctum / JWT / Passport)
        $token = $user->createToken('peers-unity-mobile')->plainTextToken;

        return response()->json([
            'status'  => true,
            'message' => $isNewUser ? 'Account created via Google.' : 'Login successful.',
            'data'    => [
                'token'       => $token,
                'is_new_user' => $isNewUser || empty($user->phone),
                'user'        => [
                    'id'        => $user->id,
                    'name'      => $user->name,
                    'email'     => $user->email,
                    'phone'     => $user->phone,
                    'avatar'    => $user->avatar ?? $avatar,
                    'status'    => $user->status ?? 'active',
                    'is_member' => (bool)($user->is_member ?? false),
                ],
            ],
        ], 200);
    }
}
```

---

### Step 3: Alternative Verification using `google/apiclient` (Optional)

If your Laravel project already has `composer require google/apiclient`:

```php
use Google_Client;

$client = new Google_Client([
    'client_id' => config('services.google.client_id'),
]);

$payload = $client->verifyIdToken($idToken);

if ($payload) {
    $googleId = $payload['sub'];
    $email    = $payload['email'];
    $name     = $payload['name'];
    $avatar   = $payload['picture'];
} else {
    return response()->json(['status' => false, 'message' => 'Invalid Google Token'], 401);
}
```

---

## 4. Mobile Device SHA-1 Registration (One-Time Prerequisite)

Google Play Services on Android validates that the calling app matches the registered SHA-1 fingerprint before giving the token to the app.

### Your Debug SHA-1 Fingerprint:
```text
E9:2B:C4:5E:16:C1:02:D5:17:57:9C:E9:3C:BB:29:E2:0A:2C:AF:5B
```

### Steps to Register in Google Cloud Console:
1. Open [Google Cloud Console Credentials](https://console.cloud.google.com/apis/credentials).
2. Select project **`peers-global-app`**.
3. Under **OAuth 2.0 Client IDs**, ensure an **Android** client ID exists for:
   - Package name: **`com.peers.peersunity.dev`**
   - SHA-1 Certificate Fingerprint: `E9:2B:C4:5E:16:C1:02:D5:17:57:9C:E9:3C:BB:29:E2:0A:2C:AF:5B`
4. Click **Save**.
