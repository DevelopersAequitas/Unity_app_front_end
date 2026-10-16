# Event Feedback System - Backend API Specification

This document details the backend requirements for the **Event Feedback** feature, including push notification payloads, database schema, and REST API endpoints.

---

## 1. Notification Specification (`post_event_feedback`)

When an event completes, the backend sends a push notification to attendees requesting their feedback.

### Push Payload Schema

```json
{
  "notification": {
    "title": "Share feedback for {event_title}",
    "body": "How was your event experience?"
  },
  "data": {
    "notification_id": "01a13cdb-fd77-738e-9dfe-5039d8df73bb",
    "type": "post_event_feedback",
    "activity_type": "post_event_feedback",
    "category": "post_event_feedback",
    "screen": "event_feedback",
    "navigation_screen": "event_feedback",
    "tap_destination": "event_feedback",
    "reference_type": "event",
    "reference_id": "{event_id}",
    "event_id": "{event_id}",
    "occurrence_id": "{occurrence_id}",
    "user_id": "{user_id}",
    "member_id": "{member_id}",
    "campaign_id": "019ee3ca-54f4-7060-88b1-0efbc002c82b",
    "click_action": "FLUTTER_NOTIFICATION_CLICK"
  }
}
```

### Trigger Rules
- **Target Audience:** All members who registered and/or checked in for the event (`attended` or `confirmed`).
- **Timing:** Triggered automatically **1 to 2 hours** after the event `end_at` timestamp.
- **Deduplication:** A user should only receive one feedback request per event occurrence.

---

## 2. Database Schema (`event_feedbacks`)

```sql
CREATE TABLE event_feedbacks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
    occurrence_id UUID NULL,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    rating SMALLINT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    feedback TEXT NULL,
    tags JSONB NULL DEFAULT '[]'::jsonb,
    would_recommend BOOLEAN NULL DEFAULT TRUE,
    notification_id UUID NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    CONSTRAINT uq_event_user_feedback UNIQUE(event_id, user_id)
);

CREATE INDEX idx_event_feedbacks_event_id ON event_feedbacks(event_id);
CREATE INDEX idx_event_feedbacks_user_id ON event_feedbacks(user_id);
```

---

## 3. REST API Endpoints

All endpoints are prefixed with `/api/v1` and require Sanctum Bearer token authentication:  
`Authorization: Bearer {token}`

---

### 3.1 Submit Event Feedback

- **Endpoint:** `POST /api/v1/events/{eventId}/feedback`
- **Auth:** Required (Member / Attendee)

#### Request Body
```json
{
  "event_id": "d083ca12-3e4f-4c88-ab54-87cd50d784ed",
  "occurrence_id": "01a13cdb-fd77-738e-9dfe-5039d8df73bb",
  "rating": 5,
  "feedback": "Great networking and insightful speaker sessions! Really enjoyed connecting with fellow entrepreneurs.",
  "tags": [
    "🤝 Great Networking",
    "🎤 Inspiring Speakers",
    "💡 Valuable Insights"
  ],
  "would_recommend": true,
  "notification_id": "01a13cdb-fd77-738e-9dfe-5039d8df73bb"
}
```

#### Validation Rules
| Field | Type | Required | Rules |
|---|---|---|---|
| `event_id` | UUID | Yes | Must exist in `events` table |
| `occurrence_id` | UUID | No | Optional occurrence reference |
| `rating` | Integer | Yes | Min: 1, Max: 5 |
| `feedback` | String | No | Max: 2000 characters |
| `tags` | Array of Strings | No | Array of selected highlight chips |
| `would_recommend` | Boolean | No | `true` or `false` |
| `notification_id` | UUID | No | Tracking source notification |

#### Success Response `201 Created` / `200 OK`
```json
{
  "success": true,
  "message": "Feedback submitted successfully.",
  "data": {
    "id": "7c9e6679-7425-40de-944b-e07fc1f90ae7",
    "event_id": "d083ca12-3e4f-4c88-ab54-87cd50d784ed",
    "occurrence_id": "01a13cdb-fd77-738e-9dfe-5039d8df73bb",
    "user_id": "ebc5f340-31db-40a5-b882-b51a1ea78ede",
    "rating": 5,
    "feedback": "Great networking and insightful speaker sessions!",
    "tags": [
      "🤝 Great Networking",
      "🎤 Inspiring Speakers",
      "💡 Valuable Insights"
    ],
    "would_recommend": true,
    "created_at": "2026-10-16T14:45:00Z"
  }
}
```

#### Error Response `400 Bad Request`
```json
{
  "success": false,
  "message": "Validation failed.",
  "errors": {
    "rating": ["The rating field is required and must be between 1 and 5."]
  }
}
```

---

### 3.2 Get My Event Feedback

- **Endpoint:** `GET /api/v1/events/{eventId}/my-feedback`
- **Auth:** Required

#### Success Response `200 OK` (Feedback exists)
```json
{
  "success": true,
  "message": "Feedback retrieved successfully.",
  "data": {
    "id": "7c9e6679-7425-40de-944b-e07fc1f90ae7",
    "event_id": "d083ca12-3e4f-4c88-ab54-87cd50d784ed",
    "rating": 5,
    "feedback": "Great networking and insightful speaker sessions!",
    "tags": [
      "🤝 Great Networking",
      "🎤 Inspiring Speakers"
    ],
    "would_recommend": true,
    "created_at": "2026-10-16T14:45:00Z"
  }
}
```

#### Success Response `200 OK` (No feedback yet)
```json
{
  "success": true,
  "message": "No feedback submitted yet.",
  "data": null
}
```

---

### 3.3 Event Feedback Summary (For Organizers / Circle Leadership)

- **Endpoint:** `GET /api/v1/events/{eventId}/feedback-summary`
- **Auth:** Required (Admin / Circle Organizer)

#### Success Response `200 OK`
```json
{
  "success": true,
  "message": "Feedback summary fetched.",
  "data": {
    "event_id": "d083ca12-3e4f-4c88-ab54-87cd50d784ed",
    "total_responses": 28,
    "average_rating": 4.82,
    "recommendation_rate": 96.4,
    "rating_breakdown": {
      "5_star": 24,
      "4_star": 3,
      "3_star": 1,
      "2_star": 0,
      "1_star": 0
    },
    "top_tags": [
      { "tag": "🤝 Great Networking", "count": 22 },
      { "tag": "💡 Valuable Insights", "count": 19 },
      { "tag": "🎤 Inspiring Speakers", "count": 16 }
    ],
    "feedbacks": [
      {
        "id": "7c9e6679-7425-40de-944b-e07fc1f90ae7",
        "user_name": "Harsh Chauhan",
        "user_avatar": "https://dev.peersunity.com/storage/profiles/avatar.png",
        "rating": 5,
        "feedback": "Great networking and insightful speaker sessions!",
        "tags": ["🤝 Great Networking", "🎤 Inspiring Speakers"],
        "would_recommend": true,
        "created_at": "2026-10-16T14:45:00Z"
      }
    ]
  }
}
```
