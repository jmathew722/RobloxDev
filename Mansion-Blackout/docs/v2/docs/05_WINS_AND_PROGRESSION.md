# 05 — Personal wins, free Scythe unlock and loadout persistence

## 1. User rules
- **Surviving Hider**: +1 win if still alive/active in the locked roster at the normal 180-second hunt end. Each survivor gets their own +1. A Hider eliminated or forfeited gets zero even if a teammate survives.
- **Hunter**: +1 win if Hunter confirmed-eliminated every locked Hider before deadline, using either Gun or Scythe. Not +1 per individual tag. If someone forfeits/reset/disconnects instead of being personally eliminated, that slot does not count as a confirmed tag; no Hunter win solely from everybody leaving.
- Abort/invalid setup: no credit. Spectators/lobby/new join: no credit.
- Lifetime wins from both roles count toward **3 wins** to unlock Scythe permanently. Gun always free and unlocked. No Robux/gamepasses/developer products, purchases, premium, trading or currency system.
- Choose **one** weapon preference in lobby/intermission before role lock, only equip if chosen Hunter. Hiders never have either weapon. Selection is not an extra weapon inventory system.

## 2. Immutable round outcome and award calculation
Maintain locked Hider roster and confirmed-elimination ledger separate from active/forfeit flags. Derive winners strictly server-side from immutable finalized round snapshot. Example pure logic:
```text
if outcome is Aborted or NoContest: award=[]
else if all locked Hiders have confirmed Hunter tag:
    award=[(hunterId, +1, HunterAllTags)]
else if resolution caused by timer expiration and Hunter match still valid:
    award = [(id,+1,HiderSurvived) for each locked Hider Active at deadline]
else: award=[]
```
Server performs one `FinalizeRound` transaction. Freeze outcome, participants/ledger, eligible winner IDs, roundId, completion timestamp. Compute awards exactly once, no yielding in transition, and prevent further attacks/status changes from modifying finalized result. A player leaving after a valid finalized award still qualifies; eligibility evaluated at authoritative completion, not when asynchronous save returns. Never award from client UI or after merely entering a score screen. Use immutable result as persistence input; do not recalculate from mutable later round.

### Examples
- 3-player game: Hunter tags one, second survives at timeout → survivor +1 only.
- 5-player game: Hunter tags all four including 3 tags in a single valid Scythe sweep → Hunter +1 exactly once.
- 4-player game: three survive → each gets +1, Hunter zero; if one reset, that reset player gets zero.
- Hunter tags two of three, third disconnects → no Hunter win, no contest, zero credits. Timer expires with living Hiders and another Hider left earlier → remaining alive Hiders get +1.
- Hunter disconnects/aborts → nobody gets win. No round outcome credit twice from duplicate finalization, reconnect or retry.
- At exact 0:00 reject late action; survivors at deadline get their points.

## 3. Persistent profile model
Inspect current game's existing data key, profile library, leaderboard, save/lock behavior first. Preserve existing valid wins; if V1 stored only session stats, introduce versioned persistent profile and do not invent previous wins. Use actual project storage adapter if sound. Otherwise use Roblox DataStoreService on server only, with UpdateAsync and robust protected calls. Studio test mode should use a test-only in-memory/fake adapter or isolated test store; never accidentally overwrite production profiles.

Example profile schema (adapt and document exact migration):
```luau
type ProfileV2 = {
    schemaVersion: number,          -- 2
    wins: number,                  -- nonnegative finite integer
    preferredWeapon: "Gun" | "Scythe",
    recentAwardReceipts: {           -- retained operation IDs for idempotence
        [string]: number,          -- roundId -> trusted epoch completedAt
    },
    updatedAt: number?,
}
```
Derived `scytheUnlocked = wins >= 3`. Do not store a second independent unlock truth that can drift; wins never decrease through normal gameplay. If an existing legitimate permanent entitlement/migration exists, document and preserve it without adding a store. Validate data and schema, clamp/repair only clearly invalid types per migration; do not silently reset good existing wins. Use namespaced per-user key such as `Player_<UserId>`; if migrating from an existing key, implement explicit migration/idempotency, never double-import or wipe data. DataStore callbacks may rerun; transform must be pure/non-yielding and never send UI/remotes or mutate external state. Server emits feedback only after resolved write.

### Load and readiness
1. Player enters lobby/spectator. Server loads profile with bounded retry/backoff + jitter and request-budget awareness. Set state `Loading`, `Ready` or `Unavailable`. Confirm loaded data before weapon entitlement/round readiness; never treat a failed load as a fresh zero-win profile and overwrite existing data.
2. New confirmed absent profile → wins 0 + preference Gun. Existing 2 wins → Scythe locked 2/3; >=3 → unlocked. Invalid stored preference fallback Gun server-side without destroying valid wins.
3. If DataStore remains unavailable show "Progress could not load; retrying" / clear waiting reason. Nonparticipant may spectate; default don't include unready profile in locked roster to avoid losing unrecordable wins. Continue serving others when >=3 eligible. Do not grant Scythe based on untrusted client or failed read.
4. On ready, send private profile snapshot. Display optional existing leaderboard wins only from trusted in-memory confirmed state, preserving expected public visibility if appropriate; private loadout details never broadcast.
5. If profile read races disconnect, cancel UI updates and do not add departed profile to ready roster.

### Award write and exactly-once intent
Use globally unique roundId, stable per-user receipt key (roundId is enough within per-user profile). Use one queued trusted award operation per winner; coalesce same roundId. Each operation includes `userId`, `roundId`, trusted completion epoch, amount exactly 1 and reason. Server must not accept arbitrary receipt IDs from clients.
- Server `UpdateAsync(profileKey, transform)` read/merges latest durable record, checks schema and receipt; if receipt exists, return unchanged (already credited); otherwise increment wins by 1 and record receipt in same atomic update. Never do GetAsync + SetAsync blind overwrite; never overwrite newer wins due to old preference save.
- On an uncertain timeout, retry **same receipt ID**, not a new award. Retry with bounded backoff and request-budget awareness; coalesce in-flight operations per user. Keep a serialized per-profile operation queue or robust existing session-locking profile adapter; merges must handle simultaneous servers and callbacks/retries without losing wins. Do not write client-calculated wins.
- Use the committed updated profile returned by reliable store path to reconcile local confirmed wins. UI can show `+1 win (saving...)` while pending; do not falsely label persisted or unlock until authoritative profile reflects >=3. Reconcile another server's updates without decreasing known confirmed wins.
- Receipt history has storage budget. Implement explicit retention policy: e.g., retain receipts during every allowed retry horizon (suggest 7 days or conservative bounded horizon), prune only when older than that horizon, **never** retry an operation after its receipt might be pruned. If storage pressure before safe pruning, report and fail/queue safely rather than evict active dedup IDs. Document actual policy and test. Avoid indefinite in-memory receipt growth. Do not claim mathematically unlimited exactly-once guarantees across indefinite outages.
- Profile writes can outlive a match or player leaving. Preserve pending award queue independent of Participant cleanup. Attempt completion on PlayerRemoving and BindToClose within real Roblox time/budget; no blocking endless retries. If a server crashes before any durable write or service is unavailable all shutdown, a pending in-memory award may be lost; document this actual limitation unless the project implements a tested durable recovery journal. Do not claim total crash-proof persistence.
- If a save remains pending/failed, distinguish from confirmed win in results, log relevant operation ID and reason without secrets, retry using same receipt, show non-disruptive status. Do not respawn round or duplicate awards on save errors. Tests with mock storage must cover uncertain commit then retry, cross-server update merge, duplicate callbacks, schema migration and save failure.

Illustrative pure transform (not drop-in code; handle invalid data/retention in real module):
```luau
local function applyAward(profile, award)
    assert(award.amount == 1)
    local nextProfile = validateAndCopy(profile)
    if nextProfile.recentAwardReceipts[award.roundId] ~= nil then
        return nextProfile
    end
    nextProfile.wins += 1
    nextProfile.recentAwardReceipts[award.roundId] = award.completedAt
    return nextProfile
end
```

Preference writes merge against latest profile, verify eligibility (Gun always; Scythe only wins>=3), and update only preference-related fields; never reset wins/receipts. If save fails, keep server-validated session preference with explicit save status and conservative fallback after rejoin. If preference persistence isn't in V1, implement it as useful convenience, but wins persistence and unlock restoration are P0.

## 4. Exclusive loadout lifecycle
1. Lobby shows Gun card, Scythe card, wins and progress. Gun default selected on first profile. Scythe locked if wins 0/1/2, progress "2 / 3 wins", clear "Win 1 more round to unlock". No paid shortcut.
2. At 3 confirmed wins, update UI once: "Scythe unlocked" and allow selecting. Do not automatically switch unless user wants; retain Gun preference.
3. User selects one valid weapon; client RequestWeaponPreference(weaponId); server checks profile/phase, allowed enum and unlock. Confirm through profile/safe snapshot. No UI fake unlock prior to authoritative approval.
4. At roster lock capture each participant's valid selected preference. Role assignment chooses Hunter; equip **exactly one** weapon based on locked preference (fallback Gun if unavailable/invalid), only when hunt action allowed. Hider selection simply saved for future Hunt role.
5. Strip old/duplicate tools from Backpack and character when equipping, guard respawns, no equipping the other weapon via remote/backpack manipulation. Server checks exact locked equip on every attack. Client input controller binds only actions of selected weapon.
6. No swap mid-match, no purchase flow, no dual-wield. If selection request arrives during lock/hide/hunt, reject with state sync. If progress unlocks during results, select after lobby cleanup.
7. Cleanup unequips both weapon models/tools from all participants and restores lobby actions. Preference persists to next round; lifetime wins remain. Hunter spectator sees approved weapon presentation, cannot use it.

## 5. Studio and deployment checks
- Use isolated test data namespace or in-memory adapter; do not run destructive resets on real player data. Test-only forced wins injection is server-side and Studio gated; no production remote for adding wins/unlock. Ensure DataStore settings/API access only configured as needed in appropriate private test environment; don't publish or enable live-write tests without creator permission.
- Test profile 0, 1, 2, 3, >3 wins; reload/rejoin preserves wins and unlock; simultaneous claims and duplicate round result; write timeout retries same receipt; no contest no credit; user leaves after valid result, pending award remains; read failure does not default overwrite; preference stale/midround not accepted; malicious remote attempts denied; wrong weapon attack always denied.
- Document which persistence tests were mocked and which actually verified with authorized Studio environment. No claim of live DataStore success without real test.
