# Speed Networking Backend Implementation Guide
**Mutual Match Preview (`Connect` / `Skip` / `Block`) + Speed-Networking-Scoped Block & Unblock**

This document specifies all backend database changes, API contracts, JSON payloads, and matchmaking logic required to support the updated **Speed Networking** flow in `unity_app`.

---

## 1. End-to-End Flow Summary

1. **Both Peers Enter Event (`/join` or `/next-match` or `/heartbeat`)**
   - When Peer A and Peer B are both waiting/available in the same live Speed Networking event, the matchmaking engine pairs them **mutually** in a single DB record (`match_status = 'preview'`).
   - **Vice-Versa Visibility:**
     - Peer A receives `match` with `channel_id`, `match_id`, `match_status: "preview"`, and `peer = Peer B`.
     - Peer B simultaneously receives `match` (via `/join`, `/next-match`, or the next `/heartbeat`) with the **same** `channel_id` and `match_id`, `match_status: "preview"`, and `peer = Peer A`.
   - Neither peer joins the live video call yet. Both see the **Match Preview Screen** with 3 buttons: **Connect**, **Skip**, and **Block** (and a 15-second preview countdown).

2. **Connect (2-Sided Handshake)**
   - When Peer A taps **Connect**, the app calls `POST /speed-networking/events/{eventId}/match-action` with `action: "connect"` and begins sending heartbeats with `user_status: "accepted"`.
   - Peer A remains on the preview screen showing *"Waiting for Peer B to connect..."* while Peer B sees `peer_decision: "accepted"` (`"PEER READY"`).
   - When **both** Peer A and Peer B have tapped **Connect**:
     - Backend updates `match_status = 'in_call'`, sets `call_started_at = now()`, sets `both_accepted = true`, and returns the updated match payload.
     - Both peers transition together into the live Agora video call (`SpeedNetworkingInCall`) with the round timer running.
   - **Important:** Round timer (`remaining_seconds`), `current_round` increment, and `interacted_peers` history MUST ONLY start/record once `match_status = 'in_call'` (both peers connected). Preview-only, skipped, or blocked matches must **never** count as a completed round or appear in `/summary` or `/history`.

3. **Skip**
   - When either peer taps **Skip** (or the 15s preview countdown expires), the app calls `POST /speed-networking/events/{eventId}/match-action` with `action: "skip"`.
   - Backend immediately marks the match `match_status = 'skipped'`, logs the skip for this event (`speed_networking_event_skips`), and frees **both** Peer A and Peer B back to the pool so the other waiting peer is notified on their next 1-second `/heartbeat` (`is_waiting: true` / `match_status: "skipped"`) and can immediately match with someone else.

4. **Block & Unblock (Speed Networking ONLY — Permanent Across Current & Future Events)**
   - When Peer A taps **Block** during a Speed Networking preview, the app calls:
     - `POST /speed-networking/blocked-peers` (`peer_id`, `event_id`, `reason`)
     - `POST /speed-networking/events/{eventId}/match-action` (`action: "block"`, `peer_id`, `channel_id`, `match_id`, `reason`)
   - **Strict Scope Isolation:**
     - This block is stored in a dedicated `speed_networking_blocked_peers` table — **NOT** in the global `blocked_users` table (`POST /peers/{id}/block`).
     - Peer A and Peer B can still see each other on Timeline, Feed, Profiles, Chat, Circles, and 1-on-1 P2P meetings outside Speed Networking.
     - Inside **all** Speed Networking events (this event and every future Speed Networking event), matchmaking **bidirectionally** excludes any pair `(A, B)` where either `A` blocked `B` or `B` blocked `A`.
   - **Blocked Peers List & Unblock:**
     - Users can view their Speed-Networking-blocked peers via `GET /speed-networking/blocked-peers` (accessible from the Speed Networking Lobby and Waiting Room/Preview) and unblock via `DELETE /speed-networking/blocked-peers/{peerId}`.
     - Once unblocked, they become eligible to match in Speed Networking events again.

---

## 2. Database Schema Changes

### 2.1 `speed_networking_blocked_peers` (New Table)
Stores permanent Speed-Networking-only blocks across all events.

```sql
CREATE TABLE speed_networking_blocked_peers (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    blocker_id BIGINT UNSIGNED NOT NULL,
    blocked_id BIGINT UNSIGNED NOT NULL,
    event_id BIGINT UNSIGNED NULL,          -- Event where block originated (audit only)
    reason VARCHAR(255) NULL,
    created_at TIMESTAMP NULL,
    updated_at TIMESTAMP NULL,

    UNIQUE KEY uq_sn_blocker_blocked (blocker_id, blocked_id),
    INDEX idx_sn_blocked_blocker (blocked_id, blocker_id),
    CONSTRAINT fk_sn_block_blocker FOREIGN KEY (blocker_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_sn_block_blocked FOREIGN KEY (blocked_id) REFERENCES users(id) ON DELETE CASCADE
);
```

### 2.2 `speed_networking_matches` (Add Handshake Columns)
Add/update columns on your active match pairing table:

```sql
ALTER TABLE speed_networking_matches
    ADD COLUMN match_status VARCHAR(32) NOT NULL DEFAULT 'preview',
    -- Values: 'preview', 'in_call', 'completed', 'skipped', 'blocked', 'expired'
    ADD COLUMN user_a_decision VARCHAR(16) NOT NULL DEFAULT 'pending',
    -- Values: 'pending', 'accepted', 'skip', 'block'
    ADD COLUMN user_b_decision VARCHAR(16) NOT NULL DEFAULT 'pending',
    -- Values: 'pending', 'accepted', 'skip', 'block'
    ADD COLUMN preview_duration_seconds INT NOT NULL DEFAULT 15,
    ADD COLUMN preview_expires_at TIMESTAMP NULL,
    ADD COLUMN call_started_at TIMESTAMP NULL;
```

### 2.3 `speed_networking_event_skips` (Recommended New Table)
Prevents re-matching two peers who explicitly skipped each other within the same event.

```sql
CREATE TABLE speed_networking_event_skips (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    event_id BIGINT UNSIGNED NOT NULL,
    user_id BIGINT UNSIGNED NOT NULL,
    skipped_peer_id BIGINT UNSIGNED NOT NULL,
    created_at TIMESTAMP NULL,

    UNIQUE KEY uq_sn_event_skip (event_id, user_id, skipped_peer_id),
    INDEX idx_sn_event_skip_reverse (event_id, skipped_peer_id, user_id)
);
```

---

## 3. API Contracts (Exact Payloads Expected by Frontend)

Base prefix: `/api` (authenticated with Bearer token as usual).

### 3.1 Canonical `Match` Object Shape
Returned inside `/join`, `/next-match`, `/match-action`, and `data.match` inside `/heartbeat`:

```json
{
  "event_id": "42",
  "title": "Founders Speed Collaboration",
  "match_id": "981",
  "channel_id": "sn_42_981",
  "agora_token": "007eJx...",
  "agora_app_id": "your_agora_app_id",
  "current_round": 1,
  "total_rounds": 5,
  "round_duration_seconds": 180,
  "break_duration_seconds": 20,
  "remaining_seconds": 180,
  "preview_duration_seconds": 15,
  "match_status": "preview",
  "my_decision": "pending",
  "peer_decision": "pending",
  "both_accepted": false,
  "is_break_round": false,
  "is_waiting": false,
  "has_met_all_peers": false,
  "completed": false,
  "message": "Match found! Review peer profile to connect.",
  "peer": {
    "id": "108",
    "name": "Aarav Mehta",
    "designation": "Founder & CEO",
    "company": "FinFlow Labs",
    "avatar_url": "https://cdn.example.com/avatars/108.jpg",
    "city": "Mumbai",
    "bio": "Building B2B treasury automation for SMEs.",
    "industry": "FinTech",
    "skills": ["SaaS", "Payments", "Fundraising"],
    "connection_status": "none",
    "life_impacted_count": 24,
    "round": 1
  },
  "interacted_peers": []
}
```

#### Field Semantics Used by Frontend (`SpeedNetworkingMatchModel`)
| Field | Type | Description |
|---|---|---|
| `match_id` | string | Unique ID of the match pair record. |
| `channel_id` | string | Unique Agora channel ID shared by Peer A & Peer B for this match. |
| `match_status` | string | `"preview"` \| `"in_call"` \| `"skipped"` \| `"blocked"` \| `"completed"` \| `"waiting"` |
| `my_decision` | string | `"pending"` \| `"accepted"` \| `"skip"` \| `"block"` (computed for the requesting user!) |
| `peer_decision` | string | `"pending"` \| `"accepted"` \| `"skip"` \| `"block"` (computed for the matched partner!) |
| `both_accepted` | bool | `true` **only** when both `my_decision === "accepted"` and `peer_decision === "accepted"` (and `match_status === "in_call"`). |
| `preview_duration_seconds` | int | Countdown duration on the Match Preview screen (default `15`). |
| `remaining_seconds` | int | Remaining call seconds once `match_status === "in_call"`. |
| `is_waiting` | bool | `true` when no peer is currently paired with the user. |

> **Important Perspective Rule:** `peer`, `my_decision`, and `peer_decision` must ALWAYS be serialized from the **authenticated requesting user's** perspective:
> - If auth user is `user_a`: `peer = user_b`, `my_decision = user_a_decision`, `peer_decision = user_b_decision`.
> - If auth user is `user_b`: `peer = user_a`, `my_decision = user_b_decision`, `peer_decision = user_a_decision`.

---

### 3.2 `POST /api/speed-networking/events/{eventId}/join`
- Registers user as active/waiting in the session pool.
- Checks if user already has an active `preview` or `in_call` match; if not, attempts atomic matchmaking with an available peer (excluding blocked pairs & already-met/skipped peers).
- Returns `Match` object (`is_waiting: true` if nobody is free right now, or `match_status: "preview"` if matched).

---

### 3.3 `POST /api/speed-networking/events/{eventId}/heartbeat`
**Request Body:**
```json
{
  "user_status": "waiting"
}
```
Possible `user_status` values sent by frontend:
- `"waiting"` — user is in the Waiting Room radar screen (polled every 2s).
- `"preview"` — user is viewing the Match Preview card and hasn't tapped Connect yet (polled every 1s).
- `"accepted"` — user tapped Connect on the Match Preview card and is waiting for the peer (polled every 1s).
- `"in_call"` — user is inside the live Agora video call (polled every 3s).
- `"on_break"` — user is taking a 5/10 min break (`break_remaining_seconds` also sent).

**Response Body:**
```json
{
  "success": true,
  "data": {
    "active_attendees_count": 14,
    "has_active_match": true,
    "last_heartbeat_at": "2026-11-16T11:30:05Z",
    "match": {
      "...": "Same Canonical Match Object (Section 3.1)"
    }
  }
}
```

**Heartbeat Rules:**
1. If user is `"waiting"` and has no match, run matchmaking; if paired with someone, return `has_active_match: true` and `match` with `match_status: "preview"`.
2. If user is `"preview"` or `"accepted"`:
   - If the match expired (`preview_expires_at < now()` and not `both_accepted`), transition match to `expired`, return `has_active_match: false`, `match: { "is_waiting": true, "match_status": "skipped" }`.
   - If the partner skipped or blocked, return `has_active_match: false` and `match: { "is_waiting": true, "match_status": "skipped", "peer_decision": "skip" }`.
   - If partner tapped Connect (`peer_decision == "accepted"`) while user hasn't yet, return `match` with `peer_decision: "accepted"`, `both_accepted: false`.
   - If **both** tapped Connect, return `match` with `match_status: "in_call"`, `both_accepted: true`, `remaining_seconds: ...`.
3. Never mark `has_met_all_peers: true` or `completed: true` while other attendees are active in the event or while `current_round == 0` unless the event itself has ended! If other peers are simply busy in calls/previews, return `is_waiting: true` so the user stays in the Waiting Room.

---

### 3.4 `POST /api/speed-networking/events/{eventId}/match-action`
Called whenever a peer taps **Connect**, **Skip**, or **Block** on the Match Preview screen.

**Request Body:**
```json
{
  "action": "connect",
  "peer_id": "108",
  "channel_id": "sn_42_981",
  "match_id": "981",
  "reason": "Blocked during Speed Networking"
}
```
- `action`: `"connect"` | `"skip"` | `"block"`
- `channel_id`, `match_id`: optional identifiers of the previewed match.
- `reason`: sent only when `action == "block"`.

**Response Body Examples:**

1. **On `action: "connect"` (waiting for partner):**
```json
{
  "success": true,
  "data": {
    "event_id": "42",
    "match_id": "981",
    "channel_id": "sn_42_981",
    "match_status": "preview",
    "my_decision": "accepted",
    "peer_decision": "pending",
    "both_accepted": false,
    "is_waiting": false
  }
}
```

2. **On `action: "connect"` (partner already accepted -> BOTH ACCEPTED):**
```json
{
  "success": true,
  "data": {
    "event_id": "42",
    "match_id": "981",
    "channel_id": "sn_42_981",
    "agora_token": "007eJx...",
    "current_round": 1,
    "total_rounds": 5,
    "round_duration_seconds": 180,
    "remaining_seconds": 180,
    "match_status": "in_call",
    "my_decision": "accepted",
    "peer_decision": "accepted",
    "both_accepted": true,
    "is_waiting": false,
    "peer": { "...": "PeerProfile" }
  }
}
```

3. **On `action: "skip"` or `action: "block"`:**
```json
{
  "success": true,
  "data": {
    "event_id": "42",
    "match_id": "981",
    "match_status": "skipped",
    "is_waiting": true
  }
}
```
*(After `skip` or `block`, the app immediately calls `POST /speed-networking/events/{eventId}/next-match` if a new match wasn't directly returned in `data`.)*

---

### 3.5 `POST /api/speed-networking/events/{eventId}/next-match`
- Marks any stale active match for the user as finished/skipped if needed, sets user status to waiting, and immediately attempts to pair with the next eligible peer (excluding blocked peers, skipped peers in this event, and completed peers in this event).
- Returns either a new `Match` (`match_status: "preview"`) or `{ "is_waiting": true, "match_status": "waiting" }` (prefer returning `200 OK` with `is_waiting: true` instead of `404` when waiting for others to become free).

---

### 3.6 `GET /api/speed-networking/blocked-peers`
Returns all peers the authenticated user has blocked **in Speed Networking**.

**Response Body:**
```json
{
  "success": true,
  "data": {
    "blocked_peers": [
      {
        "id": "108",
        "name": "Aarav Mehta",
        "designation": "Founder & CEO",
        "company": "FinFlow Labs",
        "avatar_url": "https://cdn.example.com/avatars/108.jpg",
        "city": "Mumbai",
        "industry": "FinTech",
        "blocked_at": "2026-11-16T11:20:00Z"
      }
    ]
  }
}
```
*(Frontend also accepts `data` directly as an array or `data.peers` / `data.items`.)*

---

### 3.7 `POST /api/speed-networking/blocked-peers`
Permanently blocks a peer from Speed Networking matching across all current and future Speed Networking events (does NOT affect global app blocks).

**Request Body:**
```json
{
  "peer_id": "108",
  "event_id": "42",
  "reason": "Blocked during Speed Networking"
}
```

**Response Body:**
```json
{
  "success": true,
  "message": "Peer blocked from Speed Networking events."
}
```

---

### 3.8 `DELETE /api/speed-networking/blocked-peers/{peerId}`
Unblocks the peer from Speed Networking matching so they can be paired again in current and future Speed Networking events.

**Response Body:**
```json
{
  "success": true,
  "message": "Peer unblocked from Speed Networking events."
}
```

---

## 4. Reference Backend Implementation (Laravel / PHP)

### 4.1 Routes (`routes/api.php`)
```php
Route::middleware('auth:sanctum')->prefix('speed-networking')->group(function () {
    Route::get('/active-event', [SpeedNetworkingController::class, 'activeEvent']);
    Route::get('/history', [SpeedNetworkingController::class, 'history']);

    // Speed-Networking-Scoped Block & Unblock
    Route::get('/blocked-peers', [SpeedNetworkingBlockController::class, 'index']);
    Route::post('/blocked-peers', [SpeedNetworkingBlockController::class, 'store']);
    Route::delete('/blocked-peers/{peerId}', [SpeedNetworkingBlockController::class, 'destroy']);

    Route::prefix('events/{eventId}')->group(function () {
        Route::get('/', [SpeedNetworkingController::class, 'show']);
        Route::post('/register', [SpeedNetworkingController::class, 'register']);
        Route::post('/verify-payment', [SpeedNetworkingController::class, 'verifyPayment']);
        Route::post('/join', [SpeedNetworkingController::class, 'join']);
        Route::post('/heartbeat', [SpeedNetworkingController::class, 'heartbeat']);
        Route::post('/next-match', [SpeedNetworkingController::class, 'nextMatch']);
        Route::post('/match-action', [SpeedNetworkingController::class, 'matchAction']);
        Route::post('/leave', [SpeedNetworkingController::class, 'leave']);
        Route::get('/summary', [SpeedNetworkingController::class, 'summary']);
    });
});
```

### 4.2 Matchmaking Eligibility Query (Bidirectional Block + Event Skip Filter)
When selecting an available peer `$candidateId` for `$userId` in `$eventId`:

```php
$candidate = SpeedNetworkingAttendee::query()
    ->where('event_id', $eventId)
    ->where('user_id', '!=', $userId)
    ->where('status', 'waiting')
    ->where('last_heartbeat_at', '>=', now()->subSeconds(10))
    // 1. Exclude peers already met in actual video calls (match_status IN ('in_call', 'completed'))
    ->whereNotExists(function ($q) use ($eventId, $userId) {
        $q->select(DB::raw(1))
            ->from('speed_networking_matches as m')
            ->where('m.event_id', $eventId)
            ->whereIn('m.match_status', ['in_call', 'completed'])
            ->where(function ($pair) use ($userId) {
                $pair->where(function ($a) use ($userId) {
                    $a->where('m.user_a_id', $userId)
                      ->whereColumn('m.user_b_id', 'speed_networking_attendees.user_id');
                })->orWhere(function ($b) use ($userId) {
                    $b->where('m.user_b_id', $userId)
                      ->whereColumn('m.user_a_id', 'speed_networking_attendees.user_id');
                });
            });
    })
    // 2. Exclude peers skipped in THIS event
    ->whereNotExists(function ($q) use ($eventId, $userId) {
        $q->select(DB::raw(1))
            ->from('speed_networking_event_skips as s')
            ->where('s.event_id', $eventId)
            ->where(function ($pair) use ($userId) {
                $pair->where(function ($a) use ($userId) {
                    $a->where('s.user_id', $userId)
                      ->whereColumn('s.skipped_peer_id', 'speed_networking_attendees.user_id');
                })->orWhere(function ($b) use ($userId) {
                    $b->where('s.skipped_peer_id', $userId)
                      ->whereColumn('s.user_id', 'speed_networking_attendees.user_id');
                });
            });
    })
    // 3. BIDIRECTIONAL PERMANENT SPEED-NETWORKING BLOCK FILTER (ALL EVENTS)
    ->whereNotExists(function ($q) use ($userId) {
        $q->select(DB::raw(1))
            ->from('speed_networking_blocked_peers as blk')
            ->where(function ($pair) use ($userId) {
                $pair->where(function ($a) use ($userId) {
                    $a->where('blk.blocker_id', $userId)
                      ->whereColumn('blk.blocked_id', 'speed_networking_attendees.user_id');
                })->orWhere(function ($b) use ($userId) {
                    $b->where('blk.blocked_id', $userId)
                      ->whereColumn('blk.blocker_id', 'speed_networking_attendees.user_id');
                });
            });
    })
    ->lockForUpdate()
    ->first();
```

### 4.3 Atomic Pair Creation (`match_status = 'preview'`)
Inside `DB::transaction(...)` when `$candidate` is found:

```php
$previewSeconds = 15;
$match = SpeedNetworkingMatch::create([
    'event_id' => $eventId,
    'user_a_id' => $userId,
    'user_b_id' => $candidate->user_id,
    'channel_id' => "sn_{$eventId}_" . Str::uuid()->toString(),
    'match_status' => 'preview',
    'user_a_decision' => 'pending',
    'user_b_decision' => 'pending',
    'preview_duration_seconds' => $previewSeconds,
    'preview_expires_at' => now()->addSeconds($previewSeconds + 3), // +3s network grace
]);

SpeedNetworkingAttendee::where('event_id', $eventId)
    ->whereIn('user_id', [$userId, $candidate->user_id])
    ->update(['status' => 'preview']);
```
Notice how both `user_a_id` and `user_b_id` immediately become `'preview'` on the **same** match record, so:
- `user_a` sees `user_b`'s profile immediately from the response.
- `user_b` sees `user_a`'s profile on `user_b`'s very next heartbeat (within 1–2s) or `/join`/`/next-match`!

### 4.4 `matchAction` Controller Logic
```php
public function matchAction(Request $request, string $eventId)
{
    $userId = $request->user()->id;
    $action = $request->input('action'); // 'connect' | 'skip' | 'block'
    $peerId = (string) $request->input('peer_id');
    $matchId = $request->input('match_id');
    $channelId = $request->input('channel_id');
    $reason = $request->input('reason');

    return DB::transaction(function () use ($userId, $eventId, $action, $peerId, $matchId, $channelId, $reason) {
        $match = SpeedNetworkingMatch::query()
            ->where('event_id', $eventId)
            ->when($matchId, fn($q) => $q->where('id', $matchId))
            ->when(!$matchId && $channelId, fn($q) => $q->where('channel_id', $channelId))
            ->where(fn($q) => $q->where('user_a_id', $userId)->orWhere('user_b_id', $userId))
            ->lockForUpdate()
            ->first();

        if ($action === 'block' && $peerId !== '') {
            SpeedNetworkingBlockedPeer::firstOrCreate(
                ['blocker_id' => $userId, 'blocked_id' => $peerId],
                ['event_id' => $eventId, 'reason' => $reason]
            );
        }

        if ($action === 'skip' && $peerId !== '') {
            SpeedNetworkingEventSkip::firstOrCreate([
                'event_id' => $eventId,
                'user_id' => $userId,
                'skipped_peer_id' => $peerId,
            ]);
        }

        if (!$match) {
            return response()->json([
                'success' => true,
                'data' => ['event_id' => $eventId, 'is_waiting' => true, 'match_status' => 'waiting'],
            ]);
        }

        $isUserA = ((string) $match->user_a_id === (string) $userId);
        $decisionCol = $isUserA ? 'user_a_decision' : 'user_b_decision';
        $partnerCol = $isUserA ? 'user_b_decision' : 'user_a_decision';
        $partnerId = $isUserA ? $match->user_b_id : $match->user_a_id;

        if ($action === 'skip' || $action === 'block') {
            $match->$decisionCol = $action;
            $match->match_status = ($action === 'block') ? 'blocked' : 'skipped';
            $match->save();

            // Free BOTH peers back to waiting pool immediately
            SpeedNetworkingAttendee::where('event_id', $eventId)
                ->whereIn('user_id', [$userId, $partnerId])
                ->update(['status' => 'waiting']);

            return response()->json([
                'success' => true,
                'data' => [
                    'event_id' => $eventId,
                    'match_id' => (string) $match->id,
                    'match_status' => $match->match_status,
                    'is_waiting' => true,
                ],
            ]);
        }

        if ($action === 'connect') {
            // If partner already skipped/blocked, tell user immediately
            if (in_array($match->match_status, ['skipped', 'blocked', 'expired']) ||
                in_array($match->$partnerCol, ['skip', 'block'])) {
                SpeedNetworkingAttendee::where('event_id', $eventId)
                    ->where('user_id', $userId)
                    ->update(['status' => 'waiting']);

                return response()->json([
                    'success' => true,
                    'data' => [
                        'event_id' => $eventId,
                        'match_id' => (string) $match->id,
                        'match_status' => 'skipped',
                        'peer_decision' => $match->$partnerCol,
                        'is_waiting' => true,
                    ],
                ]);
            }

            $match->$decisionCol = 'accepted';

            if ($match->$partnerCol === 'accepted') {
                // BOTH PEERS ACCEPTED -> START LIVE VIDEO CALL
                $match->match_status = 'in_call';
                $match->call_started_at = now();
                $match->save();

                SpeedNetworkingAttendee::where('event_id', $eventId)
                    ->whereIn('user_id', [$userId, $partnerId])
                    ->update(['status' => 'in_call']);
            } else {
                $match->save();
                SpeedNetworkingAttendee::where('event_id', $eventId)
                    ->where('user_id', $userId)
                    ->update(['status' => 'accepted']);
            }

            return response()->json([
                'success' => true,
                'data' => $this->serializeMatchForUser($match, $userId),
            ]);
        }

        return response()->json(['success' => true, 'data' => $this->serializeMatchForUser($match, $userId)]);
    });
}
```

### 4.5 Block & Unblock Controller (`SpeedNetworkingBlockController`)
```php
class SpeedNetworkingBlockController extends Controller
{
    public function index(Request $request)
    {
        $userId = $request->user()->id;

        $records = SpeedNetworkingBlockedPeer::with('blockedUser')
            ->where('blocker_id', $userId)
            ->latest()
            ->get();

        $peers = $records->map(function ($row) {
            $u = $row->blockedUser;
            return [
                'id' => (string) $u->id,
                'name' => $u->name ?? $u->display_name ?? 'Peer',
                'designation' => $u->designation ?? '',
                'company' => $u->company_name ?? $u->company ?? '',
                'avatar_url' => $u->avatar_url ?? $u->profile_photo_url ?? '',
                'city' => $u->city ?? '',
                'industry' => $u->industry ?? '',
                'blocked_at' => $row->created_at?->toIso8601String(),
            ];
        })->values();

        return response()->json([
            'success' => true,
            'data' => ['blocked_peers' => $peers],
        ]);
    }

    public function store(Request $request)
    {
        $request->validate(['peer_id' => 'required']);
        $userId = $request->user()->id;
        $peerId = (string) $request->input('peer_id');

        if ((string) $userId === $peerId) {
            return response()->json(['success' => false, 'message' => 'Cannot block yourself'], 422);
        }

        SpeedNetworkingBlockedPeer::firstOrCreate(
            ['blocker_id' => $userId, 'blocked_id' => $peerId],
            [
                'event_id' => $request->input('event_id'),
                'reason' => $request->input('reason', 'Blocked during Speed Networking'),
            ]
        );

        return response()->json([
            'success' => true,
            'message' => 'Peer blocked from Speed Networking events.',
        ]);
    }

    public function destroy(Request $request, string $peerId)
    {
        $userId = $request->user()->id;

        SpeedNetworkingBlockedPeer::where('blocker_id', $userId)
            ->where('blocked_id', $peerId)
            ->delete();

        return response()->json([
            'success' => true,
            'message' => 'Peer unblocked from Speed Networking events.',
        ]);
    }
}
```

### 4.6 Summary & History Filtering Rule
In `/events/{eventId}/summary` and `/history`:
- Count ONLY matches where `match_status IN ('in_call', 'completed')`.
- **Do NOT** count `'preview'`, `'skipped'`, `'blocked'`, or `'expired'` matches in `rounds_completed` or `interacted_peers`.
- Also double-filter `interacted_peers` to exclude any user currently in `speed_networking_blocked_peers` if desired, or keep historical completed calls separate from preview blocks (since blocking during preview never enters `in_call`, blocked preview peers will automatically be absent from `interacted_peers`).
