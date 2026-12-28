# Mansion map

Generated from `src/shared/MapLayout.luau` by `lune run tests/manifest`. Edit the data, not this file.

240 x 180 studs, three floors, 16 studs floor to floor. x runs west to east, z runs back to front.

To change the map, edit the `ROOMS`, `DOORS`, `STAIRS` or `PREFABS` tables, then run `lune run tests/map`. The Parts and the Seeker's outlines both come from that data.

## Ground

| Room | x | z | Connects to |
|---|---|---|---|
| Conservatory | -120 to -72 | -90 to -42 | West Hall, Parlor |
| Parlor | -120 to -72 | -42 to -6 | Conservatory, West Hall, Office |
| Office | -120 to -72 | -6 to 30 | Parlor, West Hall, Library |
| Library | -120 to -72 | 30 to 90 | Office, West Hall |
| Sunroom | 72 to 120 | -90 to -42 | East Hall, Kitchen |
| Kitchen | 72 to 120 | -42 to 6 | Sunroom, East Hall, Pantry |
| Pantry | 72 to 120 | 6 to 30 | Kitchen, East Hall, Dining Hall |
| Dining Hall | 72 to 120 | 30 to 90 | Pantry, East Hall |
| Grand Entrance | -24 to 24 | 54 to 90 | Foyer, Cloakroom, Trophy Room |
| Cloakroom | -60 to -24 | 54 to 90 | Grand Entrance, West Hall, Foyer |
| Trophy Room | 24 to 60 | 54 to 90 | Grand Entrance, East Hall, Foyer |
| Foyer | -60 to 60 | 18 to 54 | Grand Entrance, Cloakroom, Trophy Room, West Hall, East Hall, Cross Hall, Balcony Hall (stairs up), Cellar Landing (stairs down) |
| Cross Hall | -60 to 60 | 6 to 18 | Foyer, West Hall, East Hall, Ballroom, Stair Hall |
| Ballroom | -60 to 36 | -54 to 6 | Cross Hall, West Hall, Service Hall, Stair Hall |
| Stair Hall | 36 to 60 | -54 to 6 | Ballroom, Cross Hall, Service Hall, East Hall, Upper Stair Hall (stairs up), Lower Stair Hall (stairs down) |
| Service Hall | -60 to 60 | -66 to -54 | Ballroom, Stair Hall, West Hall, East Hall, Smoking Room, Chapel, Scullery |
| Smoking Room | -60 to -20 | -90 to -66 | Service Hall, West Hall, Chapel |
| Chapel | -20 to 20 | -90 to -66 | Smoking Room, Service Hall, Scullery |
| Scullery | 20 to 60 | -90 to -66 | Service Hall, East Hall, Chapel |
| West Hall | -72 to -60 | -90 to 90 | Conservatory, Parlor, Office, Library, Cloakroom, Foyer, Cross Hall, Ballroom, Service Hall, Smoking Room |
| East Hall | 60 to 72 | -90 to 90 | Sunroom, Kitchen, Pantry, Dining Hall, Trophy Room, Foyer, Cross Hall, Stair Hall, Service Hall, Scullery |
| Sealed Vestibule | -14 to 14 | 130 to 158 | nothing: the Seeker waits here |

## Upper

| Room | x | z | Connects to |
|---|---|---|---|
| Linen Closet | -120 to -72 | -90 to -66 | Upper West Hall, Guest Room A |
| Guest Room A | -120 to -72 | -66 to -30 | Linen Closet, Upper West Hall, Study |
| Study | -120 to -72 | -30 to 12 | Guest Room A, Upper West Hall, Dressing Room |
| Dressing Room | -120 to -72 | 12 to 36 | Study, Upper West Hall, Master Bedroom |
| Master Bedroom | -120 to -72 | 36 to 90 | Dressing Room, Upper West Hall |
| Guest Room B | 72 to 120 | -90 to -48 | Upper East Hall, Game Room |
| Game Room | 72 to 120 | -48 to 0 | Guest Room B, Upper East Hall, Sewing Room |
| Sewing Room | 72 to 120 | 0 to 36 | Game Room, Upper East Hall, Music Room |
| Music Room | 72 to 120 | 36 to 90 | Sewing Room, Upper East Hall |
| Long Gallery | -60 to 60 | 54 to 90 | Balcony Hall, Upper West Hall, Upper East Hall |
| Balcony Hall | -60 to 60 | 18 to 54 | Long Gallery, Upper West Hall, Upper East Hall, Upper Cross Hall, Foyer (stairs down) |
| Upper Cross Hall | -60 to 60 | 6 to 18 | Balcony Hall, Upper West Hall, Upper East Hall, Private Theatre, Map Room, Upper Stair Hall |
| Private Theatre | -60 to -12 | -54 to 6 | Upper Cross Hall, Upper West Hall, Map Room, Upper Back Hall |
| Map Room | -12 to 36 | -54 to 6 | Private Theatre, Upper Cross Hall, Upper Back Hall, Upper Stair Hall |
| Upper Stair Hall | 36 to 60 | -54 to 6 | Map Room, Upper Cross Hall, Upper Back Hall, Upper East Hall, Stair Hall (stairs down) |
| Upper Back Hall | -60 to 60 | -66 to -54 | Map Room, Upper Stair Hall, Private Theatre, Upper West Hall, Upper East Hall, Bathroom, Nursery, Trunk Room |
| Bathroom | -60 to -20 | -90 to -66 | Upper Back Hall, Upper West Hall, Nursery |
| Nursery | -20 to 20 | -90 to -66 | Upper Back Hall, Bathroom, Trunk Room |
| Trunk Room | 20 to 60 | -90 to -66 | Upper Back Hall, Upper East Hall, Nursery |
| Upper West Hall | -72 to -60 | -90 to 90 | Linen Closet, Guest Room A, Study, Dressing Room, Master Bedroom, Long Gallery, Balcony Hall, Upper Cross Hall, Private Theatre, Upper Back Hall, Bathroom |
| Upper East Hall | 60 to 72 | -90 to 90 | Guest Room B, Game Room, Sewing Room, Music Room, Long Gallery, Balcony Hall, Upper Cross Hall, Upper Stair Hall, Upper Back Hall, Trunk Room |

## Basement

| Room | x | z | Connects to |
|---|---|---|---|
| Cellar Landing | -60 to -24 | 18 to 54 | Servants' Corridor, Wine Cellar, Foyer (stairs up) |
| Wine Cellar | -24 to 24 | 18 to 54 | Cellar Landing, Servants' Corridor, Storage Vault |
| Storage Vault | 24 to 60 | 18 to 54 | Wine Cellar, Servants' Corridor |
| Servants' Corridor | -60 to 60 | 6 to 18 | Cellar Landing, Wine Cellar, Storage Vault, Boiler Room, Laundry, Lower Stair Hall |
| Boiler Room | -60 to -12 | -30 to 6 | Servants' Corridor, Laundry, Workshop |
| Laundry | -12 to 36 | -30 to 6 | Servants' Corridor, Boiler Room, Utility Room, Lower Stair Hall |
| Lower Stair Hall | 36 to 60 | -66 to 6 | Servants' Corridor, Laundry, Utility Room, Stair Hall (stairs up) |
| Workshop | -60 to -12 | -66 to -30 | Boiler Room, Utility Room |
| Utility Room | -12 to 36 | -66 to -30 | Laundry, Workshop, Lower Stair Hall |
