# Return to the Big Field
## Permaculture Time 0.2.52

### One experiment, two futures

Press **T** on your land. Choose **Big Field** at the top left. The camera moves to a tired patch in the valley. Your farmer stays where you left them. If you were using survey layers, press **B** for the plain overhead view.

1. Look at **Worm life**. The gold tick is the starting value on this particular patch. The green bar and the cutaway follow the date you choose. The picture represents the population underground. Each drawing stands for a range of the index.
2. Click **Sow clover** and **Compost**. In Farm mode that spends one penny and one available dose. The treatment covers the patch in the gold frame. It leaves neighbouring patches for comparison.
3. Try **+30 days** twice, or drag the year strip slowly. Look for green leaves, deeper roots and the first pink wrigglers. Established burrows take longer. Larger green dots point to better populated soil. Smaller amber dots show quieter ground.
4. Pan a few metres. Compare untreated land at the same date. The pin marker always refers to the spot under the frame. The Big Field button brings you back to the starting spot.
5. **To pin** restores the untreated ground, compost and money. Advancing again replays the old trial. To try a different future, make a different edit at the pin. To finish without the trial, press **T** and confirm at the pin. To keep the result, press **T** and confirm at the chosen date.

A patch trial treats up to 16 m². A trial does not complete an Inheritance contract, charge for a field kit, cut wheat or award harvest money. Trial clover is undersown in standing grain. The co-op still expects you to do the larger jobs.

### Get your boots dirty

Collect the **spade** in the shed. Choose **F10 → Rides & dogs → Walk to Big Field** or **Walk to wheat**. Choose **1** to equip your spade, use **E** or click to dig, then **9** for Close. Hold **E** to file the reading. On the pad, use the right trigger with your spade and choose **Close** from the D-pad Up wheel. Hold the right stick button to record your find.

Press **T** while looking at the cut to centre the soil window on it. After a hop, use **Q** to lift the goggles and dig again. The old observation stays in the comparison history while the exposed cut closes after 90 farm minutes. The Root zone lens (**G → 5**) also reads undisturbed ground.

One playtest on 30 September started with no worms showing in damp soil. After clover and compost, the same spot on 29 November had five visible worms. In the cutaway, worm life went from 8 to 77 out of 100. Weather, earlier work and time of day affect your result. A cold, hot, dry or sodden sample can hide an established population. Try several spadefuls before drawing a conclusion. A high score cannot tell you whether old chemicals are gone.

### Restore a whole field

- In **Stories → Inheritance**, progress through the orchard introduction, earn the fee and take a kit to **Farm book → Land & water → The Big Field**. Drill the cover crop. Each of the four restoration jobs improves the soil in its own parcel.
- Choose **Wheat** in T to inspect the other large valley field. In the present, cut a run with the combine. Follow just half of it with the tractor and seed drill. Compare the bare stubble with the covered section over several weeks. The next wheat year carries the living soil forward.
- Walk around the pasture, older wheelings and field margins. Nearby patches exchange moisture and residents. Heavy wheels pack the soil. Burrows, roots and decomposing organic matter help it take in rain. The moisture and worm readings are game indices. Actual field measurements have different units.

### For the next developer

The kitchen garden still uses one-metre cells and its existing millilitre ledger. The rest of the holding has a four-metre grid aligned with all 720 wheat swaths. A precise spade tip retains its world position in both. Outfield addresses are tested against the deed and surface before lookup. Avoid passing those points to the garden's clamping lookup. The two resolutions have separate lateral exchange graphs. There is no implicit water transfer, resource credit or migration across the resolution boundary.

The outer layer in `sim/field_soil.gd` has 5,900 active patches in a 67 × 143 address space. Ten packed byte maps and the rainfall cursor cost about 96 KB per world snapshot before compression. The graph, scratch buffers, soil texture and clover meshes stay out of saves. Moisture is a rainfall and retention proxy in this layer. It cannot supply the garden, hose or well. Each dawn, accumulate pairwise changes on east and south links before applying any of them. Apply habitat-driven population change separately from migration. Cold slows biological change. Trial clover lasts 90 calendar days. A dressing contributes food over 35 suitable mornings, and a slower organic reserve outlasts both. These are adjustable game rules.

`sim/walk.gd` connects the two layers to the same dawn routine in real-time play and forecasts. `sim/events.gd` replays trial inputs and resource costs. `sim/timeline.gd` keeps a copy of both resident maps for comparisons. The standard save stores the fields, trials and cuts. Older farms initialise from the terrain, contract progress and cover history. `ui/soil_window.gd` draws only the visible neighbourhood and animates the cutaway independently of farm time. `render_3d/field_cover.gd` uploads a two-channel tint mask and batches up to 4,096 clover plants nearby. A close observation still uses the same animated 3D spadeful as the garden.

From the project folder, run `godot --headless --path . --script res://tests/soil_recovery.gd -- --capture`. The suite covers swath alignment, track pressure, cover jobs, budgets, rewind, branched replay, migration, sample focus and journal addresses. Also run the spadeful, bottoms, forecast and saving suites. The game coefficients are illustrative. The source project includes the original methods and field research in `docs/SOIL_LIFE.md`.
