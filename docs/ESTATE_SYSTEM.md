# How Mossbeck’s new rooms and fields fit together

## Ownership

The Walk instance owns the current Beck. Every restore replaces the Beck object. Look it up on state at the point of use. Caching it in a panel would let the user see or spend money from an abandoned future. The original trade purse is the single cash balance. Farmhands, solar purchases, the market, the range, bills and field jobs all use it.

A story snapshot has one 31-element PackedInt64Array called beck. The version is at slot 0. Slots 1–3 hold the scan, planting and room flags. Slots 4–13 hold bills and stores. Slots 14–16 hold the stream, nitrogen and residue indices. Slots 17–19 are the earliest repeat days for the three mill contracts. Slots 20–23 store parcel start days, with −1 for untouched land. Slots 24–30 store completed passes, from zero to five. The sixth pass settles the transaction and resets the count. The bank validator checks the optional payload before restore.

A non-story farm has no campaign clock. If the workshop or kitchen changes stocks, a separate three-integer cottage record stores boards, crates and sales. Farms without either extension retain their previous shape. The older product directory and Mac bundle identifier are intentional. They preserve local profiles. On the external playtest drive, releases under either title keep the same bank directory. Use the newest app for story saves.

## Time and area

Each dawn crossed invokes one settlement from Walk.chores. Live ticks and accelerated forecasts share that boundary. Settlement requires constant space and four parcel checks per simulated day. Upkeep follows the co-op share. The debt cap prevents runaway arrears. Soil indices fall on separate three- and six-day cycles. The stream follows a target based on both soil indices and two margins, changing at most one point per day. These rates are fictional balancing values. There is no transport model or food safety prediction.

The home grid stays 81 by 81 metres. The lower valley contains four 72 by 80 metre parcels. Storing one starting day per parcel avoids expanding the water solver or recording stalks in snapshots. The lower valley regenerates on entry from the selected present. Seasonal trees use local seeded variation. Ground cover uses one MultiMesh per planted parcel, with fewer instances on light graphics. The separate tractor models share axles and steering. Automatic and manual passes cross the same distance checks. Clock time is held on visits.

## Interaction

The passage and six room modules use metre coordinates. Longhouse maps props to station IDs. The order is part of the save format because each ID owns a bit in the read mask. To add a station, check the validation bound, both input paths and the editor bake. The swept camera uses the same floor rectangles as walking, retracting before door frames. It eases out as the player clears them. Room visits and the map book route through the same station actions in controls.gd. Cursor Grok supplied the joinery and still-life geometry. Gemini via Antigravity supplied tractor, farm structure and riverbank geometry.

Run tests/inheritance.gd for the simulation, physical stations, map commands and bank round trip. Run tests/house_controls.gd for the real D-pad focus graph and a simulated Nintendo layout. Both create isolated folders. The independent Workshop includes Farmhouse.tscn for visual inspection. It is a bake. Change the runtime builders to change the live game.
