# Peer Profile Private Notes — Laravel Backend Specification

**Feature:** Private per-peer notes on Peer Profiles (`#FFF7D3`) + unified sync with Speed Collaboration meeting notes  
**Flutter Client:** `lib/features/peers/` (`ApiEndpoints.peerNote(peerId)`)

---

## 1. Database Schema (`peer_notes`)

Create a `peer_notes` table scoped per `(user_id, peer_id)` pair so notes remain strictly private to the author:

| Column | Type | Notes |
| :--- | :--- | :--- |
| `id` | `uuid` / `bigIncrements` | Primary key |
| `user_id` | `uuid` / `foreignId` (indexed) | Note owner (`$request->user()->id`) |
| `peer_id` | `uuid` / `foreignId` (indexed) | Target member ID |
| `note` | `text` (nullable) | Private note text |
| `source` | `string` (nullable, default `'profile'`) | `'profile'` or `'speed_networking'` |
| `created_at` | `timestamp` | — |
| `updated_at` | `timestamp` | — |

- Add unique index on `(user_id, peer_id)`.

---

## 2. API Endpoints (`/api/v1`)

All routes require `auth:sanctum`. Always scope queries strictly by `$request->user()->id` — never expose `user_id`'s note to `peer_id` or anyone else.

### A. Get Private Note for a Peer
- **Route:** `GET /api/v1/members/{peerId}/note`
- **Response (`200 OK`):**
```json
{
  "success": true,
  "data": {
    "peer_id": "9d8a1f20-...",
    "note": "Met at Founders Mixer — follow up on SaaS distribution.",
    "updated_at": "2026-11-26T13:00:00.000000Z"
  }
}
```
*(If no note exists yet, return `200 OK` with `"note": ""` or `"data": null` — never `404`.)*

### B. Save / Update / Clear Private Note for a Peer
- **Routes:** `PUT /api/v1/members/{peerId}/note` *(and `POST /api/v1/members/{peerId}/note` alias)*
- **Request Body:**
```json
{
  "note": "Interested in co-hosting Bengaluru roundtable in Dec.",
  "notes": "Interested in co-hosting Bengaluru roundtable in Dec."
}
```
- **Validation & Rules:**
  - Verify `{peerId}` exists and `peerId !== $request->user()->id`.
  - Allow `note` (`nullable|string|max:5000`). When `note` is empty (`""` or `null`), delete or clear the row.
  - Otherwise `updateOrCreate(['user_id' => $authId, 'peer_id' => $peerId], ['note' => trim($note), 'source' => 'profile'])`.
- **Response (`200 OK`):**
```json
{
  "success": true,
  "message": "Note saved successfully",
  "data": {
    "peer_id": "9d8a1f20-...",
    "note": "Interested in co-hosting Bengaluru roundtable in Dec.",
    "updated_at": "2026-11-26T13:05:00.000000Z"
  }
}
```

---

## 3. Speed Collaboration Sync (`complete-p2p` ↔ `peer_notes`)

When a user saves meeting notes during Speed Collaboration (`POST /api/v1/speed-networking/events/{eventId}/complete-p2p` with `peer_id` and `notes` / `meeting_notes`):

1. Store/update the event interaction note as usual so `GET /speed-networking/events/{eventId}/summary` and `/history` return `meeting_notes` for that session.
2. Also `updateOrCreate` `peer_notes` for `(auth_user_id, peer_id)` when `notes` is non-empty (and set `source = 'speed_networking'`), so opening that peer's profile later shows their private note immediately across devices.
3. Conversely, in `GET /api/v1/members/{peerId}/note`, if `peer_notes` has no row yet, optionally fall back to the latest non-empty Speed Collaboration `meeting_notes` saved by `$authUser` for `peerId`.
