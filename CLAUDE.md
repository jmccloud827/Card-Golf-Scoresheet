# Card Golf Scoresheet

Standards: v2.0 (existing)

An iPhone and iPad scoresheet for the card game Golf: 18 hands per card, lowest total wins. The rules are in `../../SwiftUI-Standards/standards/` and the reasons for them in `../../SwiftUI-Standards/decisions/`. Run `../../SwiftUI-Standards/bin/check-all .` before every upload (REL-009). The last audit is `../../SwiftUI-Standards/audits/2026-12-30-Card-Golf-Scoresheet.md`.

## Layout

- `App/App.swift`: entry point. Opens the store with `Store` and shows `StoreError` if it can't.
- `App/Models/SchemaV1.swift`: the SwiftData models (`Card`, `Card.Hand`, `Card.Hand.Score`, `Card.PlayerOrder`, `Player`), stored properties only. Their logic is in `Card.swift` and `Player.swift`.
- `App/Models/Route.swift`: what the card list pushes. `CardsList` turns each route into a view in one place.
- `App/Pages/<Page>/<Page>.swift`: one folder per page, each with a `#Preview`. Views used only by that page sit in its folder (the Scoresheet's rows, stepper and round-by-round view).
- `App/Components/`: views shared by several pages. Extensions go in `Components/Extensions/<Type>+<Purpose>.swift`.
- `Tests/UnitTests/`: Swift Testing. `TestGame` builds a card in an in-memory store.
- `Tests/UITests/`: UI smoke tests. They launch with `-UITesting`, which starts with an empty store in memory. Deleting the open card is only tested on an iPad simulator, so run them on one too.

## Rules of the game, as the code has them

- **Totals:** a hole without a score counts as 0. The front nine is hands 1–9 and the back nine hands 10–18.
- **Winners:** every player tied for the lowest total wins, and each of them gets the win in their stats (`Card.winners`).
- **Stats:** they only count finished cards. Average, best and worst are `nil` until the player has finished one.

## Data

- **Never edit `SchemaV1`** now that it has shipped. Add `SchemaV2`, a migration stage in `AppMigrationPlan`, and a migration test (DATA-003, TEST-005).
- **Old-data test:** `Tests/UnitTests/Fixtures/PreVersioning.store` was saved by the app before it had a versioned schema, including a photo stored inside the database. Every schema version must still open it (`StoreTests`).
- **Deleting a card** deletes its hands, scores and player order. Players are never deleted with a card.
- **Photos:** they're saved as a JPEG of at most 512 pixels (`UIImage.avatarData()`), outside the database file. Photos saved before that change are still full size until the player picks a new one.

- Players made with "Add New Player" in the new-card editor aren't saved until the card is created with them; cancelling drops them.
- **New cards and players** are saved as soon as they're made (`ModelContext.saveNewModels()`). Until a model is saved its ID is temporary, and a page opened with that ID breaks at the next autosave.
- **The open card** comes from a query by ID (`OpenCard` in `CardsList.swift`), so its scoresheet closes if the card is deleted beside it on iPad.
- The focused score field is a `ScorePosition` (hole index, player index) in both views. In the grid, Previous and Next stop at the ends of the card; in the by-hole view, at the first and last player of the hole.

## Standards exceptions

None.
