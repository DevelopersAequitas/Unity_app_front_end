# Peers Global — Speed Collaboration Backend Requirements & API Contract

**Document Purpose:** Authoritative backend engineering specification for the **One-to-One Speed Collaboration** module, based on a direct code audit of both the Flutter application (`unity_app`) and the Laravel backend (`unity-app-new`).

---

## A. Existing Backend Findings

### 1. Current Routes & Controllers Audited
- `SpeedNetworkingApiController` (`app/Http/Controllers/Api/SpeedNetworking/SpeedNetworkingApiController.php`):
  - `GET /speed-networking/active-event` (`activeEvent`)
  - `GET /speed-networking/{eventId}` (`show`)
  - `POST /speed-networking/{eventId}/register` (`register`)
  - `POST /speed-networking/{eventId}/join` (`join`)
  - `POST /speed-networking/{eventId}/verify-payment` (`verifyPayment`)
  - `POST /speed-networking/{eventId}/heartbeat` (`heartbeat`)
  - `POST /speed-networking/{eventId}/next-match` (`nextMatch`)
  - `POST /speed-networking/{eventId}/match-action` (`matchAction`)
  - `POST /speed-networking/{eventId}/leave` (`leave`)
  - `GET /speed-networking/{eventId}/summary` (`summary`)
  - `POST /speed-networking/{eventId}/complete-p2p` (`completeP2p`)
  - `GET /speed-networking/history` (`history`)
- `SpeedNetworkingBlockController` (`app/Http/Controllers/Api/SpeedNetworking/SpeedNetworkingBlockController.php`):
  - `GET /speed-networking/blocked-peers` (`index`)
  - `POST /speed-networking/blocked-peers` (`store`)
  - `DELETE /speed-networking/blocked-peers/{peerId}` (`destroy`)

### 2. Existing Database Tables & Models
- `speed_networking_events` (`SpeedNetworkingEvent`): holds `round_duration_seconds`, `break_duration_seconds`, `total_rounds`, `current_round`, `scheduled_start_time`, `scheduled_end_time`, `actual_start_time`, `actual_end_time`, `status`.
- `speed_networking_participants` (`SpeedNetworkingParticipant`): tracks `event_id`, `user_id`, `status` (`registered`, `lobby`, `searching`, `waiting`, `preview`, `accepted`, `in_call`, `break`, `left`), `last_heartbeat_at`, `joined_at`.
- `speed_networking_matches` (`SpeedNetworkingMatch`): tracks `event_id`, `round_number`, `channel_id`, `agora_token`, `user_a_id`, `user_b_id`, `status` (`active`, `completed`, `skipped`), `match_status` (`preview`, `in_call`, `completed`, `skipped`, `blocked`, `expired`), `user_a_decision`, `user_b_decision` (`pending`, `accepted`, `skip`, `block`), `preview_duration_seconds`, `preview_expires_at`, `call_started_at`, `duration_seconds`, `ended_at`.
- `speed_networking_event_skips` (`SpeedNetworkingEventSkip`): tracks `event_id`, `user_id`, `skipped_peer_id`.
- `speed_networking_blocked_peers` (`SpeedNetworkingBlockedPeer`) & `peer_blocks`: permanent bidirectional blocks.

### 3. Identified Race Conditions, Bugs & Missing Backend Guarantees

1. **Preview Expiration Auto-Connects Uncommitted Peers (`SpeedNetworkingService::expirePreviewMatch`)**
   - Currently, if `preview_expires_at` passes without either user pressing Skip/Block, `expirePreviewMatch()` transitions the match into `match_status = 'in_call'`, setting both decisions to `accepted`.
   - **Problem:** Expired suggestions must never auto-connect peers or start an active call without explicit mutual acceptance. If User A is backgrounded or offline when preview expires, they get forced into an active meeting.

2. **Session Skip Exclusion Bypassed by Fallback Loop (`SpeedNetworkingService::findOrCreateMatchForUser`, Section 5.B)**
   - Currently, when no unskipped candidate is waiting, Section 5.B queries `speed_networking_event_skips` and immediately re-pairs previously skipped peers in FIFO order.
   - **Problem:** Skipped peers immediately reappear in the same session, breaking user trust.

3. **Heartbeat Auto-Rematches Users Who Are On the "Find Next Peer" Intermediate Screen**
   - `heartbeat()` calls `findOrCreateMatchForUser()` whenever `$activeMatch === null` and `$userStatus` is not `on_break`/`break`.
   - **Problem:** If a user skips/blocks someone and sits on the **Find Your Next Peer** screen (where they must explicitly tap **Find Next Peer**), any background heartbeat or partner action would prematurely re-queue them into a match unless `user_status` distinguishes `next_peer_required` / `idle` from `searching`.

4. **Non-Idempotent `matchAction` and Missing State-Conflict Guard**
   - `handleMatchAction()` does not enforce an `Idempotency-Key` check and does not return an explicit conflict response (`409`) if User A sends `skip` milliseconds after User B's `connect` atomically committed the match to `in_call`, or vice versa.
   - Furthermore, there is no database-level unique active-match constraint preventing a single user from having two concurrent `status = 'active'` rows if two matching requests execute simultaneously.

5. **Misleading Waiting Room Participant Count (`heartbeat()` returns `active_attendees_count`)**
   - Currently returns all participants whose `status != 'left'` with a heartbeat in the last 45s.
   - **Problem:** The product requires displaying **Peers currently in meetings** (`in_call` in non-expired active matches) separately from **Available peers** (`searching`/`waiting` in lobby). Showing total lobby+call count as "Peers in meetings" is inaccurate.

6. **Missing Server-Authoritative Call Expiry Timestamps (`formatMatchResponse`)**
   - `formatMatchResponse()` calculates `remaining_seconds` dynamically at response time, but omits `call_started_at`, `call_expires_at`, `preview_expires_at`, and `server_time` in ISO-8601 UTC format.
   - **Problem:** Network latency skews `remaining_seconds` between Peer A and Peer B, and clients cannot reliably reconcile backgrounded timers against server UTC time.

7. **Passive Meeting Expiration Instead of Authoritative Lifecycle**
   - Active calls only transition to `completed` inside `getNextMatch()` or `getActiveMatchPayload()` when a client polls. If one or both clients disconnect, the call stays `in_call` indefinitely in DB counts (`peers_in_meetings_count` would be inflated by stale meetings).

---

## B. Required Backend Changes

| # | Priority | Feature | Current Problem | Required Backend Behaviour | API / DB Change |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **1** | **Mandatory** | **Skip Precedence & Atomic Conflict Resolution** | `skip` and `connect` racing on preview row can leave ambiguous status or trigger auto-connect. | Lock match row (`lockForUpdate()`). Only transition to `in_call` if `match_status == 'preview'` AND `preview_expires_at > NOW()` AND neither user has `skip`/`block`. If `skip`/`block` arrives while `match_status == 'preview'`, atomically set `match_status = 'skipped'|'blocked'`, reject any concurrent `connect`, return `is_waiting: true` (never auto-create next match on Skip!). If `match_status == 'in_call'` already, return `409 Conflict` with authoritative `match` object so client reconciles cleanly. | Update `SpeedNetworkingService::handleMatchAction()`. Check `Idempotency-Key` header/field. |
| **2** | **Mandatory** | **Disable Preview Auto-Connect** | `expirePreviewMatch()` puts non-skipping peers into `in_call`. | When `preview_expires_at <= NOW()` and `!bothAccepted`, set `match_status = 'expired'`, `status = 'skipped'`, `ended_at = NOW()`. Move both participants to `status = 'idle'` or `'searching'` without starting a call. | Update `SpeedNetworkingService::expirePreviewMatch()`. |
| **3** | **Mandatory** | **Enforce Session Skip Exclusion (No Instant Re-Suggest)** | Section 5.B in `findOrCreateMatchForUser()` immediately recycles skipped peers. | Do **not** re-suggest peers in `speed_networking_event_skips` during the same active event session unless explicitly reset when starting a brand-new matching session/event. Keep permanent `speed_networking_blocked_peers` + `peer_blocks` excluded forever until unblocked. | Remove/gate Section 5.B in `SpeedNetworkingService::findOrCreateMatchForUser()`. |
| **4** | **Mandatory** | **Explicit `next_peer_required` / `idle` Participant State** | `heartbeat()` auto-assigns matches even when user has skipped/blocked and has not clicked **Find Next Peer**. | Accept `user_status = 'next_peer_required' | 'idle'`. When set, update `last_heartbeat_at` and return live counts, but **do not** run `findOrCreateMatchForUser()`. Matching starts **only** when `POST /next-match` is called or `user_status = 'searching'` / `'waiting'`. | Update `SpeedNetworkingApiController::heartbeat()` and `SpeedNetworkingService::heartbeat()`. |
| **5** | **Mandatory** | **Backend-Controlled Timer & Server UTC Timestamps** | Only relative `remaining_seconds` is returned; stale calls never expire if nobody polls. | Return `round_duration_seconds`, `call_started_at`, `call_expires_at` (`call_started_at + round_duration_seconds`), `preview_expires_at`, and `server_time` (all ISO-8601 UTC) in `join`, `next-match`, `match-action`, and `heartbeat`. Run a server-side sweep (at start of `heartbeat`/`next-match` + 10s Laravel scheduler) closing any `in_call` matches where `call_expires_at <= NOW()`. | Add `call_expires_at` column (or compute consistently), sweep query, update `formatMatchResponse()`. |
| **6** | **Mandatory** | **Live Meeting Participant Counts** | Returns total non-left count (`active_attendees_count`) instead of peers currently in meetings. | Compute and return `peers_in_meetings_count` (count distinct users in `match_status = 'in_call'` where `call_expires_at > NOW()` and heartbeat within 45s) and `available_peers_count` (count users in `searching`/`waiting` with heartbeat within 30s), alongside `active_attendees_count`. Exclude stale/expired matches. | Update `SpeedNetworkingService::heartbeat()` & `SpeedNetworkingApiController::heartbeat()`. |
| **7** | **Mandatory** | **Single Active Match Guarantee** | Simultaneous `findOrCreateMatchForUser()` calls could pair Peer C with two different users. | Lock **both** selected candidate `SpeedNetworkingParticipant` rows in deterministic `user_id` order (`ORDER BY user_id ASC ... FOR UPDATE`) and re-verify neither has an `active` match before inserting into `speed_networking_matches`. Optionally enforce partial unique index / mutex lock. | Update `SpeedNetworkingService::findOrCreateMatchForUser()`. |
| **8** | **Mandatory** | **Idempotent State Transitions** | Duplicate network retries for `connect`, `skip`, `block`, or `leave` can run twice. | Honor `Idempotency-Key` header or `idempotency_key` body param across `match-action`, `next-match`, and `leave` (cache response for 60s in Redis/DB per user+key). Repeated identical `skip` or `connect` returns the same result safely. | Add idempotency middleware or cache wrapper in `SpeedNetworkingApiController`. |
| **9** | **Mandatory** | **Blocked Peers Real-Time Consistency** | Blocking from directory or match must cancel uncommitted matches & prevent cached re-suggestion. | Keep bidirectional exclusion across `speed_networking_blocked_peers` & `peer_blocks`. In `store()`, cancel any `preview` or `in_call` match between the two users immediately. Also verify blocked peers are filtered out in `getSessionSummary()` if interaction never qualified as `in_call`/`completed` (note: per rules, previously met & completed calls may remain or be excluded per privacy policy — clarify in summary response). | Already partially implemented in `blockPeerInSpeedNetworking()`; add lock & ensure `match-action` `block` returns `blocked` without auto-fetching next match. |
| **10** | **Optional / Enhancement** | **Meeting Reconnection / State Reconciliation Endpoint** | Clients resuming from background or network loss rely on generic `heartbeat` or `join`. | Expose or formalize `GET /speed-networking/{eventId}/state` (or `GET /next-match`) returning the exact authoritative current state: `in_call`, `preview`, `next_peer_required`, `waiting`, or `completed`, plus active timestamps and summary availability. | Add lightweight `state` action on `SpeedNetworkingApiController` or standardize `GET /speed-networking/{eventId}/next-match`. |

### Security & Validation Rules
- Verify `$request->user()` is a registered/paid participant and passes `checkCircleAccess()` on every endpoint (`join`, `next-match`, `match-action`, `heartbeat`, `leave`, `summary`).
- Verify `$user` is `user_a_id` or `user_b_id` of `$matchId`/`$channelId` before applying any `match-action`. Return `403 Forbidden` otherwise.
- Validate `action` strictly as `in:connect,accept,skip,block`.
- Reject client-supplied duration overrides (`round_duration_seconds` must always come from `SpeedNetworkingEvent` DB config).

---

## C. Suggested API Contract (Adapted to Existing Laravel Routes)

Base URL prefix: `/api/v1/speed-networking` (with Sanctum `Authorization: Bearer <token>` and optional `Idempotency-Key: <string>` header).

### 1. Skip Current Suggested Peer
- **Endpoint:** `POST /speed-networking/{eventId}/match-action`
- **Request:**
```json
{
  "action": "skip",
  "peer_id": "9d8a1f20-...",
  "match_id": "m_104",
  "channel_id": "sn_ev1_r1_104",
  "idempotency_key": "ev1_m_104_skip"
}
```
- **Response (`200 OK` - Skip Accepted):**
```json
{
  "status": "success",
  "success": true,
  "is_waiting": false,
  "match_status": "skipped",
  "data": {
    "event_id": "ev_1",
    "match_id": "m_104",
    "channel_id": "sn_ev1_r1_104",
    "match_status": "skipped",
    "my_decision": "skip",
    "peer_decision": "pending",
    "both_accepted": false,
    "next_step": "next_peer_required",
    "is_waiting": false,
    "server_time": "2026-11-26T07:15:00.000000Z"
  }
}
```
- **Response (`409 Conflict` - Meeting was already atomically established before Skip arrived):**
```json
{
  "status": "conflict",
  "success": false,
  "message": "Meeting has already started with both participants.",
  "data": {
    "event_id": "ev_1",
    "match_id": "m_104",
    "channel_id": "sn_ev1_r1_104",
    "match_status": "in_call",
    "my_decision": "accepted",
    "peer_decision": "accepted",
    "both_accepted": true,
    "call_started_at": "2026-11-26T07:14:59.000000Z",
    "call_expires_at": "2026-11-26T07:19:59.000000Z",
    "server_time": "2026-11-26T07:15:00.000000Z"
  }
}
```

### 2. Block Suggested Peer
- **Endpoint:** `POST /speed-networking/{eventId}/match-action` (plus `POST /speed-networking/blocked-peers` for permanent global persistence)
- **Request:**
```json
{
  "action": "block",
  "peer_id": "9d8a1f20-...",
  "match_id": "m_104",
  "channel_id": "sn_ev1_r1_104",
  "reason": "Blocked during Speed Collaboration",
  "idempotency_key": "ev1_m_104_block"
}
```
- **Response (`200 OK`):**
```json
{
  "status": "success",
  "success": true,
  "match_status": "blocked",
  "data": {
    "event_id": "ev_1",
    "match_id": "m_104",
    "channel_id": "sn_ev1_r1_104",
    "match_status": "blocked",
    "my_decision": "block",
    "both_accepted": false,
    "next_step": "next_peer_required",
    "is_waiting": false,
    "server_time": "2026-11-26T07:15:01.000000Z"
  }
}
```
*(Also: `GET /speed-networking/blocked-peers` returns the updated list; `DELETE /speed-networking/blocked-peers/{peerId}` unblocks.)*

### 3. Find Next Peer (Explicit Request)
- **Endpoint:** `POST /speed-networking/{eventId}/next-match`
- **Request:** `{}` (authenticated user)
- **Response (`200 OK` - New Peer Suggested):**
```json
{
  "status": "success",
  "success": true,
  "is_waiting": false,
  "data": {
    "event_id": "ev_1",
    "title": "Founders Collaboration",
    "match_id": "m_105",
    "channel_id": "sn_ev1_r2_105",
    "agora_app_id": "...",
    "agora_token": "...",
    "current_round": 2,
    "total_rounds": 5,
    "round_duration_seconds": 300,
    "preview_duration_seconds": 15,
    "preview_expires_at": "2026-11-26T07:15:30.000000Z",
    "server_time": "2026-11-26T07:15:15.000000Z",
    "match_status": "preview",
    "my_decision": "pending",
    "peer_decision": "pending",
    "both_accepted": false,
    "is_waiting": false,
    "peer": {
      "id": "u_77",
      "name": "Aarav Patel",
      "designation": "Founder",
      "company": "ScaleLabs"
    }
  }
}
```
- **Response (`200 OK` - No Peers Available Right Now):**
```json
{
  "status": "waiting",
  "success": true,
  "is_waiting": true,
  "message": "No suitable peers are available right now.",
  "data": {
    "event_id": "ev_1",
    "status": "waiting",
    "match_status": "waiting",
    "is_waiting": true,
    "peers_in_meetings_count": 9,
    "available_peers_count": 0,
    "active_attendees_count": 10,
    "server_time": "2026-11-26T07:15:15.000000Z"
  }
}
```

### 4. Connect to Suggested Peer
- **Endpoint:** `POST /speed-networking/{eventId}/match-action`
- **Request:**
```json
{
  "action": "connect",
  "peer_id": "u_77",
  "match_id": "m_105",
  "channel_id": "sn_ev1_r2_105",
  "idempotency_key": "ev1_m_105_connect"
}
```
- **Response (`200 OK` - Both Accepted -> Meeting Active):**
```json
{
  "status": "success",
  "success": true,
  "match_status": "in_call",
  "data": {
    "event_id": "ev_1",
    "match_id": "m_105",
    "channel_id": "sn_ev1_r2_105",
    "agora_app_id": "...",
    "agora_token": "...",
    "round_duration_seconds": 300,
    "remaining_seconds": 300,
    "call_started_at": "2026-11-26T07:15:20.000000Z",
    "call_expires_at": "2026-11-26T07:20:20.000000Z",
    "server_time": "2026-11-26T07:15:20.000000Z",
    "match_status": "in_call",
    "my_decision": "accepted",
    "peer_decision": "accepted",
    "both_accepted": true,
    "is_waiting": false,
    "peer": { "id": "u_77", "name": "Aarav Patel" }
  }
}
```

### 5. Retrieve Active Meeting (also used for Reconnection)
- **Endpoint:** `GET /speed-networking/{eventId}/next-match` (or `GET /speed-networking/{eventId}/state`)
- **Response (`200 OK`):** Returns the active `in_call` or `preview` match with fresh `remaining_seconds`, `call_started_at`, `call_expires_at`, and `server_time`, or `{ "is_waiting": true, "match": null, "peers_in_meetings_count": 9 }`.

### 6. Leave Meeting / Session
- **Endpoint:** `POST /speed-networking/{eventId}/leave`
- **Request:** `{ "reason": "user_left" }`
- **Response (`200 OK`):** Finalizes any active call immediately, sets participant status to `left`, frees partner back to `searching`, and returns immediate session summary payload (regardless of remaining meeting timer!).

### 7. Retrieve Meeting Summary
- **Endpoint:** `GET /speed-networking/{eventId}/summary`
- **Response (`200 OK`):**
```json
{
  "status": "success",
  "success": true,
  "data": {
    "completed": true,
    "has_met_all_peers": false,
    "message": "Your collaboration summary is ready.",
    "total_rounds": 5,
    "rounds_completed": 2,
    "total_interactions_count": 2,
    "qualifying_peers_count": 1,
    "interacted_peers": [
      {
        "id": "u_77",
        "name": "Aarav Patel",
        "interaction_duration_seconds": 145,
        "p2p_logged": true,
        "p2p_meeting_id": "p2p_55",
        "meeting_notes": ""
      }
    ]
  }
}
```

### 8. Get Live Speed Collaboration Participant Count
- **Endpoint:** `POST /speed-networking/{eventId}/heartbeat`
- **Request:**
```json
{
  "user_status": "waiting"
}
```
*(Pass `"user_status": "next_peer_required"` when waiting for user to press "Find Next Peer" so server returns live counts without auto-matching.)*
- **Response (`200 OK`):**
```json
{
  "status": "waiting",
  "success": true,
  "is_waiting": true,
  "active_attendees_count": 14,
  "peers_in_meetings_count": 9,
  "available_peers_count": 5,
  "has_active_match": false,
  "match": null,
  "last_heartbeat_at": "2026-11-26T07:16:00.000000Z",
  "server_time": "2026-11-26T07:16:00.000000Z",
  "data": {
    "event_id": "ev_1",
    "is_waiting": true,
    "active_attendees_count": 14,
    "peers_in_meetings_count": 9,
    "available_peers_count": 5,
    "has_active_match": false,
    "match": null,
    "server_time": "2026-11-26T07:16:00.000000Z"
  }
}
```

### 9. Get Backend-Configured Meeting Duration
- **Endpoint:** `GET /speed-networking/{eventId}` (already handled via `SpeedNetworkingApiController::show`) & included on every match response (`round_duration_seconds`).
- **Expected Fields:** `round_duration_seconds` (e.g., `300` for 5m, `600` for 10m), `break_duration_seconds`, `total_rounds`, `scheduled_start_time`, `scheduled_end_time`, `server_time`.

### 10. Reconcile User State After Reconnecting
- **Endpoint:** `POST /speed-networking/{eventId}/heartbeat` or `GET /speed-networking/{eventId}/next-match`
- **Behavior:** Server checks `scheduled_end_time <= NOW()`, expires any timed-out calls (`call_expires_at <= NOW()`), expires any timed-out previews (`preview_expires_at <= NOW()`), and returns authoritative state (`event_ended`, `in_call` with synced `call_expires_at`, `preview`, or `waiting`) without creating duplicate `SpeedNetworkingMatch` rows.

---

## D. Concurrency & Race-Condition Resolution

All state-mutating operations (`handleMatchAction`, `findOrCreateMatchForUser`, `leaveEvent`, `expirePreviewMatch`, `blockPeerInSpeedNetworking`) must run inside `DB::transaction(...)` with pessimistic row locking (`->lockForUpdate()`).

1. **User A presses Skip while User B presses Connect:**
   - Both transactions attempt `SELECT ... FROM speed_networking_matches WHERE id = ? FOR UPDATE`.
   - **Case 1 (Skip acquires lock first):** Row is `match_status = 'preview'`. Skip updates `user_a_decision = 'skip'`, `match_status = 'skipped'`, `status = 'skipped'`, records `SpeedNetworkingEventSkip`, commits. Connect then acquires lock, sees `match_status == 'skipped'`, refuses transition to `in_call`, returns `match_status: 'skipped', peer_decision: 'skip'`. Skip wins!
   - **Case 2 (Connect acquires lock first while User A already pressed Skip locally):** Connect only accepts User B (`user_b_decision = 'accepted'`). Because User A was `pending`, `match_status` REMAINS `preview` (uncommitted!). Skip then acquires lock, sees `match_status == 'preview'` -> Skip STILL takes precedence over the uncommitted single-sided Connect and atomically cancels the preview (`match_status = 'skipped'`). Next heartbeat tells User B `peer_decision = 'skip'`.
   - **Case 3 (Both had accepted and `in_call` was already committed before Skip arrives):** Skip acquires lock, sees `match_status == 'in_call'`, refuses preview skip and returns `409 Conflict` with authoritative `in_call` state (or if user intends to leave an active call early, client calls `next-match`/`leave`).

2. **Both participants press Connect simultaneously:**
   - First transaction sets `user_x_decision = 'accepted'`, sees partner is `pending`, keeps `match_status = 'preview'`.
   - Second transaction acquires row lock, sees partner is already `accepted`, atomically sets `user_y_decision = 'accepted'`, `match_status = 'in_call'`, `call_started_at = NOW()`, `call_expires_at = NOW() + round_duration_seconds`, and updates both participant rows to `in_call`. **Exactly one** `in_call` transition occurs; no duplicate rounds are counted.

3. **User A blocks User B while User B is accepting:**
   - Block acquires row lock (and lock on `speed_networking_blocked_peers`), inserts permanent block, marks match `match_status = 'blocked'`, `status = 'skipped'`, frees partner to waiting/idle.
   - User B's in-flight `connect` sees `match_status == 'blocked'` or `SpeedNetworkingBlockedPeer::exists()`, aborts connect, moves User B out immediately. Block ALWAYS wins over connect.

4. **Two matching requests (`findOrCreateMatchForUser`) try to assign Peer C simultaneously:**
   - Before locking a candidate, query candidate IDs, then acquire `lockForUpdate()` on **both** `$userId` and `$candidateUserId` `speed_networking_participants` rows in **sorted UUID order** (`min($u1, $u2)` first, `max($u1, $u2)` second — eliminates deadlocks!).
   - Inside the lock, re-check that neither user has an active `preview`/`in_call` match and both still have status in `[searching, waiting, lobby, registered]`. If Peer C was just claimed by another transaction, skip Peer C and pick the next candidate.

5. **One participant leaves while the other is connecting:**
   - `leaveEvent()` locks participant + active matches. Preview matches are closed as `skipped`, `in_call` matches are finalized as `completed` with `duration_seconds` computed up to `NOW()`, partner is moved back to `searching`. Concurrent `connect` sees match no longer active and returns `peer_skipped` / `waiting`.

6. **Meeting expiration occurs while a participant is offline:**
   - Server computes `call_expires_at = call_started_at + round_duration_seconds`.
   - A 10-second scheduled job (plus pre-check at top of `heartbeat()` / `nextMatch()`) marks any match where `match_status = 'in_call' AND call_expires_at <= NOW()` as `completed` with `ended_at = call_expires_at` and `duration_seconds = round_duration_seconds`, moving active participants to `searching` / `idle`.
   - When offline participant reconnects and calls `heartbeat`/`next-match`, they immediately receive the finalized state without getting stuck in an expired room.

---

## E. Backend Implementation Checklist

- [ ] **Schema Migration:** Add nullable `call_expires_at` (`timestamp`, indexed) to `speed_networking_matches`; ensure indexes on `(event_id, status, match_status)` and `(event_id, user_a_id, status)` / `(event_id, user_b_id, status)`.
- [ ] **Disable Preview Auto-Connect:** Update `SpeedNetworkingService::expirePreviewMatch()` so expired previews transition to `match_status = 'expired'`, `status = 'skipped'`, never `in_call`.
- [ ] **Remove Instant Skip Recycling:** Remove or disable Section 5.B in `SpeedNetworkingService::findOrCreateMatchForUser()` so `speed_networking_event_skips` peers never reappear during the same matching session.
- [ ] **Atomic Skip/Block/Connect Locking & Conflict Handling:** Update `handleMatchAction()` to lock the match row, enforce Skip precedence over single-sided `preview` accepts, return `409` if `in_call` was already committed, and return `next_step: 'next_peer_required'` without auto-matching.
- [ ] **Deadlock-Free Dual-Row Candidate Locking:** Update `findOrCreateMatchForUser()` to sort `(userId, candidateId)` and lock both `speed_networking_participants` rows before creating `SpeedNetworkingMatch`.
- [ ] **Authoritative UTC Timestamps:** Update `formatMatchResponse()` to always include `round_duration_seconds`, `call_started_at`, `call_expires_at`, `preview_expires_at`, and `server_time` (ISO-8601 UTC).
- [ ] **Authoritative Call & Preview Expiration Sweep:** Run automatic expiry sweep at start of `heartbeat()` / `nextMatch()` and register a scheduled Artisan command / queue tick every 10–15 seconds.
- [ ] **Respect `next_peer_required` User Status in Heartbeat:** Skip auto-matching in `heartbeat()` when `user_status` is `next_peer_required` or `idle`.
- [ ] **Split Live Meeting Counts:** Return accurate `peers_in_meetings_count` (strictly `in_call` with non-expired `call_expires_at` and recent heartbeat) and `available_peers_count` in `heartbeat()` responses.
- [ ] **Idempotency Support:** Respect `Idempotency-Key` header / `idempotency_key` param on `match-action`, `next-match`, and `leave`.
- [ ] **Write Feature / Concurrency Tests:** Test concurrent Skip+Connect, double Connect, Block+Connect, double candidate assignment, and server-side meeting expiration in PHPUnit/Pest.
