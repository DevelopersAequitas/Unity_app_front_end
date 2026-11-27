# Speed Collaboration Live Sticky Notification — Backend & iOS Setup Guide

This document describes the push contracts and one-time Xcode step required for persistent **Speed Collaboration LIVE** notifications from event start until event end across **Android (Sticky Notification)** and **iOS (Live Activities + Dynamic Island)**.

---

## 1. Android — Remote Sticky Notification (FCM Data Push)

Send a **high-priority FCM data-only message** (so Android wakes Flutter's background handler even when the app is killed):

### A. When Speed Collaboration Goes LIVE
```json
{
  "message": {
    "token": "<user_fcm_token>",
    "android": {
      "priority": "HIGH"
    },
    "data": {
      "type": "speed_collaboration_live",
      "event_id": "9d8a1f20-...",
      "event_title": "Business Collaboration Day",
      "end_time": "2026-11-27T17:30:00Z",
      "participants_count": "42"
    }
  }
}
```
- Flutter creates an **ongoing sticky notification** (ID `904201`, channel `peers_speed_collab_live_channel`) with a **native live countdown timer** until `end_time` and a **Join Live** action button.
- Tapping it opens `AppRoutes.speedNetworkingEventDetails` directly.

### B. When Speed Collaboration ENDS
```json
{
  "message": {
    "token": "<user_fcm_token>",
    "android": {
      "priority": "HIGH"
    },
    "data": {
      "type": "speed_collaboration_ended",
      "event_id": "9d8a1f20-..."
    }
  }
}
```
- Flutter immediately cancels notification ID `904201` (even when the app is backgrounded or terminated).

---

## 2. iOS — Live Activities + Dynamic Island (APNs HTTP/2)

### A. Token Registration (Already Sent by Flutter)
Flutter automatically posts iOS Live Activity tokens to `POST /api/v1/user/push-token`:
```json
{
  "platform": "ios",
  "live_activity_token_type": "push_to_start",
  "live_activity_push_to_start_token": "<hex_token>"
}
```
and, once an activity starts:
```json
{
  "platform": "ios",
  "live_activity_token_type": "activity_update",
  "live_activity_token": "<hex_token>",
  "event_id": "9d8a1f20-..."
}
```
Store these two nullable columns (`live_activity_push_to_start_token`, `live_activity_token`) on your device push tokens table.

### B. Start Live Activity Remotely (iOS 17.2+, works even when app is killed)
- **APNs Endpoint:** `POST https://api.push.apple.com/3/device/{live_activity_push_to_start_token}`
- **Headers:**
  - `apns-push-type: liveactivity`
  - `apns-topic: com.brapps.pgu.push-type.liveactivity` *(or `com.brapps.pgu.dev.push-type.liveactivity` on dev)*
  - `apns-priority: 10`
- **Payload:**
```json
{
  "aps": {
    "timestamp": 1795777200,
    "event": "start",
    "attributes-type": "SpeedCollaborationActivityAttributes",
    "attributes": {
      "eventId": "9d8a1f20-...",
      "eventTitle": "Business Collaboration Day",
      "deepLinkUrl": "peersunity://speed-collaboration?event_id=9d8a1f20-..."
    },
    "content-state": {
      "statusText": "LIVE NOW",
      "endTimeEpochSeconds": 1795780800,
      "participantsCount": 42,
      "isEnded": false
    },
    "alert": {
      "title": "Speed Collaboration is LIVE",
      "body": "Tap to join Business Collaboration Day now."
    }
  }
}
```

### C. End Live Activity Remotely When Event Finishes
- **APNs Endpoint:** `POST https://api.push.apple.com/3/device/{live_activity_token}`
- **Headers:** `apns-push-type: liveactivity`, `apns-topic: <bundle_id>.push-type.liveactivity`
- **Payload:**
```json
{
  "aps": {
    "timestamp": 1795780800,
    "event": "end",
    "dismissal-date": 1795780800,
    "content-state": {
      "statusText": "ENDED",
      "endTimeEpochSeconds": 1795780800,
      "participantsCount": 0,
      "isEnded": true
    }
  }
}
```

---

## 3. One-Time Xcode Step to Enable iOS Dynamic Island / Lock Screen UI

The Dart bridge, `Info.plist` keys (`NSSupportsLiveActivities`), and `AppDelegate.swift` `ActivityKit` controller are already wired and compile cleanly. To display the Lock Screen & Dynamic Island UI on iOS 16.1+:

1. Open `ios/Runner.xcworkspace` in Xcode.
2. Go to **File → New → Target → Widget Extension** → Name it `SpeedCollaborationWidget` → check **Include Live Activity** → Finish (keep **Minimum Deployments: iOS 16.1**).
3. Replace the generated widget Swift file in that target with `ios/SpeedCollaborationWidget/SpeedCollaborationLiveActivityWidget.swift` (already created in this repo) and set the same Signing Team on the new target.
