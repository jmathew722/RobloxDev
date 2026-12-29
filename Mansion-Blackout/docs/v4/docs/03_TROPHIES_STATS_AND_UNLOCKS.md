# 03 — Hunter Statistics, trophies, atomic progression and earned weapon economy

## 1. User contract
Three Hunter stats Speed, Visibility, Hitbox, independent integer 0–5. All new profiles start 0/0/0. Upgrading one point costs exactly 5 trophies, no price escalation. Maxing one costs25, max all 75 from zero. Each upgrade persistent. Display current levels and actual spendable trophy balance in real top-menu stat panel, separate lifetime wins and unlocked content. The V3 credits currency is renamed Trophies; lifetime wins still drive weapon/class/ability thresholds. Flamethrower costs35 trophies permanent one-time unlock; Fire cosmetic10 trophies V3 preserved. No Robux stat/trophy purchase, no admin real credits. 
### Examples
- 5 trophies, Speed0, upgrade Speed →1, trophies0, Visibility0 Hitbox0 unchanged.
- 4 trophies → insufficient, no mutation.
- 25 trophies and Speed0 → five successful purchases Speed5, trophy0; sixth denied; no overspend.
- 75 trophies and all0 → fifteen increments across axes, all5, trophy0. Can choose order freely.
- lifetime10, trophies35, buy Flamethrower → trophy0, lifetime10 and Fist/Wallbreaker/Freeze/Scythe remain. 
- lifetime7, trophies10, buy Fire → trophy0, lifetime7 unchanged. Stat upgrades do not change skins or threshold unlocks.
- New rare reward instead of trophies gives lifetime win amount (including wheel) but no incremental trophy for that reward, permanent earned skin. See rewards.
- Admin preview 5/5/5 does not persist or deduct; actual normal profile still own levels when leave Practice.

## 2. Actual V3→V4 data migration
Inspect actual V3 store, keys/schema, receipt retention policies, saved preferences, owned Fire, prior wins migration, paid pass config. Prior formal V3 used `schemaVersion=3`, `lifetimeWins`, `winCredits`, `ownedSkins.Fire`, preferences, award/purchase receipts. Reuse same key/namespace and tested profile library, atomic migration transform. Do not start a new empty store or unsafe duplicate. Never overwrite on read failure. If real code stored trophies already, reconcile confirmed source once instead of duplicating. Preserve existing V2/V3 wins/credits/ownership and previous receipt IDs. 
### Proposed V4 record
```luau
type ProfileV4 = {
    schemaVersion: number, -- 4
    lifetimeWins: number,
    trophies: number,     -- canonical spendable balance
    hunterStats: {speed: number, visibility: number, hitbox: number},
    ownedWeapons: {[string]: boolean}, -- Flamethrower true if bought; default/threshold weapons derived
    ownedEarnedSkins: {[string]: boolean}, -- Fire purchase, Ice/Electric earned
    preferences: {weapon: string, circle: string, ability: string, skin: string},
    awardReceipts: {[string]: any}, -- actual V2/V3 and V4 immutable outcome records
    purchaseReceipts: {[string]: any}, -- existing Fire and V4 item/stat operations
    migrationVersion: number?,
    updatedAt: number?,
}
```
Actual shape may differ; no blind replacement. Ice/Electric paid ownership official marketplace truth, independent of permanent earned skins. Keep preference only valid via verified entitlement (fallback if temporary unavailable), do not fake pass owned. For V3 confirmed profile migrate `trophies = winCredits` once, copy lifetime, existing Fire to ownedEarnedSkins.Fire, preserve preferences and historical receipts, initialize missing stats0 and new weapon false, Ice/Electric earned flags false unless actual legitimate existing ownership from newer code, set schema marker in same atomic update. Do not set trophies=lifetimeWins if V3 credits spent; that would refund past purchases. V2 migration if needed follow original V3 verified migration once, then V4. If actual legacy field intentionally alias, one authority, not two writable balances. If record V4 already, preserve levels/spends/ownership; no repeated reset/recredit. Unknown future/corrupt records mark unavailable and seek safe recovery; avoid silent loss. 
### Load/save semantics
- Confirmed absence only creates defaults; failed I/O or uncertain load never creates over real data. Loading/Ready/Unavailable, safe UI state, qualifying eligibility only with ready data (existing V3 practice fallback policy may apply, clearly labeled).
- Use tested UpdateAsync or current trusted atomic adapter, pure transform on latest record, per-user queued/serialized operations or safe merge, bounded retries/backoff and budget. No yielding or external side effects inside transform. Multi-session writes must merge, not last-write overwrite. Preserve existing receipt dedup and pruning horizon; no prune while retry possible. DataStore shutdown/crash recovery limitations honest.
- Operation ID server generated stable correlation associated with own authenticated sender, kind and request sequence; never trust client chosen cost, target user or new level. Client correlation token bounded, reuse same accepted intent retry; duplicate same request must not buy another point. One in-flight upgrade/purchase per profile UI and server guard, server receipt persists actual outcome. New legitimate click can buy next level, not when stale UI/phase mismatch. Explicit click only.
- Receipts for old V3 awards/purchases retained so retry never duplicates. For V4 statutory upgrade spending, record operation ID, stat, old/new level, amount 5, timestamp atomically with subtraction and level increment. Replay same ID returns prior outcome, does not reapply; validate kind/stat against stored op; collision or stale version mismatch deny/reconcile. Receipt retention sufficiently long for retry, do not generate new op after uncertain commit. 
- For purchases ownership flag atomic spend ensures at-most-once even if duplicate new op. For rare earned reward actual committed receipt decides outcome, see separate doc. UI displays saving/pending not fake confirmed values. No operation from NPC or max preview.

## 3. Upgrade transaction
```text
User in lobby selects Upgrade Speed (or Visibility/Hitbox)
 -> native client sends statKind + request correlation token (no price or target level)
 -> server resolves Player and validates ready own profile, phase lobby/intermission before lock,
    not dev preview, allowed stat enum, rate/in-flight, current revision
 -> server maps stable operation ID to request
 -> atomic transform:
       current = valid latest profile V4
       if receipt already exists, return prior result, no new spend
       if level[stat] >=5: reject Maxed (no spend)
       if trophies<5: reject Insufficient (no spend)
       else trophies -=5; level[stat]+=1; write receipt
 -> reconcile actual committed returned profile/revision
 -> private snapshot and transaction feedback, unlock UI
```
No client arithmetic as authority, optimistic UI may show spinner only. Buttons remain disabled until server result/resync. Concurrent distinct operations cannot push level >5 or negative balance; at 5 credit two simultaneous upgrades different stats only one succeeds, other denied. Reject active-round stat changes; if lobby purchase pending and roster lock, policy: defer lock until pending op final or capture last confirmed snapshot safely; after lock no current round buff change, results apply next round. Do not let DataStore yields hold round FSM. 
- Optional Max All button not required; user can upgrade each point. If adding bulk buy, must explicit confirmation and exact remaining cost computed server atomically, no unauthorized spend. Prefer three Upgrade buttons only, no accidental all75 purchase.
- No resetting levels/refunds requested; do not implement rollback/spend undo or paid shortcuts. Admin preview separate and nonpersistent. Invalid levels nonfinite/fractional/clamped only migration safe; reject malformed requests. 
- Successful purchase state and UI actual test through real click, not display dummy. Show lifetime wins/trophies in top menu separately, 0–5 progress bars/segments, cost5, maxed, insufficient, processing. Show preview banner 5/5 not actual durable level while dev active. Actual Fire/Flamethrower shop cost labels; no "wins cost" ambiguous.

## 4. Effective stats integration
StatsRules pure functions and central config. At roster lock capture actual Hunter's verified stats if human, bots default0; authorized Practice preview max5; immutable for whole round. Hiders no Hunter modifiers. Role swap uses next chosen Hunter. All values finite and integer range. Client receives safe own levels/derived display parameters, not authority. 
### Speed
Example `upgradedBase = baseWalkSpeed * (1 + 0.025 * speedLevel)`, cap level5 →1.125. If actual V3 base speed intentionally set different, preserve and adapt. MovementModifierService computes effective movement once on state change:
```text
locked/staging/frozen -> 0 (when applicable)
Dash action -> bounded own movement envelope; interrupts conflicting active locomotion; no double stack
Wallbreaker -> upgradedBase * 2
Boost Circle with nearAny -> upgradedBase * 1.25
else -> upgradedBase
```
Dash movement governed by its own bounded path length/duration and attack recovery; speed stat should not expand dash distance or combine with wallbreak to become 2.5× or unsafe leap. Wallbreaker own 2× of upgraded base as previous rule, no boost compound. If Dash overlaps active Wallbreaker, proposed deny Dash while Wallbreaker active (or pause with validated collision), clear UI reason; do not change existing core cooldown hard values. After action expiry recompute from current valid modifiers. Hider base unaffected. Client speed hacks rejected/sanity checks aware of valid boosted/upgraded values; no claim perfect network physics. 
### Visibility
User calls Visibility stat; implement useful **environmental outline clarity/range** without violating signature hidden Hiders. Starting nominal ambient view distance actual V3 (example65 studs), +5 per level, max90 if65. Increase distance at which valid non-character environmental contour proxies/outline geometry present and optionally reduce distant environmental fade; maintain occlusion/depth and performance budget. Do not show normal colored environment, avatars/particles/names/shadows or target positions at any level. Through-wall Hider outline only authorized scan window as V2/V3, duration/cooldown unchanged. Do not increase detection radius/class occupancy with visibility stat (separate balance). 
- Audit actual renderer (viewport/black overlay/Highlight/raycast environment), culling/LOD. Use trusted locked visibility range; only register tagged actual environment, not Hider rigs, fire effects attached to Hider, skin shadows or destroyed proxies. Strict fail-closed during setup or asset missing. Update culling on actual camera/position efficiently, no full map scans every frame. Map max sizes and low-end device performance measured. 
- Spectator authorized Beast POV inherits same locked environment range/outline and authorized scan window, no ordinary Hider visuals. Bot Beast navigation/perception may consume authorized environment range if relevant, not hidden Hider location. Hider viewport remains normal.
### Hitbox
User wants hitbox upgrade, not actual giant characters. Use bounded **forgiveness** only on authoritative virtual tag sampling. Base standardized rig/collider unchanged for all skins, no larger collision, no actual reach beyond allowed. 
- Gun: current actual V3 canonical target volume and inflation, add at most +0.15 studs per level, max +0.75 vs initial; cap total inflation to reasonable verified capsule/OBB radius and half extents. Keep actual line-to-uninflated Hider body sample and current solid blocker checks, max range unchanged. Avoid tag behind wall when inflated volume intersects wall. 
- Scythe dash: primary path uses swept canonical contact hull; proposed edge tolerance +0.03 studs per level max+0.15 on continuous contacts, confirm credible true path/body proximity and clear current LOS; no remote path or wall pass. Room sweep still canonical exact room unchanged (no bonus room size).
- Fist: preserve user exact physical contact; no increased intentional range. Level may improve small sampling tolerance (base0.15, +0.02 per level cap0.25) to avoid missed true contact due to discrete replication, require actual uninflated body overlap or plausible continuous observed contact within tolerance and no blocker. Never tag someone simply inside circle/gun-expanded hull or behind wall. If physical proof impossible, no tag. 
- Flamethrower: proposed modest edge forgiveness +1° half-angle per level up to5°, or bounded +0.1 stud edge, not both if overpowered. Range fixed, continuous actual exposure and LOS not bypassed. No hitbox level change to destructive wall range, charge/recharge, energy, tag through wall or cosmetics. 
- Respect actual existing rig R6-style standardized blocky shape and physics, test same skin/variant identical. If actual V3 inflated volumes larger than intended, audit tune baseline, document. 
- Explain in UI tooltip: "Speed: makes Beast run faster", "Visibility: see more of mansion's outlines while Hiders remain hidden", "Hitbox: slightly more forgiving contact and aim." No deceptive promise Hiders become visible.
### Pure calculations and verification
Unit tests for level0/5/all int, invalid values, upgraded multiplier, visibility range, bonus cap, exact 5 cost/max, no stacking, threshold preservation, preview separation. Actual Studio tests measured WalkSpeed/movement, level5 with Boost/Wallbreaker/Dash, visibility cull level0 vs5 with Hider direct LOS hidden, gun near-edge valid and wall blocked, Fist still contact only, all skin colliders identical, round lock with pending purchases, role swap cleanup. 
## 5. Flamethrower unlock/purchase
Catalog item id stable "Flamethrower" with cost35 trophies. Shop button explicit native user click; server checks actual profile ready/lobby/not already owned/no preview. Atomic same record:
```text
if ownedWeapons.Flamethrower -> no debit, AlreadyOwned
else if trophies <35 -> reject
else trophies -=35; ownedWeapons.Flamethrower=true; record purchase receipt
```
Persist across rejoin; select one weapon only, current locked round unchanged; no client-owned state or paid game pass needed. UI displays Buy for35, insufficient or Owned/Equip; admin preview not persistent.
- Fire remains same atomic ownership cost10 trophies, preserving old V3 owned flag. Use one commerce service not independent subtract paths. 
- Test 34/35/36 balances, duplicate concurrent uncertain writes, profile migration and rejoin, wrong phase/user/cost, controls active only equipped weapon, no refunds on missed attack. 
