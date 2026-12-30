# V8 • Execution tracker

Copy to docs/V8_STATUS.md in the independent workspace. States are NOT RUN, ACTIVE, PASS, FAIL, BLOCKED or OUT OF SCOPE. All stages start unverified. See qa/ACCEPTANCE.md. Keep separate lines per test environment in the evidence report.

| Stage | Objective | Checks | State | Files, evidence or blocker |
|---|---|---|---|---|
| 00 | Source and baseline | A01–A08 | NOT RUN | — |
| 01 | Round authority | B01–B10 | NOT RUN | — |
| 02 | Touch controls | C01–C18 | NOT RUN | — |
| 03 | Gun flight | D01–D16 | NOT RUN | — |
| 04 | Tracking | E01–E20 | NOT RUN | — |
| 05 | Injector | F01–F13 | NOT RUN | — |
| 06 | Lobby and controls | G01–G10 | NOT RUN | — |
| 07 | Movement | H01–H13 | NOT RUN | — |
| 08 | Environment and skins | I01–I11 | NOT RUN | — |
| 09 | Inventory and migration | J01–J14 | NOT RUN | — |
| 10 | Effects and icons | K01–K12 | NOT RUN | — |
| 11 | Trade UI | L01–L15 | NOT RUN | — |
| 12 | Trade durability | M01–M17 | NOT RUN | — |
| 13 | Admin challenges | N01–N11 | NOT RUN | — |
| 14 | Verification | O01–O08 | NOT RUN | — |
| 15 | Release | P01–P07 | NOT RUN | — |

## Implementation and evidence

- Selected mode, independent path, protected source inventory, baseline SHA and actual place mapping
- Installed tool versions, original observed faults and screenshots from isolated copy
- Decisions that differ from RULES.md, evidence and reason
- Last completed stage, current highest risk and next concrete task

| Case | Build, device and actors | Fixture and action | Expected | Actual | Status | Evidence, repair and rerun |
|---|---|---|---|---|---|---|
| A01 | — | Compare original manifest | No changes | — | NOT RUN | — |

## Release record

- [ ] Real asset permissions and complete place artifact verified. Attach digest.
- [ ] All 203 checks assessed separately from reference examples.
- [ ] Mobile, remote viewpoints, migration, policy, trade failure and admin matrices recorded.
- [ ] Existing account entitlements and old-server rollout protection proved.
- [ ] Commit, remote and review or CI state recorded separately.
- [ ] Universe, creator, start place, previous version, new version and timestamp observed.
- [ ] New-server smoke test and rollback path recorded.
- [ ] Original local projects unchanged.
