# How Mossbeck’s new rooms and fields fit together

## Ownership

The Walk instance owns the current Beck. Every restore replaces the Beck object. Look it up on state at the point of use. Caching it in a panel would let the user see or spend money from an abandoned future. The original trade purse is the single cash balance. Farmhands, solar purchases, the market, the range, bills and field jobs all use it.

The original story snapshot holds a 31-element PackedInt64Array called beck. Recording a Beck walk note upgrades this to version 2 and appends a four-bit mask at slot 31. An old farm starts with no notes. The last distinct stop grants one seed kit. The same snapshot contains progress and the reward. The version is at slot 0. Slots 1–3 hold the scan, planting and room flags. Slots 4–13 hold bills and stores. Slots 14–16 hold the stream, nitrogen and residue indices. Slots 17–19 are the earliest repeat days for the three mill contracts. Slots 20–23 store parcel start days, with −1 for untouched land. Slots 24–30 store completed passes, from zero to five. The sixth pass settles the transaction and resets the count. The bank validator checks the optional payload before restore.

A non-story farm has no campaign clock. If the workshop or kitchen changes stocks, a separate three-integer cottage record stores boards, crates and sales. Farms without either extension retain their previous shape. The older product directory and Mac bundle identifier are intentional. They preserve local profiles. On the external playtest drive, releases under either title keep the same bank directory. Use the newest app for story saves.

## Time and area

Each dawn crossed invokes one settlement from Walk.chores. Live ticks and accelerated forecasts share that boundary. Settlement requires constant space and four parcel checks per simulated day. Upkeep follows the co-op share. The debt cap prevents runaway arrears. Soil indices fall on separate three- and six-day cycles. The stream follows a target based on both soil indices and two margins, changing at most one point per day. These rates are fictional balancing values. There is no transport model or food safety prediction.

The home grid stays 81 by 81 metres. The lower valley contains four 72 by 80 metre parcels. Storing one starting day per parcel avoids expanding the water solver or recording stalks in snapshots. The field mesh stays in the scene. A change of quarter or one of eight coverage steps per field invalidates it. Refreshes are spaced by at least 0.6 seconds during a fast seek. Seasonal trees use local seeded variation. Ground cover uses one MultiMesh per planted parcel, with fewer instances on light graphics. The separate tractor models share axles and steering. Automatic and manual passes cross the same distance checks. Regular walking keeps the clock running across the whole parish. Dedicated driving and field-glass controls pause it.

## Interaction

The passage and six room modules use metre coordinates. Longhouse maps props to station IDs. The order is part of the save format because each ID owns a bit in the read mask. To add a station, check the validation bound, both input paths and the editor bake. The swept camera uses the same floor rectangles as walking, retracting before door frames. It eases out as the player clears them. Room visits and the map book route through the same station actions in controls.gd. Cursor Grok supplied the joinery and still-life geometry. Gemini via Antigravity supplied tractor, farm structure and riverbank geometry.

Run tests/inheritance.gd for the simulation, physical stations, map commands and bank round trip. Run tests/house_controls.gd for the real D-pad focus graph and a simulated Nintendo layout. Both create isolated folders. The independent Workshop includes Farmhouse.tscn for visual inspection. It is a bake. Change the runtime builders to change the live game.

## Continuous walking and scenery

World X points west and Z north. Reach.ORIGIN translates the older walking atlas to the yard axes, preserving its stamp order. sim/reach.gd supplies the physical addresses, terrain and floor heights. sim/valley.gd keeps orchard samples intact and dispatches outside its square. Changing open_air to enlarge the farm would also affect job routing and saved garden layouts. Use can_walk for feet and keep soil actions and garden survey indices bounded.

The surrounding reserve uses a window of 48 m tiles. The 7 by 8 tile opening contains the authored estate. Each 2 m edge meets the reserve at the same height. Along the home garden, each 2 m edge fans out to four half-metre segments. Follow changes to lane curves into both terrain shaders and the diagram in ui/estate.gd. The diagram is schematic. Goal pins use real coordinates.

render_3d/estate_walk.gd owns the longhouse, parked tractor, field view and reserve. The course borrows the field origin. It adds a machine, markers and a camera without duplicating the land. The central passage and the camera arm share the furniture rectangles. Exterior planting uses local seed values and instanced batches. The Beck colour reflects the story pressure index. Ripple motion, birds and the mill wheel are visual effects and never enter snapshots.

Run tests/one_walk.gd for a continuous route, boundary comparisons, save and reload, the town, the survey and reward deduplication. Run tests/country.gd for all 30 stamps, trading and the light tile budget. In a separate Workshop copy, use tools/parish_workshop.gd to bake the script-free study scene. It includes a representative window of reserve tiles at the market. The full reserve streams during play.
