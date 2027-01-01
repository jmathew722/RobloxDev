# V13 status

**Live: version 22, 1 January 2027 07:07 UTC**, place 99136580835216, from commit `049ab2f`. It contains V10, V11 and V12.

Branch `V13`, on top of V12. Specification: `docs/v13/`. Numbers are in `src/shared/Config.luau`.

## Where things are

| Part | Files |
|---|---|
| Rules, all offline | `SamuraiRules`, `ProfileRules` (buying, receipts, quest), `Collection` (copies of a role), `RoundMachine.wound` |
| Downward Smash | `AbilityService` |
| Armour, Charging Slash, caltrops, Black Slash | `SamuraiService`; `TauntService` lets requests in and asks the armour last, after every shield |
| Robux receipts | `ProductService` |
| Drawing | `SamuraiArmor`, `SamuraiController` (normal world only), `HazardController` (caltrops and the stomp, in both worlds) |
| Buttons, shop, quest card | `RoleController`, `ActionsController`, `UI/Store`, `UI/Challenges` |

## Decisions the specification left open

- The Samurai costs 150 trophies or 1000 Robux. For Robux it is a developer product, because a game pass cannot be traded away or bought again.
- **The product is not created.** `Config.SamuraiProductId` is 0, the card says "not set up yet", and nothing can be charged.
- A receipt for somebody who already has a Samurai gives a second one, to keep or trade. Money never buys nothing.
- A Samurai may only be traded when Roblox says both people may trade paid items, however it was bought.
- Quest progress and the black sword stay with the account. They work only while it has a Samurai.
- Quest hits need another living person in the Beast's circle. Bots never count, and practice rounds never count.
- The Fist touches without end: armour stops one second of it as one hit. Any other attack is one swing, shot or flame.
- A caltrop goes on working after its owner is caught, not after they leave. The Beast sees it, but never whose it is.
- A slash cut short by a wall stops there. No room for three caltrops costs nothing.
- A planter's own blast is not stopped by armour.
- The strongest slow counts alone: a caltrop under a Black Slash adds nothing.
- Bots never get the Samurai, the quest or a trade.
