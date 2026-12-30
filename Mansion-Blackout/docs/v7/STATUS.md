# V7 • Implementation tracker

Copy into the independent working tree during implementation. These stages begin NOT RUN. Use ACTIVE, PASS, FAIL, BLOCKED and OUT OF SCOPE. Keep separate statuses for device and release checks.

| Stage | Objective | Cases | Status | Verified evidence, paths and blockers |
|---|---|---|---|---|
| 00 | Source isolation and mandatory phone Gun repair | A01–A03, M01–M30 | NOT RUN | — |
| 01 | Round ownership | A16–A18 | NOT RUN | — |
| 02 | Catalog and loadouts | A04–A18 | NOT RUN | — |
| 03 | Mansion geometry | B10–B19, E03–E19 | NOT RUN | — |
| 04 | Flash Step | B01–B21 | NOT RUN | — |
| 05 | Enhanced map vision | C01–C15 | NOT RUN | — |
| 06 | Dead Zone simulation | D01–D28 | NOT RUN | — |
| 07 | Visible field | C11–C14, D11–D18 | NOT RUN | — |
| 08 | Dash solver | E01–E19 | NOT RUN | — |
| 09 | Dash execution | E01–E26 | NOT RUN | — |
| 10 | Cross-feature integration | D19–D28, F01–F12 | NOT RUN | — |
| 11 | Production tests | A01–F13 | NOT RUN | — |
| 12 | Playtest and candidate | A01–F15, M01–M30 | NOT RUN | — |
| 13 | Release | F15–F18 | NOT RUN | — |

## Evidence per check

| QA ID | Map, role and device | Expected | Observed | State | Evidence | Fix and rerun |
|---|---|---|---|---|---|---|
| A01 | Source inventory | Independent V7 | — | NOT RUN | — | — |

## Record for each session

- Authorized mode, independent workspace, baseline revision and protected source manifest
- Actual source-to-place mapping and current tool versions
- Changed services, assets and corresponding acceptance IDs
- Device and independent client evidence, outstanding gaps, severity and next specific action
- Final tuning decisions and source of each changed default

## Release record

- [ ] Full candidate with all maps, metadata and assets. Record digest.
- [ ] Reviewed source revision, staged files, target branch and remote head.
- [ ] Automated tests, multiplayer, mobile and deployment evidence recorded separately.
- [ ] CI or merge outcome recorded, including deployment trigger state.
- [ ] Verified creator, universe, place, prior version, new version and time.
- [ ] Fresh-server test observed or marked unavailable.
- [ ] Rollback path preserves entitlements, data and earlier local projects.

## Mandatory mobile evidence

| Build | Device and input | Median walk distance without / with firing | Camera drag | Shots per 10s | Release / weapon switches | M01–M30 |
|---|---|---|---|---|---|---|
| Original baseline in isolated copy | Pending | — | — | — | — | NOT RUN |
| First repair | Pending | — | — | — | — | NOT RUN |
| Final integrated build | Pending | — | — | — | — | NOT RUN |
