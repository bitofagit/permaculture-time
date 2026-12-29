# A spadeful of life
## Permaculture Time 0.2.52

### Try it in the garden

Pick up the **spade** in the shed. Stand on open garden ground, dig with **E** or a click, then press **9** while facing the cut. This puts on the goggles and frames the fresh soil. You can also use **G → 9** or hold **D-pad Up**, select **Close** with the right stick and release. Move your head freely. Use the scroll gesture to magnify and **Q** or Back to leave the lens.

Look for a thickened band near the head, a contracting body and the ends probing the crumbs. The lens counts exposed worms. Hold **E** or the right stick button to keep a dated reading in **Journal → Scans**. A fresh reading can replace the old Close note at that site. Look under **Journal → Almanac → Soil life** for the field lesson.

The spade records conditions just before it breaks the ground. The reading includes food from organic matter and how packed the ground was. These are game indices from 0 to 100. **G → 5** lets you check food, burrows and rain intake without digging again. Compare the same bed before and after using the spade. A tool can loosen the ground immediately while damaging old channels. The next season may tell a different story.

### Two experiments

1. Walk repeatedly along one damp strip of grass. Compare its intake limit with untouched ground beside it. Dig a sample in each strip. Look at the packing reading before interpreting the counts.
2. Spread finished compost on one bed and leave another untreated. Press **T**. Run through a few mild, damp weeks. Inspect the beds with Root zone in the chosen present, then compare spadefuls. Try several locations. A single dry cut can be misleading.

The spade can show zero to six worms. The game keeps up to twelve recent cuts. They stay visible for 90 farm minutes unless you rework or cover that spot. The soil continues to change afterwards. The journal survives the disappearance of the visible animals. The detailed model covers the central garden. [Return to the Big Field](RETURN_TO_THE_BIG_FIELD.md) explains the new four-metre soil layer across the rest of the holding.

## Why this design

The existing garden already measures water in millilitres per one-square-metre cell. The new layer uses those same physical addresses. An asymmetric shovel mark and the position of an individual body can remain precise without turning every centimetre of country into simulated terrain.

| Approach | Benefit | Decision for this farm |
| --- | --- | --- |
| Three-dimensional voxels | Caverns, arbitrary excavation, tunnels with geometry | Defer until gameplay needs that geometry. A dense 81 × 81 × 1 m volume at 5 cm resolution needs about 200 MiB for four single-byte fields alone. |
| Irregular polygons or hexagons | Flexible resolution or a more isotropic neighbour pattern | A second grid would need interpolation between root, nutrient, navigation and runoff addresses. Keep one set of addresses. |
| Individual worm agents | Track foraging, age and burrowing choices per animal | Useful for a small research scene. A farm-wide population adds movement histories to every timeline checkpoint. |
| Shared soil columns with local exchange | Conserved transfers and direct interaction with existing cells | Implemented. Four new byte arrays use 26,244 bytes for 6,561 cells before metadata, samples and temporary buffers. The GPU handles wriggling near the player. |

### What is modelled

- **Location.** The four saved channels describe organic food, resident stock, established burrows and a short history of suitable moisture. Terrain seeds the baseline deterministically. The existing field supplies root-zone moisture, surface water, temperature, crop cover and traffic pressure. The code stores no second copy of the water supply.
- **Neighbours.** At 07:00 each farm day, build the habitat estimate and read each shared edge once. East and south edges suffice because the exchange modifies both sides. Stone and building footprints break links. The same dawn routine runs in detailed play and long forecasts.
- **Water.** One edge moves at most 420 mL and at most one sixteenth of the absolute difference in root-zone water. Equal and opposite integer deltas are applied after all edges have been read. Even four dry neighbours together cannot drain more than a quarter of a donor in one pass. The transfer leaves total stored water alone. Rainfall, evaporation, root draw and discharge retain their existing accounting.
- **Residents.** Movement responds to crowding and relative habitat. Each edge can move at most four stock points, one quarter of the donor and one quarter of the destination's free capacity. Only after those transfers can the daily resident index move one point towards local conditions. Burrows respond gradually and change the intake limit relative to the original terrain. Compost supplies food. Nitrogen release remains with the existing nutrient model.
- **Disturbance and time.** The sample records the exact shovel tip, minute and pre-dig conditions. The visible count is deterministic. Repeated cultivation reduces the resident and burrow indices. Weather can change the count without destroying a population. Save files and reversible snapshots include all four fields and recent cuts. Old saves initialise the new fields from their terrain. Rerunning a visit never creates residents or spends another dose of compost.
- **Rendering.** The cut follows the same triangles and interpolated grade as the ground. A small procedural clod, one batch of crumbs and one batch of segmented bodies are visible only near exposed samples. A vertex shader moves the body with a travelling contraction, a slower bend and an individual phase. No per-segment physics nodes. The camera frames the patch once and releases control.

### Research and limits

The shared-face bookkeeping follows the cell-centred finite-volume approach described in [NIST's numerical notes](https://pages.nist.gov/fipy/en/stable/numerical/discret.html). The choice of one daily step and a bounded gradient is specific to the game. This is a simple lateral mixing model. It does not solve unsaturated flow through a measured soil profile.

The distinction between local resources, weather and movement draws on [Johnston and colleagues' earthworm modelling work](https://www.sciencedirect.com/science/article/pii/S0929139314001735). The direction of the cultivation penalty follows [Briones and Schmidt's tillage meta-analysis](https://pubmed.ncbi.nlm.nih.gov/28464547/). The magnitudes are gameplay tuning.

The field lesson uses [AHDB guidance on sampling](https://ahdb.org.uk/knowledge-library/how-to-count-earthworms) and [assessing infiltration](https://ahdb.org.uk/knowledge-library/how-to-measure-water-infiltration-and-interpret-results). Real estimates need several samples in comparable conditions. Interpret worm activity together with structure, moisture, organic matter and other measurements. The game does not estimate actual worms per square metre, distinguish species or diagnose pollution. See [AHDB's soil health indicators](https://ahdb.org.uk/knowledge-library/tests-and-indicators-of-soil-health).

[Godot's MultiMesh documentation](https://docs.godotengine.org/en/stable/classes/class_multimesh.html) explains shared rendering and visibility bounds. Here the bounds are refreshed when the visible cluster changes, so a move between beds cannot leave the next group outside the old bounds.

### For the next developer

Start with `sim/soil_life.gd`, `sim/walk.gd`, `sim/rain_field.gd` and `sim/outlook.gd`. Keep exchanges synchronous. Determine migration from the old state. Make all corrections to stored water in integer mL. Keep the graphics clock and random stream out of the saved model. See `render_3d/spadeful.gd`, `render_3d/lumbricid.gdshader`, `render_3d/turned.gdshader` and the Close and Root zone readings in `ui/panels.gd`.

Run `godot --headless --path . --script res://tests/spadeful.gd -- --capture` from the project directory. The suite uses isolated saves. Also run `tests/forecast.gd`, `tests/balance.gd`, `tests/root_zone.gd` and `tests/footfall.gd` after changing transfer rates or data layout.

In the 0.2.51 garden-only checks the original suite passed 30 assertions, including conservation, plotting boundaries, cover, time travel, camera focus, controller selection, old farms and reload. Two year-long forecasts on the M4 Pro took 3.39 and 3.68 seconds with zero residual. The previous release's recorded test took 2.36 seconds. These are separate runs, with different background workloads. A 1440 × 900 Close view reached the 60 fps cap. Native controller feel and older laptops still need playtesting.
