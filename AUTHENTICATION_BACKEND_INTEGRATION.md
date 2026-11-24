# Peers Unity — PHP Backend Integration Documentation

## 1. Executive Architecture Overview

This document specifies the exact PHP backend architecture, existing endpoints reused, and newly introduced endpoints required to power the upgraded Peers Unity Authentication, Registration, Social Login, Multi-step OTP Verification, Company/Sector Onboarding, and First-Registration Paywall flow.

The PHP backend serves as the single source of truth for user authentication, provider credential verification, session issuance (JWT access & refresh tokens), and subscription entitlements.

---

## 2. Existing Endpoints Inspected & Reused

| Endpoint Path | HTTP Method | Auth Level | Purpose | Status in Upgrade |
|---|---|---|---|---|
| `/auth/login` | POST | Public | Email / Password login | **Reused** for returning users accessing the login flow. |
| `/auth/request-otp` | POST | Public | Request SMS / Email login OTP | **Reused** in standard login flow. |
| `/auth/verify-otp` | POST | Public | Verify SMS / Email login OTP | **Reused** in standard login flow. |
| `/auth/request-whatsapp-otp` | POST | Public | Request WhatsApp login OTP | **Reused** in standard login flow. |
| `/auth/verify-whatsapp-otp` | POST | Public | Verify WhatsApp login OTP | **Reused** in standard login flow. |
| `/auth/register` | POST | Public (with verified phone token) | Creates new user record | **Reused** at conclusion of Step 4 (Phone OTP). |
| `/auth/register/phone/request-otp` | POST | Public | Sends WhatsApp OTP during registration | **Reused** in Step 3 of manual & social registration. |
| `/auth/register/phone/verify-otp` | POST | Public | Verifies OTP and returns `phone_verification_token` | **Reused** in Step 4 of manual & social registration. |
| `/auth/linkedin/url` | GET | Public | Generates OAuth authorization URL | **Reused** for LinkedIn Continue option. |
| `/auth/linkedin/profile` | GET | Public | Resolves LinkedIn authorization code to user profile | **Reused** to detect `is_registered` and pre-fill details. |
| `/auth/linkedin/login` | POST | Public | Authenticates existing linked LinkedIn user | **Reused** for existing LinkedIn accounts. |
| `/auth/linkedin/register` | POST | Public | Completes LinkedIn registration | **Reused** as backend registration fallback. |
| `/business-categories/main` | GET | Public / Bearer | Retrieves the 18 official industry sectors | **Reused** in Step 2 of Company Onboarding. |
| `/business-categories/{id}` | GET | Public / Bearer | Retrieves subcategories hierarchy for chosen sector | **Reused** in Step 3 of Company Onboarding. |
| `/user/profile` | POST | Bearer JWT | Updates authenticated user profile details | **Reused** to persist company name, sector, and business category. |
| `/membership/plans` | GET | Bearer JWT | Retrieves active subscription packages for paywall | **Reused** by `MembershipPaywallScreen`. |

---

## 3. New & Extended Social Authentication Endpoints

### 3.1 Google Authentication (`POST /auth/google/login` & `POST /auth/google/verify`)

#### Purpose
Verifies the client-side Google OAuth credential (`id_token` and optional `server_auth_code`), verifies token audience and cryptographic signature with Google's public keys (`https://www.googleapis.com/oauth2/v3/certs`), retrieves the verified Google Subject ID (`sub`), email, and profile name, looks up existing linked accounts, and either issues an active session or prompts client-side onboarding.

#### Request Headers
```http
Content-Type: application/json
Accept: application/json
X-App-Platform: android | ios
X-App-Version: 2.0.5+77
```

#### Request Payload
```json
{
  "id_token": "eyJhbGciOiJSUzI1NiIsImtpZCI6Ij...",
  "server_auth_code": "4/0AVMBs8...",
  "email": "entrepreneur@example.com",
  "name": "Alex Vance",
  "photo_url": "https://lh3.googleusercontent.com/a/...",
  "device_token": "fcm_device_token_here",
  "platform": "android"
}
```

#### Success Response — Existing Linked Account (200 OK)
```json
{
  "success": true,
  "message": "Authenticated successfully.",
  "is_registered": true,
  "token": "1042|kL8e1mNx90qR3vZ...",
  "data": {
    "user": {
      "id": "usr_98124",
      "email": "entrepreneur@example.com",
      "name": "Alex Vance",
      "phone": "+919876543210",
      "avatar_url": "https://peersunity.com/storage/avatars/usr_98124.jpg",
      "is_pro": true,
      "company_name": "Vance Industrial Solutions",
      "main_business_category_id": 1
    }
  }
}
```

#### Success Response — New Google User (200 OK)
```json
{
  "success": true,
  "message": "Google credential verified. Complete registration onboarding.",
  "is_registered": false,
  "token": null,
  "data": {
    "provider": "google",
    "provider_user_id": "109823481029384729182",
    "email": "entrepreneur@example.com",
    "first_name": "Alex",
    "last_name": "Vance",
    "avatar_url": "https://lh3.googleusercontent.com/a/..."
  }
}
```

---

### 3.2 Facebook Authentication (`POST /auth/facebook/login` & `POST /auth/facebook/verify`)

#### Purpose
Verifies the client-side Meta user access token server-side via `https://graph.facebook.com/me?fields=id,name,email,picture&access_token={access_token}` and Graph Debug Token endpoint with app secret proof (`appsecret_proof`). Resolves Facebook ID and verified email, looks up linked accounts, and responds with session or unverified onboarding payload.

#### Request Payload
```json
{
  "access_token": "EAAGm0PX4ZCpsBA...",
  "facebook_id": "102837461928374",
  "email": "founder@example.com",
  "name": "Sarah Connor",
  "photo_url": "https://platform-lookaside.fbsbx.com/platform/profilepic/...",
  "device_token": "fcm_device_token_here",
  "platform": "ios"
}
```

---

## 4. First-Registration Paywall Persistence API

### Endpoint: `GET /user/first-registration-paywall-status`
- **Auth**: Bearer JWT
- **Response**:
```json
{
  "success": true,
  "data": {
    "user_id": "usr_98124",
    "is_first_registration": true,
    "has_presented_paywall": false,
    "should_present_paywall": true
  }
}
```

### Endpoint: `POST /user/first-registration-paywall-status`
- **Auth**: Bearer JWT
- **Request Payload**:
```json
{
  "presented": true
}
```
- **Response**:
```json
{
  "success": true,
  "message": "Paywall presentation recorded successfully."
}
```

---

## 5. Security & Account Linking Controls

1. **Token Forgery Prevention**: Client profile attributes sent in payloads are discarded until the underlying provider token is cryptographically verified against Google and Meta servers.
2. **Never Automatic Merging by Email**: If an incoming social provider email matches an existing email registered under a password or another provider, the backend requires an explicit account-linking confirmation rather than silently granting access.
3. **Phone Number Authority**: Social authentication alone does NOT consider a user phone-verified. Every user (manual or social) MUST verify their mobile phone number via WhatsApp OTP before the account is finalized.
4. **Secret Confidentiality**: Client applications never store Google Client Secrets or Facebook App Secrets.
