# V11 test results

30 December 2026, on the Mac.

| Check | Result |
|---|---|
| `lune run tests/rules` | 148 passed, 0 failed |
| `lune run tests/visuals` (new) | 305 passed, 0 failed |
| `lune run tests/map` | 0 problems; solid parts, outlines, spawns and lamps equal V10's by checksum |
| `python3 -m unittest tools/visuals/test_realism.py` | 14 passed |
| `python3 tools/visuals/realism.py check` | 23 materials, 0 problems, 71 pictures not on Roblox |
| types, `selene src`, `stylua --check src tests` | clean |
| `rojo build` | both projects build |

## Not run

Every live test. Studio asks for a sign-in that only the owner can do. That includes the new `v11` tests (`skins`, `hands`, `menu`), which are written but have never been run, all earlier live tests on this version, pictures and frame times.
