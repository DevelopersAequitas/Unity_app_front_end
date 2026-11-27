# Peers Unity — Facebook Auth Backend Requirements & API Contract

**Meta App:** Peers Unity Login  
**Meta App ID:** `1149324997500029`  
**Meta Client Token:** `3a04a6596793f68e51158cd6082acaa4`  
**App Mode:** Development (`public_profile` and `email` configured as Ready for testing)  
**Target Codebase:** Laravel backend (`unity-app-new`) + Flutter client (`unity_app`)

> **Important:** The separate **Message Sender** Meta app (used for WhatsApp OTP/notifications) must remain completely untouched. Facebook Login uses its own App ID (`1149324997500029`) and App Secret.

---

## 1. Environment Variables (`.env`)

Copy the **App Secret** for **Peers Unity Login** from Meta Developer Console (**App Settings → Basic → App Secret**) on a machine with admin access — never commit it to Git or mobile builds:

```env
FACEBOOK_CLIENT_ID=1149324997500029
FACEBOOK_CLIENT_SECRET=<COPY_FROM_META_APP_SETTINGS_BASIC>
FACEBOOK_CLIENT_TOKEN=3a04a6596793f68e51158cd6082acaa4
FACEBOOK_GRAPH_VERSION=v19.0
```

---

## 2. Meta App & Mobile Identifiers Reference

| Platform | Variant | Identifier | Extra Values Needed in Meta Console |
| :--- | :--- | :--- | :--- |
| **Android** | Prod | `com.peers.peersunity` | Class: `com.peers.peersunity.MainActivity`<br>Release Key Hash: `gRNHLG3XD3UZrnpqJyovCR/SEk4=` |
| **Android** | Dev | `com.peers.peersunity.dev` | Class: `com.peers.peersunity.MainActivity`<br>Debug Key Hash: `6SvEXhbBAtUXV5zpPLsp4gosr1s=` |
| **iOS** | Prod | `com.brapps.pgu` | URL Scheme: `fb1149324997500029` |
| **iOS** | Dev | `com.brapps.pgu.dev` | URL Scheme: `fb1149324997500029` |

*(If Google Play App Signing is enabled on Play Console, convert the Play Console App Signing SHA-1 to Base64 and add that Key Hash to Meta Console alongside `gRNHLG3XD3UZrnpqJyovCR/SEk4=`.)*

---

## 3. API Endpoint & Request/Response Contract

### Endpoint
`POST /api/v1/auth/facebook/login`

*(Matches Flutter `ApiEndpoints.facebookLogin = '/auth/facebook/login'` in `lib/core/constants/api_endpoints.dart`.)*

### Request Payload (Sent by `AuthRemoteDataSourceImpl.loginWithFacebook`)

```json
{
  "access_token": "<classic_oauth_token_or_ios_limited_oidc_jwt>",
  "token_type": "classic",
  "nonce": null,
  "facebook_id": "10229384756123456",
  "email": "user@example.com",
  "name": "Aarav Patel",
  "first_name": "Aarav",
  "last_name": "Patel",
  "photo_url": "https://platform-lookaside.fbsbx.com/...",
  "dob": "1994-08-19",
  "location": "Bengaluru, India",
  "address": "Bengaluru, India",
  "device_token": "<fcm_device_token>",
  "platform": "mobile"
}
```

| Field | Type | Required | Notes |
| :--- | :--- | :--- | :--- |
| `access_token` | `string` | **Yes** | Classic OAuth Access Token (Android / Classic iOS) OR OIDC JWT (iOS Limited Login). |
| `token_type` | `string` | Optional | `"classic"` (default if omitted) or `"limited"` (iOS Limited Login from `flutter_facebook_auth` `AccessTokenType`). |
| `nonce` | `string\|null` | Conditional | Present when `token_type === "limited"`. Must match the JWT `nonce` claim when verifying OIDC ID token. |
| `facebook_id` | `string` | Optional | Client-observed FB user ID; backend MUST verify authoritative `id`/`sub` from token. |
| `email` | `string` | Optional | Client-observed email (may be empty if user signed up on FB with phone only or declined `email`). |
| `name`, `first_name`, `last_name` | `string` | Optional | Profile display/split names. |
| `photo_url` | `string` | Optional | Facebook profile image URL (400px). |
| `dob` | `string` | Optional | Normalized `YYYY-MM-DD` (only present when `user_birthday` scope is enabled + granted + full year returned). |
| `location`, `address` | `string` | Optional | Facebook city/region name e.g. `"Bengaluru, India"` (only present when `user_location` scope is enabled + granted). |
| `device_token` | `string` | Optional | FCM push token. |
| `platform` | `string` | Optional | `"mobile"`. |

### Response Payload (Expected by `AuthResponseModel.fromJson` & `UserModel.fromJson`)

**HTTP `200 OK`** (both existing users and newly created social users):

```json
{
  "success": true,
  "message": "Authenticated successfully",
  "data": {
    "token": "<laravel_sanctum_bearer_token>",
    "user": {
      "id": "9d8a1f20-...",
      "email": "user@example.com",
      "phone": "+919876543210",
      "name": "Aarav Patel",
      "display_name": "Aarav Patel",
      "first_name": "Aarav",
      "last_name": "Patel",
      "avatar_url": "https://...",
      "life_impacted_count": 0,
      "coins_balance": 0
    }
  }
}
```

#### How Flutter Routes Based on `data.user.phone`
1. **Existing user with `phone` populated:** Flutter stores `data.token`, triggers `AuthCheckRequested`, and navigates directly to Home (`AppRoutes.home`).
2. **New user (or existing social user without `phone`):** Return `success: true`, `data.token`, and `data.user` with `phone: null` (or `""`). Flutter persists the Sanctum token and navigates to `SocialRegistrationScreen`, which collects any missing onboarding steps:
   - Step 1: Birthday (`dob`) — **automatically skipped** if `SocialAuthUser.dob` was already received from Facebook!
   - Step 2–3: Mobile number & WhatsApp OTP verification (`POST /user/profile` saves `phone`, `dob`, `location`, `address`)
   - Step 4: Company details (`company_name`, `website`)
   - Step 5: Business Category & Referral Code

**Error Response (`401 Unauthorized` / `422 Unprocessable Entity`):**
```json
{
  "success": false,
  "message": "Invalid or expired Facebook token."
}
```

---

## 4. Server-Side Token Verification (Dual Path)

The Laravel service must support **both** `classic` tokens and iOS `limited` OIDC JWT tokens.

### Path A: Classic OAuth Token (`token_type === "classic"` or omitted)
1. **Verify token ownership & expiry via `debug_token`:**
   ```http
   GET https://graph.facebook.com/debug_token
     ?input_token={access_token}
     &access_token={FACEBOOK_CLIENT_ID}|{FACEBOOK_CLIENT_SECRET}
   ```
   Verify:
   - `data.is_valid === true`
   - `(string) data.app_id === "1149324997500029"`
   - If `data.expires_at > 0`, verify `data.expires_at > now()->timestamp`
2. **Fetch authoritative user profile from Graph API:**
   ```http
   GET https://graph.facebook.com/v19.0/me
     ?fields=id,name,first_name,last_name,email,picture.width(400),birthday,location
     &access_token={access_token}
   ```
   - Requesting `birthday` and `location` in `fields` is safe even when the token only holds `public_profile` and `email`: Graph API simply omits fields whose permissions were not granted.
   - Verify returned `id` matches `data.user_id` from `debug_token`.

### Path B: iOS Limited Login OIDC JWT (`token_type === "limited"`)
> Graph API (`/me`) and `/debug_token` **do NOT work** for iOS Limited Login tokens when ATT permission is denied on iOS 14.5+. Verification must be done via OIDC JWT signature + claims.

1. Fetch & cache Meta JWKS keys (e.g., 1–6h cache with fallback refresh on unknown `kid`):
   `GET https://www.facebook.com/.well-known/oauth/openid/jwks/`
2. Decode JWT header (`kid`, `alg: RS256`), verify signature using the matching public JWK (`firebase/php-jwt` or `lcobucci/jwt`).
3. Validate JWT claims (confirm exact claim names against Meta's Limited Login documentation):
   - `iss` === `"https://www.facebook.com"`
   - `aud` === `"1149324997500029"`
   - `exp` > `now()->timestamp`
   - `nonce`: if client passed non-empty `nonce`, confirm `claims['nonce'] === $request->nonce`
4. Extract identity & profile claims from the verified JWT:
   - `sub` → authoritative `facebook_id`
   - `name`, `given_name`, `family_name` → name fields
   - `email` → verified email (if present)
   - `picture` → avatar URL (if present)
   - *(Note: Limited Login OIDC tokens generally do NOT carry `birthday` or `location`.)*

---

## 5. Profile Fields & Permission Mapping

| Target Field | Facebook Source | Backend Storage & Parsing Rules |
| :--- | :--- | :--- |
| **Facebook ID** | Graph `id` / JWT `sub` | Store in `users.facebook_id` (indexed). |
| **Name** | Graph `name`, `first_name`, `last_name` (or JWT `name`, `given_name`, `family_name`) | Store `name`, `first_name`, `last_name`, `display_name` (split `name` on whitespace if `first_name`/`last_name` are omitted). |
| **Profile Image** | Graph `picture.data.url` / JWT `picture` / `photo_url` | Download or store URL into `avatar_url` / profile photo only if user has no custom uploaded avatar yet. Note: Facebook CDN URLs (`platform-lookaside.fbsbx.com`) can expire over time — downloading to S3/GCS or refreshing on login is recommended. |
| **Email** | Graph `email` / JWT `email` | May be `null` if Facebook account has no verified email or user toggled off email sharing. Do not fail login solely for missing email unless business rules forbid email-less temp accounts; let `SocialRegistrationScreen` collect/verify phone (and allow profile email update later). |
| **Date of Birth (`dob`)** | Graph `birthday` / request `dob` | Requires `user_birthday` scope. Facebook returns `MM/DD/YYYY`, `MM/DD`, or `YYYY`. **Only** convert full `MM/DD/YYYY` (e.g. `08/19/1994` → `1994-08-19`); ignore partial dates (`MM/DD` or `YYYY`). |
| **Location / Address** | Graph `location.name` / request `location`, `address` | Requires `user_location` scope. Facebook returns **city/country string** only (e.g., `"Mumbai, India"`), NOT street-level address. Parse into `location` / `city` / `address` as appropriate without overwriting existing complete addresses. |

### Important Note on `user_birthday` and `user_location`
1. Currently, **Peers Unity Login** in Meta Console has **only** `public_profile` and `email` enabled.
2. In Flutter (`lib/features/auth/presentation/utils/social_auth_helper.dart`), `_requestExtendedFacebookScopes` is set to `false` so users are NOT blocked by Meta's `Invalid Scopes: user_birthday, user_location` error during testing.
3. To collect `dob` and `location` directly from Facebook:
   - Add `user_birthday` and `user_location` permissions under **Use Cases → Customize (Facebook Login)** in Meta Developer Console (and submit both alongside `public_profile` and `email` for **App Review** before switching the app to **Live**).
   - Flip `_requestExtendedFacebookScopes = true` in `SocialAuthHelper`.

---

## 6. User Lookup, Account Linking & Profile Update Rules

1. **Lookup Priority:**
   1. Find user by `facebook_id = $verifiedFbId`.
   2. Else if verified `email` is non-empty, find user by `email` and link `facebook_id = $verifiedFbId`.
   3. Else create a new user with `facebook_id`, verified profile fields, and a Sanctum token.
2. **Non-Destructive Sync on Existing Users:**
   - Never overwrite an already-populated `name`, custom uploaded `avatar_url`, `dob`, `phone`, or street `address` with Facebook values on subsequent logins — only backfill empty columns.
3. **Ensure `POST /api/v1/user/profile` (and `PUT /api/v1/profile`) accepts optional onboarding backfill fields from `SocialRegistrationScreen`:**
   - `phone` / `mobile`, `phone_verification_token`
   - `dob` (`YYYY-MM-DD`)
   - `location`, `address`
   - `company_name`, `website`, `main_business_category_id`, `business_category_id`, `other_category_name`, `referral_code`

---

## 7. Meta Compliance & Go-Live Checklist

Before switching **Peers Unity Login** (`1149324997500029`) from **Development** to **Live**:

- [ ] **Android Platform Registered in Meta Console:** package `com.peers.peersunity` (+ `.dev`), class `com.peers.peersunity.MainActivity`, release/debug key hashes added.
- [ ] **iOS Platform Registered in Meta Console:** bundle ID `com.brapps.pgu` (+ `.dev`).
- [ ] **Meta App Basic Settings Complete:** Peers Unity Privacy Policy URL, User Data Deletion URL (or Laravel Data Deletion Callback `POST /api/v1/auth/facebook/data-deletion` returning `{ "url": "...", "confirmation_code": "..." }`), 1024×1024 icon, App Category.
- [ ] **Testers Added (while in Development):** Add developer/QA Facebook accounts under **App Roles → Roles** so others can test before App Review.
- [ ] **App Review Submitted & Approved:** Submit `public_profile`, `email` (plus `user_birthday` & `user_location` if enabled).
