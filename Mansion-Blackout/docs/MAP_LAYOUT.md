# Mansion map

Generated from `src/shared/MapLayout.luau` by `lune run tests/manifest`. Edit the data, not this file.

240 x 180 studs, three floors, 16 studs floor to floor. x runs west to east, z runs back to front.

To change a map, edit its tables in `src/shared/MapVariants.luau`, then run `lune run tests/map`. The Parts and the Seeker's outlines both come from that data.

## Compact (3 players)

### Ground

| Room | x | z | Connects to |
|---|---|---|---|
| West Parlor | -42 to -14 | 4 to 32 | Foyer, Service Hall |
| Foyer | -14 to 14 | 4 to 32 | West Parlor, Dining Room, Service Hall |
| Dining Room | 14 to 42 | 4 to 32 | Foyer, Service Hall |
| Service Hall | -42 to 42 | -6 to 4 | West Parlor, Foyer, Dining Room, Library, Rear Study, Kitchen |
| Library | -42 to -14 | -32 to -6 | Service Hall, Rear Study |
| Rear Study | -14 to 14 | -32 to -6 | Service Hall, Library, Kitchen |
| Kitchen | 14 to 42 | -32 to -6 | Service Hall, Rear Study |
| Sealed Vestibule | -14 to 14 | 130 to 158 | nothing: the Hunter waits here |

## Medium (4 players)

### Ground

| Room | x | z | Connects to |
|---|---|---|---|
| Parlor | -57 to -19 | 12 to 42 | Foyer, Cross Hall |
| Foyer | -19 to 19 | 12 to 42 | Parlor, Music Room, Cross Hall |
| Music Room | 19 to 57 | 12 to 42 | Foyer, Cross Hall |
| Cross Hall | -57 to 57 | 2 to 12 | Parlor, Foyer, Music Room, Library, Study, Gallery, Dining Room |
| Library | -57 to -28 | -20 to 2 | Cross Hall, Study, Conservatory |
| Study | -28 to -4 | -20 to 2 | Cross Hall, Library, Gallery, Guest Room |
| Gallery | -4 to 30 | -20 to 2 | Cross Hall, Study, Dining Room, Pantry |
| Dining Room | 30 to 57 | -20 to 2 | Cross Hall, Gallery, Kitchen |
| Conservatory | -57 to -20 | -42 to -20 | Library, Guest Room |
| Guest Room | -20 to 4 | -42 to -20 | Study, Conservatory, Pantry |
| Pantry | 4 to 28 | -42 to -20 | Gallery, Guest Room, Kitchen |
| Kitchen | 28 to 57 | -42 to -20 | Dining Room, Pantry |
| Sealed Vestibule | -14 to 14 | 130 to 158 | nothing: the Hunter waits here |

## LargerMedium (5 players)

### Ground

| Room | x | z | Connects to |
|---|---|---|---|
| Conservatory | -72 to -42 | 6 to 52 | Parlor, Cross Hall |
| Parlor | -42 to -14 | 6 to 52 | Conservatory, Grand Foyer, Cross Hall |
| Grand Foyer | -14 to 22 | 6 to 52 | Parlor, Dining Room, Cross Hall, Upper Lounge (stairs up) |
| Dining Room | 22 to 50 | 6 to 52 | Grand Foyer, Gallery, Cross Hall |
| Gallery | 50 to 72 | 6 to 52 | Dining Room, Cross Hall |
| Cross Hall | -72 to 72 | -4 to 6 | Conservatory, Parlor, Grand Foyer, Dining Room, Gallery, Study, Library, Pantry, Kitchen, Back Stair Hall |
| Study | -72 to -42 | -52 to -4 | Cross Hall, Library |
| Library | -42 to -8 | -52 to -4 | Cross Hall, Study, Pantry |
| Pantry | -8 to 16 | -52 to -4 | Cross Hall, Library, Kitchen |
| Kitchen | 16 to 50 | -52 to -4 | Cross Hall, Pantry, Back Stair Hall |
| Back Stair Hall | 50 to 72 | -52 to -4 | Cross Hall, Kitchen, Back Landing (stairs up) |
| Sealed Vestibule | -14 to 14 | 130 to 158 | nothing: the Hunter waits here |

### Upper

| Room | x | z | Connects to |
|---|---|---|---|
| Upper Hall | -42 to 72 | -4 to 6 | Music Room, Upper Lounge, Master Bedroom, Dressing Room, Guest Room, Game Room, Back Landing |
| Music Room | -42 to -14 | 6 to 52 | Upper Hall, Upper Lounge |
| Upper Lounge | -14 to 22 | 6 to 52 | Upper Hall, Music Room, Master Bedroom, Grand Foyer (stairs down) |
| Master Bedroom | 22 to 50 | 6 to 52 | Upper Hall, Upper Lounge |
| Dressing Room | -42 to -8 | -52 to -4 | Upper Hall, Guest Room |
| Guest Room | -8 to 16 | -52 to -4 | Upper Hall, Dressing Room, Game Room |
| Game Room | 16 to 50 | -52 to -4 | Upper Hall, Guest Room, Back Landing |
| Back Landing | 50 to 72 | -52 to -4 | Upper Hall, Game Room, Back Stair Hall (stairs down) |
