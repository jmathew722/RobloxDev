# V8 status

Case by case: [V8_TEST_RESULTS.md](V8_TEST_RESULTS.md). Published by the owner on 2026-12-30 as version 20; not yet checked on a live server.

| Stage | Work | State |
|---|---|---|
| 00 | Separate copy and mapping | Done |
| 01 | 10 s head start, one clock | Built and tested |
| 02 | Phone: hold the right side to fire while walking and turning | Built; tested by emulation, no real phone |
| 03 | Gun: one bullet a second, walls stop it | Built and tested |
| 04 | Entry arrows, 10 s scan | Built and tested |
| 05 | Extractor guide | Built and tested |
| 06 | Hide and show the lobby interface | Built and tested; not looked at |
| 07 | Movement and animation | Built, numbers tested; not looked at |
| 08 | House, lobby, five Beast looks | Built; Beasts and lobby drawn offline only |
| 09 | Skins and gemstones as single copies | Built and tested |
| 10 | Gem effects and icons | Built; not looked at |
| 11, 12 | Trading and settlement | Built and tested with two clients and power cuts; never against real data stores |
| 13 | Admin tests of the challenges | Built and tested |
| 14 | Verification | Done as far as a locked screen allows |
| 15 | Release | Pushed. Published by the owner as version 20 |

## Before players get it

1. Look at the lobby, the house, the five Beasts and the gem effects with the screen on.
2. Try walking, turning and firing with two thumbs on a real phone.
3. Try one trade between two accounts with things that do not matter.

## Publishing

Open `place/Mansion-Blackout.rbxl`, then File, Publish to Roblox As, Mansion Blackout, the existing place (`99136580835216`, experience `10796476059`), Overwrite. Afterwards restart the old servers.

**Going back:** saves become version 6 the first time they are written. Older code leaves them alone but cannot read them, so those players would see "wins can't be loaded" until V8 is back. Nothing is lost. Prefer fixing forward.
