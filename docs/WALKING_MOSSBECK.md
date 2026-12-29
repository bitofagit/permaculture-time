# A walk through Mossbeck
## Permaculture Time 0.2.52

**Pick Walking map** on the HUD, or open the Farm book with F10 and use Walking map beside the title. On a pad, use Select → Journal → Farm book. Pick a place to see the direction and distance from your boots. Pick it again to put the compass away. The arrow points straight at the destination, so use the paths and bridges to get there.

### A first outing

1. Walk out of the courtyard along the cart lane towards the longhouse. Follow the bend around the old tree. The courtyard house still has the familiar wardrobe, laptop and a shortcut to the longhouse.
2. At the milk stand, carry on through the open passage. Look for the room names. Walk up to the range in the kitchen and press **E** or the pad’s confirm button. Close the recipe with **Q** or Back. Turn around and walk out again. **V** or a right-stick click changes perspective.
3. Take the downhill fork past the hives. On a story farm, select **Beck walk** on the map. Follow the four bearings and interact at the soil window, willow hurdle, sampling bench and plug nursery. Nell will leave one seed kit. You can collect the notes in any order. Open **Land & water** to spend the kit after doing the orchard introduction and earning the cash.
4. Turn towards the mill bridge. Watch for the kingfisher, the heron and the little family of ducks. Follow the track uphill on the far side for Clough ruin.
5. At the parked tractor, open Contracts with **E**. A job adds its markers on the same fields. Drive or have the farmer follow the route. **Q** exits to the Farm book. Close it to walk on. If you ordered the job from above, the camera returns to the map over the field.
6. To reach town, follow the centre track south between the four fields. Turn east at the silos and cross the second bridge. Use **E** in the square. Wander beyond town to the reserve and the hilltop circle. In survey controls, **Q** backs out a level. **F4** still offers the quick excursion from home. **Home** on the keyboard returns you to the courtyard when walking in the present.

### The long way round

Follow the cart track all the way through the longhouse. Beyond the second door, turn downhill at the bend and look for a slate roof among the little hay meadows. The marker by the cowhouse explains why there’s a barn so far from the yard. The cowhouse is an exterior landmark.

From the market square follow the path past the stalls and through two open gates to the reserve bridge. The same beck winds past the willows downstream of the mill. The standing stones are higher up the opposite bank.

The farm is fictional. The arrangement of the hay meadows, outlying barn and walls around water draws on the [Yorkshire Dales National Park’s account of the dales](https://www.yorkshiredales.org.uk/about-the-dales/landscapes/dales/) and [its guide to field barns](https://www.yorkshiredales.org.uk/about-the-dales/special-qualities/special-quality/drystone-walls-and-barns). The broad moors and gritstone enclosures draw on [Natural England’s Southern Pennines profile](https://publications.naturalengland.org.uk/publication/511867).

### Things to try

- Stand inside the kitchen and save manually. Walk to the market and reload. You should be back by the range.
- Pan across the house in bird’s-eye view. Bring the focus inside to lift the roof, then pan downhill.
- Start a restoration in the lower fields. Use **T** and compare the view at the pin and four weeks on. Return to the pin before hopping off if you want to keep the original present.
- Try the full route on Light graphics. Check the joins on foot, especially the second bridge at the edge of town.

### Scope

The walking area measures 1,440 by 1,440 metres. Detailed planting, tools and the water ledger still belong to the original garden. The four lower parcels respond to restoration and time at field scale. The wider landscape supports exploration and existing reserve activities. The mill wheel is scenery. Menus, tractor work and the special reserve controls hold the clock. Regular walking uses the normal farm clock.

The map is a route diagram. It marks the main destinations and omits much of the outer moor. Sparse objects such as plants and small decorations can be walked through. The bridges and longhouse have defined walking surfaces. Special activities and other scenarios retain their own rules.

Use the latest app to open a farm saved outside the old boundary or with Beck walk notes. Keep a manual slot from the previous build if you want to switch back.

### Godot Workshop

Open **Parish.scn** to inspect the landscape, fields, buildings and market together. **Farmhouse.tscn** contains the detailed house. Hide **Slate roof** to see the rooms from above. **Farm.tscn** remains the earlier yard model. These are editable study scenes. The live game builds its scenery from scripts when you press Play Project.

### Terrain and save notes for developers

- The orchard keeps the original half-metre terrain, sampling grid and navigation mask. The two-metre mesh shares its perimeter samples. The reserve continues that spacing to the watershed and uses twelve-metre spacing in the distance. Its permanent ground and water let the 48 m streaming tiles carry small props and foliage without exposing their borders.
- `sim/reach.gd` owns the field grades and beck. `sim/trails.gd` owns the lower arm and market path. Match shader tracks to those functions when changing the routes. Four progress values recolour the furrows in `fells.gdshader`. The tractor, its targets, crop instances and walking surface use the same folds in the land.
- In `render_3d/intakes.gd`, a polyline defines the wall, its detailed facing and the collision segments. Facing blocks are instanced in 48 m groups and retire at distance. Each line is indexed into padded eight-metre bins. Walking queries inspect the current bin only. Run `tests/intakes.gd` after changing a wall. It checks gate widths and floods the map to find sealed ground. `tests/one_walk.gd` drives the actual walking controls between destinations.
- Existing saves keep their format. A location inside new masonry is moved to nearby clear ground on load. The rolling Before story slot is written through the same paired banks as autosaves and excluded from Continue. Run `tests/stories.gd` to check story routing and recovery.
