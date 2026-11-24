# Peers Unity - Complete Project Overview & Technical Architecture

## 1. Product Identity & Purpose
**Peers Unity** (operating commercially as **Peers Global**) is an enterprise mobile networking, commerce, and community collaboration platform developed in Flutter (v2.0.5+77). It serves as a unified digital ecosystem designed to connect entrepreneurs, MSME founders, corporate executives, and regional chapter delegates. The platform facilitates verified peer-to-peer business transactions, commercial requirement sharing ("Asks"), closed-deal revenue tracking, structured live virtual matchmaking ("Speed Networking"), digital community group governance ("Circles"), and B2B marketplace commerce.

### Core Business Objectives
- **Accelerate Commercial Synergies**: Bridge geographic boundaries for business owners via algorithmic category and keyword matchmaking.
- **Quantify Economic Impact**: Track and verify closed business revenue exchanged between members, maintaining transparent chapter leaderboards.
- **Formalize Business Networking**: Replace informal chat groups with structured, accountable business workflows (Referrals, P2P 1-on-1 Meetings, Testimonials, and Requirement Asks).
- **Gamified Community Engagement**: Reward active contributors with Peers Coins and community impact scores that can be redeemed for store merchandise or membership dues.

### Problems Solved
- **Lack of Deal Accountability**: Unstructured referrals in legacy networking chapters often result in lost leads and unacknowledged business revenue. Peers Unity mandates verified deal logging with invoice attachments.
- **Geographic Fragmentation**: Entrepreneurs traveling or expanding into new cities often lack local connections. The "Near Me" GPS radar enables 500km radius discovery with Google Maps visualizer.
- **Spam & Unqualified Inquiries**: Open community channels suffer from low-quality noise. Peers Unity enforces multi-step structured Asks, membership verification gates, and rate-limited connection quotas.

---

## 2. Target Audiences & Personas
The application is tailored for distinct user personas:
1. **Guest / Visitor (`PER-01`)**: Exploring value proposition via animated carousel before registering.
2. **Unverified Registrant (`PER-02`)**: In-progress onboarding; profile saved in Hive cache drafts.
3. **Verified Free Member (`PER-03`)**: Standard active member subject to daily connection quotas (5/day) and standard feed access.
4. **Premium / VIP Member (`PER-04`)**: Paid annual subscriber with unrestricted matchmaking, profile visitor analytics, and unlimited asks.
5. **Circle Leader / Coordinator (`PER-05`)**: Chapter executive with administrative moderation powers, leadership-only chat channels, and circular broadcasts.
6. **Brand Partner / Advertiser (`PER-06`)**: Commercial enterprise running sponsored timeline banners and receiving member callback requests.

---

## 3. Technology Stack & Foundation
- **Core Framework**: Flutter SDK `^3.12.0` / Dart `3.x`.
- **State Management**: `flutter_bloc: ^9.1.1` and `equatable: >=2.0.7 <4.0.0` following predictable unidirectional event-state pipelines.
- **Networking**: `dio: ^5.7.0` configured with custom authorization interceptors, dynamic base URL parsing, and token auto-refresh.
- **Local Database & Cache**: `hive: ^2.2.3` and `hive_flutter: ^1.1.0` handling encrypted key-value boxes (`peers_auth_box`, `peers_offline_data_box`, `peers_home_feed_box`, `peers_chat_box`).
- **Real-Time Video Telephony**: `agora_rtc_engine: 6.6.4` and `agora_token_service: ^0.1.2` for 1-on-1 Agora WebRTC speed networking sessions.
- **Payment Processing**: `razorpay_flutter: ^1.4.7` integrating native Razorpay SDK for tickets, memberships, advertiser packages, and store orders.
- **DevOps & Continuous Delivery**: `shorebird_code_push: ^2.0.7` enabling over-the-air native Dart binary patching.
- **Push Messaging**: `firebase_messaging: ^16.7.0` and `flutter_local_notifications: ^22.3.1` with deep-link payload routing via `app_links: ^7.2.1`.
- **Document & Media Utilities**: `pdf: ^3.13.1`, `syncfusion_flutter_pdf: ^35.1.37`, `image_cropper: ^12.2.1`, `video_compress: ^3.1.4`.

---

## 4. Application Architecture & Startup Sequence
The codebase strictly adheres to **Clean Architecture** principles across Presentation, Domain, Data, and Core layers.

```mermaid
sequenceDiagram
    autonumber
    actor User
    participant App as Flutter App Main
    participant Shorebird as ShorebirdService
    participant Auth as AuthBloc
    participant Hive as HiveCacheStore
    participant Router as AppRouter

    User->>App: Launch App (Cold Start)
    App->>Shorebird: Check OTA Patches (isNewPatchAvailable)
    App->>Hive: Initialize Hive Boxes & Read AuthToken
    App->>Auth: Dispatch AuthCheckStatusEvent
    alt Token Exists & Valid
        Auth-->>Router: Route to AppRoutes.home (/home)
        Router-->>User: Render HomeScreen with Cached Feed
    else Token Expired or Missing
        Auth-->>Router: Route to AppRoutes.welcome (/welcome)
        Router-->>User: Render WelcomeScreen Carousel
    end
```

---

## 5. Security & Operational Architecture
- **Dual-Channel Authentication**: SMS OTP via carrier gateway paired with official WhatsApp OTP fallback. Both channels enforce a strict 60-second cooldown timer.
- **JWT Lifecycle**: Short-lived access tokens accompanied by long-lived refresh tokens. The Dio interceptor traps 401 Unauthorized responses, halts outgoing requests, requests a fresh token, and silently replays the failed call.
- **Data Protection at Rest**: User profile credentials, draft registration forms, and offline caches are stored in encrypted Hive boxes.
- **Content Moderation**: Profile pictures pass through backend AI image verifiers before upload commitment. Posts and peers support instant reporting and blocking.
