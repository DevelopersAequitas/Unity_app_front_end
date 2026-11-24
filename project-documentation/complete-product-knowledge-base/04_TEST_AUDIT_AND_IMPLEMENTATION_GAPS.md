# Peers Unity - Test Suite Audit, Implementation Gaps & Unknowns

## 1. Verified Test Suite Audit
The repository contains **10 targeted automated tests** spanning unit, widget, and BLoC flow verifications:

| Test ID | Test File Path | Type | Component Under Test | Verified Assertions |
| :--- | :--- | :--- | :--- | :--- |
| **TST-01** | `test/app_error_handler_test.dart` | Unit Test | `AppErrorHandler` | Verifies normalization of Dio `ApiException` codes (400, 401, 404, 500) into user-friendly strings. |
| **TST-02** | `test/create_post_image_rotation_test.dart` | Unit Test | `AppImagePickerHelper` | Validates EXIF metadata orientation parsing and 90/180/270 degree rotation correction. |
| **TST-03** | `test/core/services/app_update_service_test.dart` | Unit Test | `AppUpdateService` | Tests semantic version comparison (`2.0.5` vs `2.0.6`) and `isForceUpdate` flag triggers. |
| **TST-04** | `test/core/widgets/app_update_dialog_test.dart` | Widget Test | `AppUpdateDialog` | Asserts modal non-dismissible barrier rendering when mandatory update is active. |
| **TST-05** | `test/features/common_tabs_and_fabs_test.dart` | Widget Test | `HomeScreen` Shell | Tests visibility and routing behavior of Floating Action Buttons across main dashboard tabs. |
| **TST-06** | `test/features/business_deal/presentation/widgets/business_deal_creative_card_test.dart` | Widget Test | `BusinessDealCreativeCard` | Asserts currency formatting (`₹`), company name wrapping, and shareable graphic layout. |
| **TST-07** | `test/features/highlights/domain/utils/gratitude_script_filter_helper_test.dart` | Unit Test | `GratitudeScriptFilterHelper`| Verifies keyword and category filter algorithms for WhatsApp business thank-you scripts. |
| **TST-08** | `test/features/home/presentation/widgets/mention_text_view_test.dart` | Widget Test | `MentionTextView` | Tests regex parsing of `@peer_name` handles in timeline posts and click callback triggers. |
| **TST-09** | `test/features/peers/peers_pagination_and_parsing_test.dart` | Unit Test | `PeersBloc` & Entity | Validates JSON deserialization of `PeerEntity` and page concatenation logic during infinite scroll. |
| **TST-10** | `test/features/speed_networking/speed_networking_flow_test.dart` | BLoC Test | `SpeedNetworkingBloc` | Tests transition states from lobby countdown to active video call session. |

### Test Coverage Assessment
- **Tested Areas**: Core error handling, post media processing, version updates, speed networking transitions, peer pagination.
- **Untested Gaps**: Store checkout quote calculation, Razorpay webhook signature verification, Hive encryption recovery on corrupt disk, Agora token expiration recovery during live call.

---

## 2. Identified Implementation Gaps
1. **Direct Audio/Video Calling Signaling (`GAP-02`)**: While the Agora RTC engine is fully integrated for Speed Networking, peer-to-peer direct calling from [direct_chat_screen.dart](file:///D:/office%20project/peers-unity/unity_app/lib/features/chat/presentation/screens/direct_chat_screen.dart) requires a live incoming call signaling server (WebSockets/SIP) to display native incoming call screens.
2. **Dedicated Shorts Camera Creator (`GAP-04`)**: The Shorts module ([shorts_screen.dart](file:///D:/office%20project/peers-unity/unity_app/lib/features/shorts/presentation/screens/shorts_screen.dart)) features a full-screen vertical swipe player with caching, but authoring currently reuses the standard post creation pipeline rather than an in-app segmented video camera.
3. **AI Voice Input Pipeline (`GAP-05`)**: The AI Chatbot input bar displays a microphone icon, but real-time speech-to-text streaming is not yet bound to an on-device Whisper or Google Speech client.

---

## 3. Production Unknowns & External Dependencies
1. **Matchmaking Heuristic Weighting (`UNK-01`)**: The client calls `/speed-networking/:id/next-match` and `/asks/:id/matches`; the proprietary weighting matrix between industry similarity, chapter loyalty, and revenue turnover is computed server-side.
2. **GenAI LLM Model Binding (`UNK-02`)**: Prompts submitted via `/ai/execute/peers_chatbot` are processed by backend microservices; specific LLM model tiers (Gemini 1.5 Flash vs Pro) are dynamically configured in cloud gateway settings.
3. **3PL Logistics Gateway Integration (`UNK-04`)**: Real-time tracking URLs returned by `/orders/:id/tracking` abstract courier APIs (Shiprocket, Delhivery, BlueDart) through backend adapters.
