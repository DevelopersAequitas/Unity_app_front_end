# Peers Unity — Authentication, Registration & Onboarding API Contract

## 1. Overview & Protocol Specification

All API endpoints adhere to standard REST conventions over HTTPS:
- **Base URLs:**
  - Production: `https://peersunity.com/api/v1`
  - Staging / Development: `https://dev.peersunity.com/api/v1`
- **Standard Headers:**
  - `Accept: application/json`
  - `Content-Type: application/json`
  - `Authorization: Bearer <JWT_ACCESS_TOKEN>` (for protected endpoints)
- **Standard Success Response Format:**
  ```json
  {
    "status": true,
    "message": "Operation completed successfully.",
    "data": { ... }
  }
  ```
- **Standard Error Response Format:**
  ```json
  {
    "status": false,
    "message": "Human-readable explanation of error.",
    "error_code": "ERROR_CODE_STRING",
    "errors": {
      "field_name": ["Specific validation message."]
    }
  }
  ```

---

## 2. Authentication & Social Identity Endpoints

### 2.1 Google Sign-In & Verification

- **Endpoint:** `POST /auth/social/google`
- **Auth:** Public
- **Description:** Verifies Google ID Token or Access Token and server-side checks with Google OAuth2 APIs. If user exists, returns session token and profile. If user is new, returns temporary token or existing=false flag to proceed with birthday, mobile & onboarding.

#### Request
```json
{
  "id_token": "eyJhbGciOiJSUzI1NiIsImtpZCI6Ij...",
  "access_token": "ya29.a0AfH6SMB...",
  "google_id": "104928472910482019482",
  "email": "sarah.connor@example.com",
  "name": "Sarah Connor",
  "photo_url": "https://lh3.googleusercontent.com/a/ACg8oc..."
}
```

#### Response: Existing User (Login Succeeded)
- **Status:** `200 OK`
```json
{
  "status": true,
  "message": "Authenticated successfully with Google.",
  "data": {
    "is_new_user": false,
    "token": "382|aBcDeFgHiJkLmNoPqRsTuVwXyZ1234567890",
    "user": {
      "id": "142",
      "first_name": "Sarah",
      "last_name": "Connor",
      "email": "sarah.connor@example.com",
      "phone": "+919876543210",
      "avatar": "https://lh3.googleusercontent.com/a/ACg8oc...",
      "company_name": "Cyberdyne Systems",
      "designation": "Operations Director",
      "sector_id": 3,
      "has_seen_first_registration_paywall": 1,
      "onboarding_completed": 1
    }
  }
}
```

#### Response: New Social User (Needs Birthday & WhatsApp OTP)
- **Status:** `200 OK`
```json
{
  "status": true,
  "message": "Google authentication validated. Profile completion required.",
  "data": {
    "is_new_user": true,
    "google_id": "104928472910482019482",
    "email": "sarah.connor@example.com",
    "first_name": "Sarah",
    "last_name": "Connor",
    "photo_url": "https://lh3.googleusercontent.com/a/ACg8oc..."
  }
}
```

---

### 2.2 Facebook Login & Verification

- **Endpoint:** `POST /auth/social/facebook`
- **Auth:** Public
- **Description:** Verifies Facebook access token against Meta Graph API (`/me?fields=id,name,email,picture`).

#### Request
```json
{
  "access_token": "EAAGNO...ZDZD",
  "facebook_id": "102847104920481",
  "email": "john.doe@example.com",
  "name": "John Doe",
  "photo_url": "https://platform-lookaside.fbsbx.com/platform/profilepic/..."
}
```

#### Response: Existing User
- **Status:** `200 OK` (Same payload structure as 2.1)

#### Response: New User
- **Status:** `200 OK` (Same payload structure as 2.1)

---

### 2.3 Existing LinkedIn OAuth Login

- **Endpoint:** `POST /auth/social/linkedin`
- **Auth:** Public
- **Description:** Preserves existing LinkedIn code exchange & verification.

---

## 3. Phone Verification via WhatsApp / SMS

### 3.1 Request WhatsApp OTP

- **Endpoint:** `POST /auth/register/phone/request-otp`
- **Auth:** Public
- **Description:** Delivers a secure OTP to the user's mobile number via WhatsApp (or SMS fallback). Rate limited to 1 request per 30 seconds.

#### Request
```json
{
  "country_code": "+91",
  "phone": "9876543210"
}
```

#### Response: Success
- **Status:** `200 OK`
```json
{
  "status": true,
  "message": "Verification code sent successfully via WhatsApp.",
  "data": {
    "phone": "+919876543210",
    "channel": "whatsapp",
    "expires_in_seconds": 300,
    "resend_available_in_seconds": 30
  }
}
```

#### Response: Rate Limited
- **Status:** `429 Too Many Requests`
```json
{
  "status": false,
  "message": "Too many OTP requests. Please wait 24 seconds before trying again.",
  "error_code": "OTP_RATE_LIMITED",
  "retry_after": 24
}
```

---

### 3.2 Verify WhatsApp OTP

- **Endpoint:** `POST /auth/register/phone/verify-otp`
- **Auth:** Public
- **Description:** Validates the OTP. On success, issues a temporary `phone_verification_token` with a 15-minute validity window. This token is required to finalize user registration.

#### Request
```json
{
  "country_code": "+91",
  "phone": "9876543210",
  "otp": "48192"
}
```

#### Response: Success
- **Status:** `200 OK`
```json
{
  "status": true,
  "message": "Phone number verified successfully.",
  "data": {
    "phone_verification_token": "pv_tok_9f81a7b2c4e6d3a81234567890abcdef",
    "phone": "+919876543210",
    "expires_in_seconds": 900
  }
}
```

#### Response: Invalid / Expired OTP
- **Status:** `422 Unprocessable Entity`
```json
{
  "status": false,
  "message": "The verification code is incorrect or has expired.",
  "error_code": "INVALID_OTP"
}
```

---

## 4. User Registration Endpoints

### 4.1 Manual Registration (Complete Account Creation)

- **Endpoint:** `POST /auth/register`
- **Auth:** Public
- **Description:** Commits user registration into the database. Requires valid `phone_verification_token` from Step 3.2. User is NOT committed to active database before phone is verified.

#### Request
```json
{
  "first_name": "Aarav",
  "last_name": "Patel",
  "email": "aarav.patel@example.com",
  "phone": "+919876543210",
  "phone_verification_token": "pv_tok_9f81a7b2c4e6d3a81234567890abcdef",
  "dob": "1994-06-15",
  "password": "TemporarySecurePassword123!"
}
```

#### Response: Success
- **Status:** `201 Created`
```json
{
  "status": true,
  "message": "Registration successful. Please complete your company onboarding.",
  "data": {
    "token": "415|xY9Z8a7B6c5D4e3F2g1H...",
    "user": {
      "id": "158",
      "first_name": "Aarav",
      "last_name": "Patel",
      "email": "aarav.patel@example.com",
      "phone": "+919876543210",
      "dob": "1994-06-15",
      "is_phone_verified": 1,
      "has_seen_first_registration_paywall": 0,
      "onboarding_completed": 0
    }
  }
}
```

---

### 4.2 Social Registration Finalization

- **Endpoint:** `POST /auth/register/social-complete`
- **Auth:** Public or Bearer Token
- **Description:** Finalizes new social user account after phone OTP verification.

#### Request
```json
{
  "provider": "google",
  "provider_user_id": "104928472910482019482",
  "email": "sarah.connor@example.com",
  "first_name": "Sarah",
  "last_name": "Connor",
  "dob": "1995-04-12",
  "phone": "+919876543210",
  "phone_verification_token": "pv_tok_9f81a7b2c4e6d3a81234567890abcdef",
  "photo_url": "https://lh3.googleusercontent.com/a/ACg8oc..."
}
```

#### Response: Success
- **Status:** `201 Created` (Returns session `token` and initialized `user` entity).

---

## 5. Company & Business Sectors Endpoints

### 5.1 Fetch 18 Main Sectors

- **Endpoint:** `GET /business-categories/main`
- **Auth:** Public or Bearer Token
- **Description:** Returns the 18 official Peers Global industry sectors.

#### Response: Success
- **Status:** `200 OK`
```json
{
  "status": true,
  "message": "Main business categories retrieved successfully.",
  "data": [
    {
      "id": 1,
      "name": "Manufacturing & Engineering",
      "slug": "manufacturing-engineering",
      "icon": "https://peersunity.com/assets/icons/manufacturing.png"
    },
    {
      "id": 2,
      "name": "Real Estate, Construction & Infrastructure",
      "slug": "real-estate-construction",
      "icon": "https://peersunity.com/assets/icons/real-estate.png"
    },
    {
      "id": 3,
      "name": "Technology, IT & Digital Services",
      "slug": "technology-it",
      "icon": "https://peersunity.com/assets/icons/tech.png"
    },
    {
      "id": 18,
      "name": "Franchise & Licensing",
      "slug": "franchise-licensing",
      "icon": "https://peersunity.com/assets/icons/franchise.png"
    }
  ]
}
```

---

### 5.2 Fetch Subcategories for a Sector

- **Endpoint:** `GET /business-categories/sub/{main_category_id}`
- **Auth:** Public or Bearer Token
- **Parameters:** `main_category_id` (integer)

#### Response: Success
- **Status:** `200 OK`
```json
{
  "status": true,
  "message": "Subcategories retrieved successfully.",
  "data": [
    {"id": 101, "name": "Software Development & SaaS"},
    {"id": 102, "name": "Artificial Intelligence & Data Analytics"},
    {"id": 103, "name": "Cloud Infrastructure & Cybersecurity"}
  ]
}
```

---

### 5.3 Save Company & Onboarding Profile

- **Endpoint:** `POST /profile/update`
- **Auth:** `Bearer <JWT_ACCESS_TOKEN>`
- **Description:** Stores company details, designation, sector ID, and optional business category ID. Sets `onboarding_completed = 1`.

#### Request
```json
{
  "company_name": "Apex Innovations Pvt Ltd",
  "designation": "Founder & Managing Director",
  "sector_id": 3,
  "business_category_id": 101
}
```

#### Response: Success
- **Status:** `200 OK`
```json
{
  "status": true,
  "message": "Profile updated successfully.",
  "data": {
    "id": "158",
    "company_name": "Apex Innovations Pvt Ltd",
    "designation": "Founder & Managing Director",
    "sector_id": 3,
    "business_category_id": 101,
    "onboarding_completed": 1
  }
}
```

---

## 6. First-Registration Paywall Tracking Endpoints

### 6.1 Check First-Registration Paywall Status

- **Endpoint:** `GET /user/first-registration-paywall-status`
- **Auth:** `Bearer <JWT_ACCESS_TOKEN>`
- **Description:** Returns whether the first-registration paywall has already been presented for this user account.

#### Response: Success
- **Status:** `200 OK`
```json
{
  "status": true,
  "data": {
    "has_seen_first_registration_paywall": false,
    "should_show_paywall": true
  }
}
```

---

### 6.2 Mark First-Registration Paywall Presented

- **Endpoint:** `POST /user/first-registration-paywall-status`
- **Auth:** `Bearer <JWT_ACCESS_TOKEN>`
- **Description:** Permanently flags on the backend database that this user has viewed the paywall. Even if the user reinstalls the app or clears cache, they will never see this paywall again upon login.

#### Request
```json
{
  "presented": true
}
```

#### Response: Success
- **Status:** `200 OK`
```json
{
  "status": true,
  "message": "First-registration paywall presentation status recorded.",
  "data": {
    "has_seen_first_registration_paywall": true,
    "shown_at": "2026-11-21T18:30:00Z"
  }
}
```
