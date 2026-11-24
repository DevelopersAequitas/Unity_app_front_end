# Peers Unity - Decision Gates, Conditions & Enforcement Logic

This document specifies the validation rules, membership paywalls, anti-abuse quotas, and decision-tree logic enforced throughout the Peers Unity application.

## 1. Decision-Tree Flowcharts

### Membership Paywall Gating Architecture (`PaywallGateHelper`)
```mermaid
flowchart TD
    A[User Triggers Protected Action] --> B{Is User Authenticated?}
    B -- No --> C[Redirect to /login]
    B -- Yes --> D{Fetch User Membership Status}
    D -- Free or Expired --> E{Action Gated for Free Tier?}
    E -- Yes --> F[Display MembershipPaywallScreen]
    F --> G{User Selects Plan & Pays?}
    G -- Yes --> H[Verify Razorpay Signature via /membership/renew]
    H --> I[Update Hive Cache to 'Active VIP']
    I --> J[Pop Paywall & Resume Protected Action]
    G -- No / Cancel --> K[Dismiss Paywall & Retain Free Tier]
    E -- No (Within Daily Quota) --> J
    D -- Active Premium / VIP --> J[Execute Protected Action]
```

### Speed Networking Entry & Device Clearance Gate
```mermaid
flowchart TD
    S1[User Taps 'Join Speed Networking'] --> S2{Is Event Open in Lobby?}
    S2 -- No --> S3[Display 'Event Not Started' Countdown Banner]
    S2 -- Yes --> S4{Has Paid Ticket / VIP Pass?}
    S4 -- No --> S5[Open Razorpay Ticket Checkout Modal]
    S5 --> S6{Payment Verified?}
    S6 -- No --> S7[Halt Entry & Show Payment Error]
    S6 -- Yes --> S8{Camera & Mic Permissions Granted?}
    S4 -- Yes --> S8
    S8 -- No --> S9[Present HardwarePermissionDialog]
    S9 --> S10[User Grants Permissions in OS Settings]
    S10 --> S11[Enter SpeedNetworkingLobbyScreen]
    S8 -- Yes --> S11
    S11 --> S12[Timer Reaches 00:00 -> Enter SpeedNetworkingCallScreen]
```

---

## 2. Gate Specifications Table

| Gate ID | Category | Feature Trigger | Condition Evaluated | Pass Outcome | Fail Outcome | Source Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **GATE-001** | Phone Regex | Phone OTP Login | `^[6-9]\d{9}$` (India 10-digit format) | Enables 'Get OTP' button | Outlines field in red; disables submit | `lib/core/widgets/app_phone_field.dart` |
| **GATE-002** | Anti-Abuse Rate Limit | Resend OTP | 60-second cooldown timer == 0 | Enables SMS/WhatsApp resend | Button grayed out with remaining seconds | `lib/features/auth/presentation/screens/verify_otp_screen.dart` |
| **GATE-003** | Business Integrity | Referral Code | Code exists in backend database | Shows introducing sponsor badge | Shows 'Invalid referral code' error | `lib/features/auth/presentation/screens/register_screen.dart` |
| **GATE-004** | AI Content Moderation | Avatar Upload | AI verifier flags human face and no explicit content | Avatar accepted & uploaded | Upload blocked; warning snackbar shown | `lib/core/constants/api_endpoints.dart` |
| **GATE-005** | Media Specification | Post Image Picker | Max 5 images; <= 1MB each; 1:1 or 16:9 crop | Images queued for upload | Picker limits selection; auto-compresses | `lib/core/utils/app_image_picker_helper.dart` |
| **GATE-006** | Video Format | Video Post Creation | Duration strictly <= 60 seconds | Trimmer enables 'Done' | Slider clamped to 60-second window | `lib/core/widgets/video_trimmer_sheet.dart` |
| **GATE-007** | Membership Tier | Multi-Circle Broadcast | Requires active Premium membership | Post dispatched across circles | Opens `MembershipPaywallScreen` | `lib/core/utils/paywall_gate_helper.dart` |
| **GATE-008** | Form Length | Ask Brief Creation | Title >= 10 chars, description >= 30 chars | 'Next' button enabled | Inline counter shows remaining chars | `lib/features/asks/presentation/screens/ask_step1_brief_screen.dart` |
| **GATE-009** | Hardware Clearance | Near Me Discovery | GPS permission `always` or `whileInUse` | Queries `/geo/nearby-peers` | Shows manual `CityPickerSheet` | `lib/features/peers/presentation/screens/near_me_screen.dart` |
| **GATE-010** | Quota Enforcement | Peer Connections | Free members <= 5 requests / 24 hours | Request posted to `/connections` | Shows quota limit reached paywall | `lib/core/utils/paywall_gate_helper.dart` |
| **GATE-011** | Hardware Clearance | Speed Networking Call | Camera & Microphone permissions granted | Connects Agora RTC channel | Shows `HardwarePermissionDialog` | `lib/features/speed_networking/presentation/screens/speed_networking_lobby_screen.dart` |
| **GATE-012** | Heartbeat Ping | Live Speed Call | 15s ping received by server | Call continues normally | Drops call & returns user to lobby | `lib/features/speed_networking/presentation/screens/speed_networking_call_screen.dart` |
| **GATE-013** | Pricing Cap | Store Cart Redemption | Coin discount <= 50% of cart subtotal | Applies coin discount slider | Clamps slider to max allowed coins | `lib/features/store/presentation/widgets/cart_coin_progress_bar.dart` |
| **GATE-014** | Logistics Clearance | Store Checkout | Pincode returns `serviceable: true` | Enables Razorpay payment button | Shows 'Delivery not available' banner | `lib/core/constants/store_api_endpoints.dart` |
| **GATE-015** | Fraud Prevention | High-Value Deal Log | Deals > ₹50,000 must attach invoice image | Submits deal to `/business-deals` | Halts form with missing invoice error | `lib/features/business_deal/presentation/screens/add_business_deal_screen.dart` |
