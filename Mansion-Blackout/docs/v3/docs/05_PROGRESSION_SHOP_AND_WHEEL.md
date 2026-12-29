# 05 — V3 progression, cosmetic shop, Roblox pass and free win wheel

## 1. V3 economy and entitlement rules
Thresholds depend on **lifetime wins**, forever:
- Gun / Boost Circle / Default Beast / core Scan free.
- 3 wins: Scythe (V2).
- 5 wins: Freeze B Circle.
- 7 wins: Wallbreaker.
- 10 wins: Fist.
- Fire Beast cosmetic costs 10 **spendable win credits** once, optional. Spending credits must not reduce lifetime wins or relock Scythe/Circle/Wallbreaker/Fist.
- Ice Beast cosmetic one-time game-pass ownership; base configured price **10 Robux**. Not a paid ability; no advantage and no requirement for power. Paid purchase does not grant wins, credits or wheel chance.
- Both modes display clearly; qualifying wins award same multiplier to lifetime and credits. Practice/bots/dev previews never write real progression. No paid wheel spins, extra odds, Robux conversion or other currency. This is a free earned reward event, not a purchasable lottery.

## 2. Profile migration (inspect actual V2)
Use existing trusted ProfileService/storage library if sound. V2 proposed schemaVersion 2, wins, preferredWeapon and recentAwardReceipts. Actual store fields may differ; take inventory and confirm namespace, keys, migrations, existing ownership. Use same durable key/namespace where feasible and backward-safe versioned transforms; avoid blind new store that loses history. If namespace change required, migration must be proven atomic/idempotent/recoverable; do not double-credit or overwrite. Never reset real profiles by assuming missing fields after error.

### Proposed V3 shape
```luau
type ProfileV3 = {
    schemaVersion: number, -- 3
    lifetimeWins: number,
    winCredits: number,
    ownedSkins: {[string]: boolean}, -- Fire true once purchased; Default derived
    preferences: {
        weapon: "Gun" | "Scythe" | "Fist",
        circle: "Boost" | "Freeze",
        ability: "None" | "Wallbreaker",
        skin: "Default" | "Fire" | "Ice",
    },
    awardReceipts: {[string]: {amount: number?, completedAt: number}},
    purchaseReceipts: {[string]: {itemId: string, priceCredits: number, at: number}},
    migratedFromVersion: number?,
    updatedAt: number?,
}
```
Ice ownership is trusted platform game-pass truth, not a writable boolean in profile. Persist selected Ice preference (validated against current checked ownership when equipping), not false entitlement. If current ownership check unavailable fail closed (use Default/owned Fire), show pending/unavailable; don't erase desired preference just because transient check failed. Preserve original V2 preference where valid, all previous receipt IDs/dedup retention. If actual V2 unlock data valid (e.g. explicit entitlement legitimately earned), migrate without losing. Never invent previous purchases.

### Migration algorithm (inside atomic UpdateAsync or trusted equivalent)
1. On confirmed absent profile create V3 with wins=0, credits=0, defaults; if load/network error do **not** initialize or overwrite existing.
2. If legacy V2 confirmed wins integer >=0 and no V3 migration marker, set lifetimeWins=wins, winCredits=wins (initial earned spendable balance), preserve prior receipts/awards and preferredWeapon if threshold valid, new circle Boost, ability None, skin Default. If actual previous economy fields exist, reconcile according to verified schema, don't duplicate existing credit. Mark V3 in same atomic transform.
3. If already V3, validate and preserve lifetime/credits/ownership/receipts, fill only legitimately missing default fields, never reinitialize credits from lifetime (would refund spent Fire). Reject unsupported future schema or ambiguous/corrupt record safely and mark Unavailable; do not silently downgrade.
4. Keep legacy read aliases only if actual other code needs migration compatibility; one canonical truth. V3 awards update lifetime and credits atomically. Audit all old V2 `wins += 1` or profile writes and replace; prevent split old/new economy.
5. Use bounded retry/backoff with real store budget, per-user serialized updates or tested session-locking/merge rules. Keep non-yielding UpdateAsync transform pure, no remote/side effects inside. Preserve existing safe receipt retention and V2 dedup horizon. If reverting game code, older writers must preserve unknown V3 fields and never reset economy; release rollback plan must be data-compatible.

### Readiness
Profiles Loading/Ready/Unavailable; do not overwrite load failure as zero. Qualifying eligible human must have ready profile and character. Practice may permit loaded-safe defaults without persistence if data unavailable and clearly labeled; never let such fallback into qualifying. Ice ownership check can be pending independently of core wins; does not block whole qualifying match if default skin viable. Display server confirmed values and pending saves. Use authoritative revision.
- Use existing receipt key per player `roundId` for awards, stable unique operation IDs. UpdateAsync check receipt then apply amount 1–5 exact from immutable round outcome, atomically increment both fields and insert record. Existing V2 receipt migration prevents double award across version. No client-reported amount, no UI click triggers award. Retry uncertain commits with same receipt. Bound retention to actual allowed retry horizon, don't prune while retry possible; document crash/outage limitations and shutdown best-effort. No phantom promises.
- Purchase operations and award operations serialize/merge safely, including concurrent rejoin/another server; preference updates do not overwrite credits/ownership/receipts. A client purchase correlation ID is not trusted price or grant entitlement. Fire ownership itself is permanent dedup truth and atomic spend.
- On read/write failure display actual status, no fake reward or paid ownership, no failing match mutation. No DataStore writes for bots or preview, no live test destructive resets.

## 3. Fire Beast — purchase with earned credits
Shop card uses original Fire skin artwork/model and exact "10 win credits" cost. Lifetime count displayed separately. At 9 credits reject; at 10 or more can buy once. If lifetime≥10 but credits<10 due to spend, still unlock Fist; no Fire purchase without balance (if already owned, Equip not Buy). No automatic purchase when threshold reached.
```text
client clicks Buy Fire (explicit, own profile, lobby/intermission)
 -> server validates sender, phase, profileReady, fixed catalog item, no in-flight duplicate, not already owned
 -> server writes UpdateAsync transform:
       validate latest profile V3
       if ownedFire: no charge, return already owned
       if winCredits < 10: no change, insufficient
       else: winCredits -= 10; ownedSkins.Fire = true
             write purchase receipt in same update
 -> on durable success reconcile returned profile and send private ShopFeedback
 -> user selects Fire as next Beast cosmetic
```
- Cost constant server-side, no client price/quantity/target ID. Atomic ownership+spend avoids double charge if repeated clicks, concurrent sessions, timeout after commit. If response uncertain, retry same operation/ownership check, never blindly subtract again. If owned already, no spend even across stale requests. If credits updated by award concurrently, merge latest durable record. No refund mechanic required. Save status explicit.
- All Fire cosmetic selection server checked, dev preview only nonpersistent in Practice. Shop purchase may be disabled during Dev preview mode to avoid user accidentally spending while testing; show explicit normal mode requirement, no persistence from preview.
- Ensure purchase doesn't grant Freeze, Wallbreaker, Fist or change win threshold. Fire skin changes art only. Test profile 9/10/12, duplicate/concurrent clicks, uncertain commit/retry, rejoin, wrong sender/midround, old client price and dev preview.

## 4. Ice Beast — legitimate 10 Robux permanent cosmetic
Use a Roblox **game pass** for a one-time ownership entitlement, not repeatable developer product. Verify current Roblox Creator documentation for supported MarketplaceService methods before implementing. Example APIs to verify: `MarketplaceService:UserOwnsGamePassAsync(userId, gamePassId)`, `MarketplaceService:PromptGamePassPurchase(player, gamePassId)`, `PromptGamePassPurchaseFinished`, `GetProductInfo(id, Enum.InfoType.GamePass)` or current supported replacement. Do not use developer-product `ProcessReceipt` incorrectly for a pass. No client writes paid entitlement.

### Creator setup and catalog
- Identify verified existing creator-owned universe/experience, correct place and creator/group account. Find existing Ice pass if any; don't create duplicate if already intended. If absent and authenticated supported creator workflow available, create a guaranteed cosmetic pass named e.g. "Ice Beast Skin" for THIS experience with original icon/description, configured sale base price exactly 10 Robux and appropriate platform settings. If owner-only manual action required, give exact dashboard steps; do not guess ID or silently publish wrong place. Do not buy the pass or spend Robux as creator/tester. Creation/configuration must be authorized by owner's requested release; no unrelated products. No paid item randomness.
- Record actual numeric GAME_PASS_ID in safe environment/project config (game pass ID public metadata, not a secret). Validate belongs to intended experience, for sale, base price=10 in verified workflow. Use actual platform price info if regional/dynamic pricing may affect shown amount; don't mislabel exact customer checkout if Roblox shows different price. If creator wants fixed global 10, verify available platform price/regional settings and document actual result. UI displays real verified price or "Unavailable", not fabricated. No auto-prompt, no external payments.
- If missing ID or failed verification, show Ice unavailable clearly in dev/staging, gate production release until owner config verified (this is a requested P1 feature and paid-entitlement P0 safety). Do not invent placeholders and call them complete. Provide smallest exact owner action: create/configure pass, obtain ID, set in project, verify ownership/prompt.
- Never store credentials/API keys in source or logs. Actual monetization must use official platform-supported workflow, not unofficial purchase endpoints or bypass.

### Ownership and purchase flow
1. On human profile ready/connect or relevant shop open, server check cached then official game-pass ownership with pcall/protected error handling, bounded refresh and cooldown; status Owned/NotOwned/Unavailable. No assumption that successful prompt means owned. Existing legitimate owners have Equip; nonowners see explicit Buy Ice with verified actual displayed platform price.
2. Player chooses buy, UI opens official platform purchase dialog on valid user click via supported API (server validates item/phase as appropriate, ensure once in-flight; never open from load/join/hover). Player may cancel. Do not simulate actual purchase, charge on behalf of user or auto-click prompt. Respect platform moderation and policies.
3. On purchase-finished event, ensure matching actual player/pass, treat as refresh trigger only, verify ownership via official server check with bounded retry to handle propagation delay. If owned, update server entitlement and private snapshot/Equip. If canceled/not confirmed, no entitlement. If check errors, pending/retry, fail closed. Do not grant solely from client boolean, arbitrary RemoteEvent, or callback for wrong product.
4. On next-round equip verify trusted ownership cache valid/fresh enough from official check, or refresh in lobby before lock; if unavailable fallback Default/Fire, no active-match cosmetic switch or permanent reset of preference. Do not make profile spend credits for Ice. Dev may preview skin in explicit Practice session without ownership, never permanent grant and never call purchase.
5. Test using mocked adapter and legitimate Roblox-supported test workflow/authorized known owner where possible, avoid spending Robux to test. Real product ID/config/ownership/prompt evidence separate from mocks. A canceled prompt must not unlock; simulated client spoof not unlock. Rejoin an actual owner and verify selects. Product/price mismatch prevents prompt until fixed; don't publish broken monetization.

## 5. Loadout selection
Profile-derived free unlocks: pure threshold function based on lifetimeWins, not credits. Owned Fire only from durable profile flag; owned Ice only official platform truth (or temporary authorized preview in Practice). Defaults always. Validate preference each lobby/intermission request and at lock. UI shows specific progress and ownership status. Lock immutable Beast loadout; Hider wears noob regardless preference. Do not allow midround equip/cosmetic or preference causing abilities active. Fallback Gun/Boost/None/Default on invalid current selection with specific UX; preserve valid saved preference if ownership service temporarily unavailable. Dev preview preferences separate from persistent. On /dev off restore original real preferences. See architecture.
### Unlock UI sequence
At profile confirmed lifetime reaches 3/5/7/10, send one nonintrusive toast/list (e.g. "Freeze B Circle unlocked") for thresholds crossed by wheel award. If +5 moves wins 2→7, unlock Scythe, Freeze, Wallbreaker together; not repeated every snapshot. Don't automatically equip. If Fist unlock at lifetime 10 and Fire available because credits >=10, show independent cards; buying Fire doesn't revoke Fist.

## 6. Free Spin the Wheel — every third completed round
The wheel is a **free gameplay reward multiplier**, no purchase, spin cost, Robux, credits payment, paid rerolls/boost or external prize. Odds visible; no client control over random result. All eligible winners in the same qualifying round get same award amount; eliminated/forfeited/loss/spectator get zero. Practice has separate cadence and preview, zero durable credits. Preserve V2 result eligibility.

### Exact distribution
| Award | Chance | Cumulative |
|---:|---:|---:|
| 1 | 60% | 60 |
| 2 | 25% | 85 |
| 3 | 9% | 94 |
| 4 | 5% | 99 |
| 5 | 1% | 100 |
Draw an integer uniformly from 1 to 100 using server RNG (Random.new / NextInteger with production randomness; injected deterministic RNG in tests). Map cumulative thresholds exactly: <=60 →1, <=85 →2, <=94 →3, <=99 →4, else 5. Validate configured weights integer nonnegative sum100; hard 5=>1%,4=>5%; proposed others adjustable only explicitly. Deterministic test enumerate 1..100 shows 60,25,9,5,1; actual sampling approximate distribution, not require exact observed ratio. Do not use visual sector geometry as RNG. No client seed, no server RNG predictable debug seed in production.

### Round counting and idempotent finalization
- Per server session track completedQualifyingRounds and completedPracticeRounds, increment exactly once for a finalized valid winner outcome (Beast all confirmed tags or living Hiders at deadline). Aborted/NoContest/setup failures do not consume sequence. Practice cannot advance qualifying. Round count includes matches, not each winner, player, tag or UI. Wheel every third successful completion (3,6,9...), shared result. Server session cadence explicitly documented; joining different server may see different count, no claim global network count. Do not reset count every map or player join.
- In RoundService finalization critical non-yielding transaction: freeze participant/ledger/outcome/winners; mark once; determine mode; if valid completed result increment relevant counter once; if modulo3==0 draw once, else multiplier1; save immutable outcome record with sequence, showWheel, multiplier, oddsVersion, eligible winning human IDs and award amount. Only qualifying human winners receive progression commands. Practice may animate amount but durable award=0.
- No RNG repeated on duplicate finalization, UI refresh, reconnection or persistence retry. Persist per-human stable receipt with award amount from frozen record; if retry use same ID and amount. If a server crash before durable write, same existing durability limitation; document. No player-requested reroll or action. Avoid revealing before outcome in a way that encourages intentional forfeits; draw at finalization/results, not prehunt. UI animate chosen result after server determined, award scheduling independent of animation/skip.
- Synchronized server result timestamps; send shared wheel state (roundId, count, result, animation deadline) to relevant connected round viewers, personalized AwardResult separate. Late/stale frames ignored. Nonparticipants can see public wheel result if spectating but no reward. After result, show actual +N or zero and saving status; pending/unavailable not durable confirmed.
- On repeated qualifying rounds no wheel at 1/2, wheel at 3, no at 4/5, wheel at 6. If two completed then abort, next successful completed is 3. If practice bot match between qualifying rounds 2 and 3, practice counter only. Dev mode practice. Test counts with fake RNG.

### Wheel presentation
Compact celebratory overlay in Results, not active Hunt. Show 5 sectors/labels 1×,2×,3×,4×,5× and exact odds in legend; if sectors proportional 1/5 tiny, ensure legible legend. If visually equal sectors, explicitly label odds to avoid implying equal chances. Animation from current angle to server selected segment, ease out 2.5–3 seconds, pointer agrees precisely; no client RNG picks outcome. Reduced motion/skip instantly reveals same result, no extra reward, no repeating animation on duplicate/rejoin. Show "ROUND MULTIPLIER: 5×" and personal "+5 wins and +5 credits" only if eligible final award, otherwise "No win this round", Practice practice-only. No paid upsell/shaming, no purchase button. Default credits and lifetime count update after authoritative saves; do not show fake confirmed unlock until profile confirms. Keep user UI collapsed preference recoverable and minimal. Sound cue original/authorized (no protected music reproduction).

## 7. Tests
Profile V2 migration once, 0/2/3/4/5/6/7/9/10 wins thresholds, credits distinct, shop Fire atomic purchase+receipt, double click/concurrent save, paid ownership validation and canceled prompt, no false unlock, dev previews nonpersistent, wheel odds exact boundary, cadence 1–6 with aborts/practice, multi-Hider win same amount, Hunter all-tag winner, losing awards 0, duplicate same receipt, stale UI, increased amount unlock crosses thresholds, pending persistence, real authorized ownership and product configuration documented. Use fake/isolated DataStore only for test unless authorized live test, no destructive production data operations.
