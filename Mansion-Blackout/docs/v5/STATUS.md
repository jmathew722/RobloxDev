# V5 execution record

Copy this template to docs/V5_STATUS.md in the independent V5 working copy during execution. This is a blank tracker. No game implementation or publication is claimed. Use NOT RUN, ACTIVE, PASS, FAIL or BLOCKED. A partially exercised feature stays ACTIVE or BLOCKED. Include evidence even when a test fails.

| Stage | Work | Acceptance focus | State | Change paths and evidence |
|---|---|---|---|---|
| 00 | Inventory and reproduction | A01–A02 | NOT RUN | — |
| 01 | One round authority | B11–B14, C18–C20, F25 | NOT RUN | — |
| 02 | Permanent store and loadout | A03–A14 | NOT RUN | — |
| 03 | First playable match | B01–B14 | NOT RUN | — |
| 04 | Extractor and team conversion | C01–C20 | NOT RUN | — |
| 05 | Angel and protection | D01–D20 | NOT RUN | — |
| 06 | King's Challenge | E01–E08 | NOT RUN | — |
| 07 | Call of the Wild | E14–E24 | NOT RUN | — |
| 08 | Settlement | E09–E20, E25, F22 | NOT RUN | — |
| 09 | Appearance and controls | F01–F10 | NOT RUN | — |
| 10 | Bots and Seeker selection | F11–F20 | NOT RUN | — |
| 11 | Complete verification | A01–F25, G01–G02 | NOT RUN | — |
| 12 | Verified release | G01–G08 | NOT RUN | — |

## Evidence to record in the copy

- Original read-only project location, independent V5 root, baseline revision and any local-only files carried forward
- Game source of truth, mapped asset folders, capabilities, installed versions and actual commands used
- Build export, test environment, player count, device, role, map, revision and exact failure symptoms
- Config choices differing from DECISIONS.md and the observed reason
- Remaining blockers, impact on dependent work and the next available verification
- Most recent completed stage, current stage and next concrete task

## Per-case report

Copy each case ID and expectation from qa/ACCEPTANCE.md into docs/V5_TEST_RESULTS.md. Add an entry for each new regression. Keep earlier failures when attaching rerun results.

| ID | Conditions and action | Expected | Observed | State | Evidence or reproduction | Fix and rerun |
|---|---|---|---|---|---|---|
| A01 | Inspect scope | Isolated V5 | — | NOT RUN | — | — |

## Delivery checklist

- [ ] V4 preserved, correct independent repository and target verified
- [ ] Complete map, assets, models and original audio approved for the intended experience
- [ ] Data migration and rollback compatibility exercised with isolated profiles
- [ ] Rules checks, runtime, multiple clients, desktop, touch and gamepad results recorded separately
- [ ] Blocking defects resolved, test evidence and limitations reviewed
- [ ] Commit and artifact identity recorded for the actual release
- [ ] Remote SHA, branch and CI or review outcome independently verified
- [ ] Official universe, place and version recorded with previous recovery version
- [ ] Fresh-server smoke result or reason unavailable recorded
- [ ] Final report separates local changes, tests, Git, publication and live verification
