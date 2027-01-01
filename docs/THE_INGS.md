# The pan lid swap and the lower valley

**Permaculture Time 0.2.70** · Windows and Mac playtest

## In the field

**Lower Ings wheat.** Get the rotavator at the shed. On foot, press **4**, face the wheat and hold the left mouse button while walking. **E** works one patch. Each new four-metre square uses 3 Wh in Farm mode. Rotavating buries the crop, so use the combine first if you want the grain payment. You can drill cover afterwards.

**Plan a pass.** In Farm mode, make three passes by hand to unlock the brush. Press **P**, then **4**. Drag over the wheat to queue a strip. You can cross the same patch twice without adding a duplicate. **Z** undoes the last job. Press **Play** to watch the work happen. If you are elsewhere, Nell can take the job.

**Watch the crew.** Press **backslash** or click **Crew** on the left. On foot, hold **Control** for the pointer. The roster shows you, Nell, and the extra hand if you have recruited one. The WWOOFer is the volunteer from **People**. A paid farmhand uses the same place. Look under **Rota** for the morning chores. Hide the roster to see the plan layers again.

**A cabbage for Christmas.** Walk right up to a ripe winter cabbage with empty hands. Press **E** or click to pull it up. Face clear ground to put it down, or a loose head to gather it. **Q** puts the head in your basket. At the gate, face Mabel and press **E**. Accept her Christmas order and choose **Hand Mabel this cabbage**. She keeps each head and pays 60p for three by the end of Christmas Day. You can bring the rest from your basket and barn.

**Through the goggles.** When a scan finishes, look for the small book and the name of the subject. Press **J** while the card is visible to read that entry. After six seconds **J** opens the journal as usual.

**Watch spring arrive.** Press **T** and drag the time pin both ways. Existing plants change as you move. The preview estimates growth until you let go and the detailed forecast catches up with weather, soil and queued jobs. **Backspace** returns to the pin.

**Keep the birdsong.** Choose **Settings → Sound mix** on the title or pause screen. Click the speaker beside **Music** to mute it. Drag the other five sliders to balance birdsong, running water, rain, sound effects and footsteps. Your mix is saved on this computer.

**Mac shortcuts.** Press **/** for Farm & crew and **'** for the Farm book. **F9** and **F10** still work. Both books are also available from the pause menu. **Tab** frees the mouse on foot and **Esc** opens the menu.

Use **F10 → Rides & dogs** during play. On a controller, open the journal and choose **Farm book**. The buttons take you to the rides where you last parked them. The rest of the valley stays connected, so you can walk or ride between places too.

## In the parlour

Try **Next** on the title screen or pause menu. The new six-part mix plays each of 157 scores before repeating. [Adjust individual instruments](SOUND.md#personal-mix) or [browse the programme](PARLOUR.md).

## The wider parish

Open **F10 → Walking map → Wider parish** to visit any of eight marked places. **M → Fit all** shows the whole valley. Each side is now 2,016 metres.

* **Curlew Moss**. Look up from the boardwalk. Small flocks pass over the beck and the reedbed by day. For the biggest murmuration, come back in the last twenty minutes before sunset. Watch one end change direction and follow the wave to the other end. The flocks quieten after sundown. Follow the path to the hide for the wetland birds.
* **Wharf & boats**. Follow a narrowboat north on the towpath over Nine Arches. Visit **Nine Arches** separately to walk the valley road beneath it. South of the wharf, look for the raised lift bridge and the open stop gates. The canal stays at one level. You can walk the banks and watch the traffic. The boats, gates and bridge have no player controls.
* **Back fields**. Follow the farm entrances to the grazing stock, pig arks, fruit rows, crops and fallow land.
* **South plots**. From the old allotments, walk through the gate by the cistern. Twenty more plots lead to the fourteen cottage gardens of **Windfall Lane**. They are places to explore. The original allotment story still centres on its twelve plots.
* **Moor End ridge**. Try the three new holes at Brae, Ridgeline and Harebell. Stand at a tee and press **E** to play. The course now has nine holes.

## A quiet walk

In **Quick Start**, walk from the gate towards the old apple. Stop when a rabbit lifts its head. Give it a few metres and wait for it to feed again. Try the same approach at a run or on the quad, then follow the prints before they fade. Watch for a robin taking off when the tools come out.

Follow the beck past **Packhorse bridge** towards the **Watermill**. Look for the ducklings following the bends their mother took. Approach the heron and watch where it lands. Give it some space and it may come back. Visit **Birch Wood** to see the deer, or wait quietly by **Badger walk** just after 6 pm for the first nose to appear.

Press **F4** for a valley walk. Use **G** for binoculars, centre an animal and press **E** when the record prompt appears. Follow it across the landscape or come back after a detour. Distant animals keep their last position and resume when you return. Your save remembers encounters, including animals still in flight.

## Survey map

Press **M** in play, or choose **Map** on the pause menu. Time stops while the sheet is open, even in a vehicle, during a time experiment or on an Inspector Gardener visit.

* **Click the spot**, press **C** or **Copy coordinates**, then paste the report into chat with a sentence about what needs changing. For example, “This end of the wall is across the lane.” If you can stand right on the problem, choose **Copy my position**. This works even when a pin is somewhere else.
* Drag the paper to pan. Scroll, pinch or use **+** and **−** to zoom. **Fit all** shows the whole valley. **Find me** brings you back. **Find pin** returns to your last mark. Right click the map to clear it. Pins last until cleared, replaced or the game closes.
* The green arrow marks you. The tip of the red pin marks the spot. The pointer and your own position each have a separate readout. The grid uses the game’s X and Z in metres. North is up. X increases westwards, Z northwards. Reports include the version, a nearby landmark, whether it’s a pin or your position, how you’re travelling and the direction you’re facing. Inspector gardens have their own named local maps.
* The arrow keys nudge the paper under a crosshair. **Enter** places a pin. On a controller use the left stick and triggers, then follow the button prompts for pin and copy. The Nintendo layout uses **A** to pin and **Y** to copy.
* **M**, **Esc**, **Q** or the controller’s back button returns to play or the previous menu. **Mute** is still in the lower left on the title and pause screens.

### For contributors

Treat a copied pair as a horizontal position in metres. For example, the station report `X -230.32    Z -352.28` gives `Vector2(-230.32, -352.28)` in the walking simulation. In 3D, use those values as X and Z, and obtain the surface height separately. Landmarks and symbols help you find the area. Use the numbers for placement. Markers preserve the floating-point location through panning and zooming. Only the printed report rounds it to two decimal places.

`ui/controller.gd` selects the active character or vehicle, translating local positions where necessary. The sheet owns its temporary markers by world or case. No farm save or timeline change is involved. `ui/survey_land.gd` projects a copy of the world at opening time. It draws roads and water at illustrative widths, walls from the built spans and trees and crops from the running farm. To regenerate the metre-sampled relief after changing valley heights, run `godot --headless --path . --script res://tools/survey_relief.gd` and reimport the resulting PNG.

`tests/survey_map.gd` checks coordinate round trips, both copy paths against a private test clipboard, Magic Mouse events, controller input, pausing and separate case maps. For a manual check, drive towards a junction, open M, pin a wall, zoom on it, copy the pin and compare that value with Copy my position. Close with Escape and check you are still riding.

## The Thirteenth Plot

Open **F10 → Neighbours → Thimble End plots**. You can also follow the cart track between the terraces at the far end of the high street. Jo runs the **Unknowable Growable** market stall. Her friends share the allotments with **The Allotmenati**, whose Keepers have just padlocked a box marked FREE BEANS.

* Press **E** or use your controller’s interaction button by a grower. Hear at least one witness from each side. Sal and Mina mix crops in the green plots. Bert and Vera prefer tidy rows on the black and gold side.
* Follow the gold ring on the compass. Go close to a clue and inspect it on foot, or aim your goggles at the mark and use **left click** or **Confirm**. Each rubbing goes on the left page of the case. You can revisit a clue for the full story.
* Try the brass dials at the back of the middle path. A wrong turn resets the dials. Your notes stay put. The two ways to resolve the dispute have different gifts and different flags. Look for running water and a new tenant’s bean supports. Ask the four gardeners what they think.
* **Q** or the controller’s back button closes the book. Both the unfinished lock and the outcome travel with your farm save. The allotments are shared land. Planning stays at home.

This is the first chapter. The Keepers, the priory roll and the ancient oath are fictional. Nobody in a real allotment society has to wear a cloak on Thursdays.

## Music on the farm

The parlour ensemble shuffles 157 public-domain scores, about 7 hours and 8 minutes of music. Listen for strings under Debussy’s *Clair de lune*, or a glint of chip sound among the faster notes. Use **Next** on the title or pause screen to change pieces. You’ll hear every piece once before the next shuffle. Four seconds of garden sounds separate pieces. The ensemble makes room for the seasons, falling timber and time-pin music. Changing farm speed leaves the music at its original tempo. See the [scores and editions](PARLOUR.md).

### How the puzzle is saved

The records in `sim/thirteen.gd` use three integers. One bit per site remembers each encounter. The second integer counts correct turns in sequence. The third holds the final agreement. Keep the site order stable when adding chapters. Older farms begin with a blank record. The farm snapshot covers the gift as well as the lock. Rendering the water or reading a clue again never grants another gift.

The gate, actors, props and beds in `render_3d/thimble_end.gd` share the book’s coordinates. Static crops illustrate two planting styles. These beds do not run the player’s crop model. For a change to the path, lock, controls or map, run `tests/thimble.gd` and `tests/plot_pad.gd`.

## Around the parish

### Five toes in the mud

Open **F10 → Neighbours → Spindle Dairy**. On a controller, go through **Journal → Farm book → Neighbours**. A name in the directory takes you to the doorstep. Walk up and press **E** or use the interaction button to hear what the person has to say. You can visit in any order.

1. Look through the fence at Len’s cows. Eight animals have to queue at one feed rail. Raise the goggles with **G**, press **8** for Wildlife and hold **E** on the cattle to file the first reading. On a controller use **L1**, cycle to Wildlife with the D-pad and hold **R3**.
2. Talk to **Len** at Spindle Dairy, **Mo** the vet, **Dr Ellis** and **Professor Lint** on the Badger walk. Look for five toes in the mud. A walk by the windfalls at dusk is a good chance to spot their owner.
3. Meet **Edie** on the Chapel steps. Mo wants to stop the cull and give the cows more room. Offer **one log** for the extra rail or **host a fundraiser** for a professional badger vaccination team. Either way, Len calls off the cull, the contractor collects the unused cages and testing continues.
4. Go back to Spindle Dairy. Four of the eight cows can now feed in the second yard. Scan again and compare the two entries in **Journal → Scans**. Call on Mo once more to hear how things went.

The clue is the queue. Players can change the amount of close contact at feeding time. The story leaves the original source of infection unknown. Neither a paw print nor a count of cattle can establish that.

### Six gates and a yard book

At **Pear Tree Croft** follow the strip of long grass from the orchard. Contrast the pigs’ exposed soil at **Rooting End** with the rested grazing at **Whin Fold**. Lend Fay a seed drill at **Bare Bank** and look for the new ground cover. Find out why Asha left **Last Acre**.

Visit **Mossbeck byre** for three visiting cows, five sheep and two pigs. Check the yard book with **E** for a daily load of bedding for the compost heap. These animals follow their own grazing routes. Your own pens and livestock are still managed separately.

### Gran and the wolf

Let the farm calendar move on to the next day after the vote. In this fictional story a UN land fund makes an offer for two idle farms. Gran has strong feelings about the proposed wolves. Visit **Gran’s kitchen** at Red Shawl Cottage, **Birch Wood**, **Whin Fold** and **Last Acre** after the letter arrives. In the wood, compare the tips of the guarded and exposed saplings. Then take the four voices to Edie.

* **Study wolves first** gives Gran and Kit seats on the panel. No wolves are released in this chapter.
* **Ranger cull & shared venison** puts three servings of stew on Gran’s hob. Return to the wood in a fortnight and count the deer.
* **Protect young trees** lets the deer stay. Watch the protected shoots over the next sixteen weeks.

### Take the long way home

Ride down the high street past the crossroads. The walls follow the kerbs. The mill jump now has its own yard, and both routes under the viaduct leave the piers clear. At Mossbeck, approach a five-bar gate, let it swing open and look back once you’ve gone through. Try taking a bank at speed to jump the stones instead. Broken sections are reserved for land beyond the farm.

### Notes for contributors

* `sim/neighbours.gd` keeps the parish record. Each speaker has a permanent number. Append new speakers to preserve older saves. A visit sets one bit in the notebook. Gran’s letter starts a fresh set of responses. A saved farm without a parish record starts with an empty notebook. Time travel restores the votes, dates, bedding claim and meals along with the farm.
* The dairy uses two different observation slots for the same yard. In `render_3d/neighbour_farms.gd` the centre ray can meet a cow before the ground. The survey checks shoulder height across sloping fence panels. Keep the test in `tests/parish_calls.gd` when adjusting the fence, feed rails or cattle. The same suite checks the two votes, meals, old visits, snapshots and woodland growth. The woodland derives shoot height from elapsed days. It does not run a predator or disease model.
* `sim/streets.gd` defines the nine town road segments. The surface shader reads a distance map baked once at half-metre spacing. Keep routes, paving, grip, the map and traffic in agreement. Run `tests/high_street.gd` before moving a shop, wall or street lamp. It samples the street at quarter-metre intervals and checks both drives through the viaduct. Check the stock gates with `tests/intakes.gd` and `tests/parish_calls.gd`.

### Design and field references

* The approaches to the crossings use clear sightlines and a single description of each road. See [Daniel Wewerinke’s GDC talk on environmental puzzles](https://media.gdcvault.com/gdc2024/Slides/GDC%2Bslide%2Bpresentations/Wewerinke_Daniel_CreatingEnvironmentalPuzzles.pdf#page=23) and [Erwin Heyms on building an open world around road data](https://80.lv/articles/procedural-world-building-in-ghost-recon-wildlands).
* Close contact between cattle can spread bovine TB. Transmission between badgers and cattle can occur in both directions. Mo’s position on the local cull is her own. See [Defra’s bovine TB guidance](https://www.gov.uk/guidance/bovine-tb) and the [independent strategy review](https://www.gov.uk/government/publications/a-strategy-for-achieving-bovine-tuberculosis-free-status-for-england-2018-review/bovine-tb-strategy-review-summary-and-conclusions).
* Lint’s walk draws on [the Woodland Trust’s badger notes](https://www.woodlandtrust.org.uk/blog/badgers-what-do-they-eat-and-other-facts). The wood illustrates browsing and the uncertainty of indirect effects. See [NatureScot on deer impacts](https://www.nature.scot/professional-advice/land-and-sea-management/managing-wildlife/managing-deer/deer-management-general-guidance/deer-impacts) and [the National Park Service on trophic cascades](https://www.nps.gov/places/000/lamar-valley-trophic-cascades.htm).

## Field goggles

* Press **G** on foot. Aim at an actual plant until the green corners appear. **Left-click** to analyse it. **Shift** advances one lens per press. **1–9** still select a lens directly. The wheel zooms, and holding **Ctrl** reveals the clickable lens list.
* On the controller, **hold L1** to look, **double-tap L1** to keep the goggles up and **tap L1** to lower them. **D-pad left and right** change lens in numerical order. **Confirm** analyses a plant, which is the right-hand A on the Nintendo layout. **L1 + the old goggles button** opens Ponder. In the saddle the left shoulder retains its riding controls.
* For a first sighting, walk through the open farm gate. Look down at the daisies alongside the track. In Inheritance try the damson near the orchard. Observe a plant, then switch to Hydration, Guild or Sun & shade to see how that particular crop is doing. Look away to dismiss the note.
* Holding **E** or **R3** still files a ground reading. Reading a specimen can fill a free journal slot for that patch and lens. Existing ground notes keep their place. The Beds page remembers which wildflowers you have studied. Flowers are for observation here. The models cannot establish whether a real plant is edible.

## Beds and meadow flowers

Open **K → Beds** on foot. Choose a design and press **Carry bed**. A green preview marks a clear site. **Click or E** places it. On the pad, open the plant book with the upper face button, select Beds and use Confirm. Back stows the preview. Choose flowers the same way. Use **K → Plants** for crops.

1. Set a raised timber bed beside a flat patch and sow a broad bean in each. Compare them in wet and dry weather.
2. Fit a flower plug into the pot inside the tyre. The pot is reserved for habitat flowers.
3. Try rosemary near the centre of the stone spiral and water mint near the lower edge.
4. Build a hügelkultur mound and watch its height in a long forecast. The raised soil changes exposure. It does not guarantee higher yields.

Place structures and plugs in the present. They are included in subsequent forecasts and saves. The starter kit is free in this playtest, with space for 72 structures and plugs combined. The 12 meadow species are habitat plants with flowering seasons. The original 33 planting records still use the crop and harvest simulation.

## Finding a way out

Follow the two faded tracks over grassy banks, or line up with a set of old boards leaning on the stones. A short approach lets you roll over. A fast approach gives you airtime. Try the pair near the wheat fields, then the smaller closes near the orchard. Outside your holding, look for broken coping, rough grass and loose stones. The gaps run all the way through.

### How field studies work

* `sim/field_banks.gd` indexes the 52 intact crossings by 16 m neighbourhood. The same rise drives wheel contacts, boot level and the mesh in `render_3d/field_crossings.gd`. Only raised approaches relax bumper clearance. `intakes.gd` splits a ruined wall before generating its visible core or collision line. Any span meeting the 10 m margin around the holding stays intact.
* `render_3d/plant_reader.gd` compares the reticle to a projected stem, then samples the line of sight. The bracket is the fallback on existing scenery whose materials are shared. Growing crops read the current garden state. A flower observation uses the species and season. Detection is limited to registered plants and does not identify every decorative grass or tree in the distance.
* `sim/field_garden.gd` keeps one optional save section with the discovery mask and rows of position, kind and planting time. Do not renumber the 33 historic crop IDs, the six stages or the corresponding job codes. The flower collection uses young plugs, simplified leaf and bloom meshes and broad seasonal windows. Weather, cultivar and local variation can shift real flowering times.
* Bed height changes a local growth modifier during dry or waterlogged conditions. No extra water appears in the water balance. Bed height, settling speed, plug development and a 2.5 m flower neighbourhood are game values. The normal flower-visitor calculation applies only in the flowering phase. The log core has no automatic water or nitrogen bonus.
* Run `tests/nursery.gd` for placement, saving, targeting, lens readings and both control paths. `tests/goggles.gd` checks every position in the dial. `tests/wall_jumps.gd` drives 104 fast and 104 slow approaches, then checks the broken stonework from both sides.

### Field references

Flower shapes, habitats and seasonal windows follow the Yorkshire Wildlife Trust accounts for [oxeye daisy](https://www.ywt.org.uk/wildlife-explorer/wildflowers/oxeye-daisy), [common knapweed](https://www.ywt.org.uk/wildlife-explorer/wildflowers/common-knapweed), [red clover](https://www.ywt.org.uk/wildlife-explorer/red-clover), [yarrow](https://www.ywt.org.uk/wildlife-explorer/wildflowers/yarrow), [meadow buttercup](https://www.ywt.org.uk/wildlife-explorer/wildflowers/meadow-buttercup), [cowslip](https://www.ywt.org.uk/wildlife-explorer/wildflowers/cowslip), [harebell](https://www.ywt.org.uk/wildlife-explorer/wildflowers/harebell), [selfheal](https://www.ywt.org.uk/wildlife-explorer/wildflowers/selfheal), [lady’s bedstraw](https://www.ywt.org.uk/wildlife-explorer/wildflowers/ladys-bedstraw), [foxglove](https://www.ywt.org.uk/wildlife-explorer/foxglove) and [ragged-robin](https://www.ywt.org.uk/wildlife-explorer/ragged-robin). The Wildlife Trusts describe [common bird’s-foot trefoil](https://www.wildlifetrusts.org/wildlife-explorer/wildflowers/common-birds-foot-trefoil).

The bed designs draw on the [RHS raised bed guide](https://www.rhs.org.uk/garden-features/how-to-make-a-raised-bed), [RHS mint guide](https://www.rhs.org.uk/herbs/mint/grow-your-own), [RHS edible salvias](https://www.rhs.org.uk/plants/salvia/edible) and [Washington State University’s review of hügelkultur](https://pubs.extension.wsu.edu/product/hugelkultur-what-is-it-and-should-it-be-used-in-home-gardens/). The tyre is a fictional prop. For a real garden, [NC State Extension advises choosing other materials](https://gardening.ces.ncsu.edu/youth/there-are-better-options-than-using-tires-in-the-garden/).

## Quad rewind

In **Quick Start**, walk left past Mabel to the quad by the lane. In **Inheritance**, it’s beside you in the orchard. Face the quad and press **E** to ride. Stop near the trailer. A brass square on the minimap points towards it. Try loading a log, following the river downhill and crossing between a pair of striped posts. The nine blue rings on the local map mark fords as you come within range.

| On the quad | Keyboard | Controller |
| --- | --- | --- |
| Hitch or unhitch nearby, stopped on dry ground | F | D-pad down |
| Open the tailgate while hitched and stopped | C | D-pad up |
| Choose cargo with the tailgate open | A / D | D-pad left / right |
| Load or unload one unit | W / S | D-pad up / down |
| Close the tailgate | Q | Back |
| Rewind a free ride or undo a plunge | Z | D-pad left |
| Handbrake | Shift | Left shoulder |

**Try a plunge.** Away from the striped posts, drive carefully into a deep stretch. The farmer goes overboard and starts swimming. Press the rewind control once within **12 seconds**. The picture winds backwards, the wheel marks lift and the quad stops at an earlier dry point with the load intact. Release the throttle and press again to drive off. If you want to keep swimming, steer towards either bank. To retrieve a lost quad later use **F10 → Rides & dogs → Recover quad**. The trailer comes back with it if it was attached.

**What goes back?** The quad, rider, hitched trailer and recent tyre marks. A press normally takes you about 3¼ seconds back. The game looks for a dry landing for both axles in up to eight seconds of recent riding. Stopping, unloading and loading are safe. Changing cargo, hitching, unhitching, starting a race or reloading a save starts a fresh recording. If there is no dry frame, the farm book still works. The wider farm, passing traffic, other animals and calendar keep their own history. Use **T** for a long farm experiment. Bea’s timed race has no rewind.

**What fits?** The trailer has 12 spaces for firewood, stones and harvested produce. Fruit and vegetables come from your basket first, then from the barn if the trailer is within 21 metres of it. Unloading puts them in the basket. Wood and stone come from and return to farm supplies. You can leave a loaded trailer parked and save the farm. Scenery and loose props stay in the world.

**Read the ground.** Ride the same bend on road, gravel and grass, then after rain. Use a short handbrake tap to slide further. Compare a walking pace and a fast run over the same round hill. For a quieter crossing, take Sorrel. Turn in place with **A / D** or the left stick. The horse wades at the posts and swims in the deeper pools.

### Notes for contributors

* `sim/river_bed.gd` stores the nine stations. The main beck and reserve use distance along Z, the tributary uses X. `Reach.crossings()` translates from the local reserve map. Move a station once and the depth, mesh colours, posts and minimap move with it. Bridge decks take precedence over the surface. The renderer draws all the posts in one mesh.
* The ride code splits a frame into steps of at most 10 ms. `sim/ride_surface.gd` reads the road, lane, wetness, turf, sand and ford at the tyre contact. A fast turn lets travel direction lag behind the handlebars. The rear axle of a loaded trailer follows the pin along a fixed-length tongue and takes the inside line.
* Imagine rolling a wheel over a rounded crest. Compare the centre height with the two ends of a wheelbase. Divide the height difference (twice the centre minus the two ends) by the square of the half wheelbase to estimate curvature. Multiply by speed squared. When following the ground would require more downward acceleration than gravity can provide, check clearance ahead to ignore tiny bumps. Then use the local slope to find takeoff speed and apply gravity until there is ground contact. The game's gravity and suspension are tuned for play.
* `render_3d/rides.gd` keeps at most 256 recent poses. For each one, `sim/earth.gd` saves the previous bytes of each touched 8 m tyre tile and previous values for changed compaction cells. A 96 × 96 one-channel tile takes 9 KiB before compression. Read the records newest first to undo contact in order. A pose represents the instant **before** the corresponding writes. The rewind shader samples the picture underneath the HUD and only runs during playback and its short fade.
* The save has one optional trailer record in `sim/walk.gd`. Older farms get an empty trailer by the yard. Stock moves once in `transfer()`. Clear ride history on either side of a load change to prevent a second copy of the produce. Rewind frames stay in memory. Never roll back a race payout, change the weather clock or seek the farm timeline here.
* `tests/river.gd` checks the two starts, depth marks, horse, swim, loaded crossing, wheel contact, takeoff, stop, second plunge, recovery and save compatibility. Run it with Godot's `--headless --fixed-fps 30 --script res://tests/river.gd -- --capture` from the project root. Use a separate test save directory for any new test.

## Market day in Mossbeck

Choose **Unknowable Growable** on the Rides & dogs page to arrive at Jo’s striped stall. The library noticeboard next door points you to the next garden that needs a hand. The eight planting agreements and beds carry over from earlier saves. You can also stop people on the pavement for a chat.

Walk past the library for the tea rooms. A pot costs a penny and lifts morale. Across the square, a warm oatcake from Pye’s Bakery restores energy. The counters serve from 6.30 am to 6 pm. You keep your penny if you’re already full up. The clock tower tells farm time.

The red **6** on your map marks the free bus. Follow the high street past the tea rooms. At the shelter press **E** or confirm. That skips the wait for the next departure. Enjoy the ride, look around or press again to skip to the other stop. The quad stays where you left it. You can also take the same lane up from the valley under your own steam.

**E** on empty ground leaves you on foot. To watch wildlife press **F4**. The market, monuments and stone circle retain their own interactions.

## Moor End Golf Club

Follow the first tee sign from the bus stop. Stand between the two white blocks. The small green boards number the holes. You can also start a round at any other tee. This is a friendly round on the hills, with an assisted line to the pin.

| On the course | Keyboard or mouse | Controller |
| --- | --- | --- |
| Play golf at a tee or challenge Bea in the rough | E | Confirm |
| Adjust your line | Mouse or A and D | Either stick |
| Start the swing meter | Click or Space | Confirm |
| Strike near the brass mark | Click or Space again | Confirm again |
| Move to the next tee once the ball drops | Space | Confirm |
| Leave on foot | Q | Back |

The club changes with distance. Uphill shots need more power. Sand shortens the carry and checks the bounce. If the mark is hard against the end, you may need another shot. A round is local to this outing. Loading a save resumes on foot. The farm clock holds during travel and play.

### Reading the turf

Walk to the striped grass and put the goggles on with **G**. Any lens opens the club’s maintenance record. **2** shows the timer and the water-butt comparison. **3** looks at fertiliser and runoff risk. **4** and **8** look at lost flowers and bee forage. Compare a fairway with the putting green by a red flag, the rough and the sand. Hold **E** or the right stick button until the ring fills to keep a note in **Journal → Scans**.

This club values green stripes enough to run its sprinklers every summer morning from 6 to 9, even in the rain. During a dry spell, look for the rough turning straw-coloured at the edge of the watered turf. Compare the two sections of the bar. What would happen if the club concentrated on just the greens?

Moor End’s managers, chemical purchases and timer are fictional. The treatment record shows the latest visits. It identifies a possible route for nutrients to move downhill. It does not measure chemical residues, predict specific harm to wildlife or change the player’s water supply. Some real clubs use moisture readings and tolerate colour changes to conserve water. [USGA course care](https://www.usga.org/articles/2013/02/course-care-irrigate-for-playability-turf-health-not-color-21474854325.html) · [EPA nutrient runoff guidance](https://www.epa.gov/nutrientpollution/what-you-can-do-your-yard)

### Sorrel and the lane

On a **new farm**, look along the fence opposite the garage. Sorrel has a green saddle cloth and a white blaze. The horse hitched to the red cart stays with the cart. Stand beside Sorrel, press **E**, turn the camera with the mouse and build up to a gallop. Press **Space** to jump. Wait for four feet on the ground before using **Q** to dismount.

Watch for the green pickup on the high lane and the red post van by the bakery. They slow for people. A tap against a door lets you slide past. A square hit slows you and pushes the car aside. The bus brakes and holds its line. Nobody gets hurt and there is no repair bill.

**Continue** uses the places you saved. **F10 → Rides & dogs** takes you to an old parking place in one step.

### Quad racing

Bea, Ned and Sol have parked in the rough above the first jump. Find the crate of vegetables beside the spare tyres. On foot, press **E** to take their dare. The club has no part in it.

On the quad, press **G** or the **right shoulder** to visit the links. Ride the striped fairway at your own pace. Cross the amber stripes at speed for a jump. Look back after a tight turn to see the twin tracks in the grass. For the scenic route, follow the lane past the garage and the Moor End signs.

Press **G** or the **right shoulder** again on the course to race. **F10 → Rides & dogs → Bea’s dare** also enters the race directly. Hold **W** or the right trigger through the countdown. Steer with **A/D** or the left stick.

* Beat Ned, Bea and Sol over two laps. Ride between the pairs of orange rags. The amber marker and the minimap point to the next gate. Skipping a gate or crossing it backwards earns no credit.
* For a sliding turn, build speed, steer and briefly hold **Shift** or the **left shoulder**. Let go as the nose points at the exit. Hold longer to stop. **Space** or confirm still stops the quad immediately.
* Follow closely behind a rival to fill the slipstream meter, then pull out and pass. Land facing along the fairway for another burst of speed. The rough and sand traps slow you down.
* **R** returns you to the last gate while the race clock keeps running. **Q** or Back retires to free ride. Press it again to get off. After the finish, press **G** for a rematch.
* First wins three winter cabbages and, in Inheritance, a seed kit for field restoration. Second wins five carrots. Third wins two carrots. Look for the vegetables in the barn. Your best finish time and win count appear in the farm book.

Save after finishing to keep the prize. Continuing a farm brings back your parked quad and tyre marks. A race in progress ends on exit. Rain gradually softens the tracks.

### For contributors

**Check the arithmetic.** `sim/links.gd` paints one square metre per texel. The turf ledger in `sim/turf_care.gd` reads that same mask. A bunker takes precedence over a green, and a green over a fairway. The timer covers the full strip including crossings. The model assumes 4 mm each morning from June to August. One millimetre over a square metre equals one litre, so 14,286 m² of fairways use 400,008 L in seven mornings. The six greens cover 1,814 m² and use 50,792 L. Watering only the greens would cut this *fictional scheduled volume* by 89%. This comparison describes the club's choice to keep the fairways green. It is not a measurement of evaporation or a recommended watering schedule.

**Time and saves.** Once seven complete summer days are available, the report uses the last seven complete days. At other times it shows the driest week of the most recent completed summer, reconstructed from the farm's seeded climate. Under 10 mm per week counts as dry here for gameplay. The model honours the most recent forced weather event stored by the farm. It caches by day, seed and event. The graphics use the current season even when the goggles are reading an archive. No meter or chemical counters need to advance during time jumps.

**Journal.** There are four club habitats per optic, appended after all garden and field slots. `ui/almanac.gd` handles slot IDs, refreshed readings and titles. The corresponding upper bound in `sim/farm_files.gd` allows these new records. Keep the 512-note and 300-character limits. Older builds may reject a save once it contains a new club note. Use a spare slot for rollback tests.

**Verification.** Run `tests/turf_view.gd` for the water arithmetic, automatic dry and wet week selection, live camera ray, nine lenses, right-stick filing, repeated observations and save/reload. Run `tests/soil_recovery.gd`, `tests/expansion.gd` and `tests/spadeful.gd` to guard the other two coordinate ranges.

- `sim/moor_road.gd` shares a baked line between the minibus and its road texture. The surface texture is painted once. Both terrain meshes call the same grade function. Change the stops, shelter positions and terrain together. The minibus uses a separate camera state and never occupies one of the four saved vehicle slots.
- `render_3d/precinct.gd` places shopfronts, the clock, stalls and pedestrians. Walks are closed lists of points in metres. Check every segment for collisions after moving a planter or a table. Interaction priority lives in `controls.gd`. A pedestrian cannot take an interaction away from a bed.
- `sim/links.gd` pairs each tee with one pin. ORDER describes the way round, starting near the coach stop. `render_3d/pitch_putt.gd` moves from aim through power, swing and flight to the next lie. It uses an assisted range estimate, a ballistic arc and a short roll. The scorecard, walking circuits and bus position are transient.
- `tests/village_life.gd` samples three tracks across the road, checks pedestrian paths and old positions, tests trade and wildlife controls, rides both ways, plays nine holes and enters a race. The controller checks inject logical buttons. Check the feel on hardware too.


**Rider.** In `render_3d/sorrel.gd`, the moving saddle is the parent of the seated legs. The wardrobe supplies the boots. Each boot keeps its own indexed mesh. Fit once on mount, then reuse those meshes as the rider moves. On the ground the hooves sample terrain after the horse reaches its new position. In the air the knees fold and the rider tips forward. Match the reins to the palms after the torso rotates. Restore the walking rig on dismount.

**Handbrake.** In `render_3d/rides.gd` the quad can face further into a turn than its direction of travel. With the rear wheels locked, steering opens that angle. The camera follows part of the rotation. Releasing the brake makes the tyres grip again. Exponential damping keeps this similar at different frame rates. The sprint key and map shoulder bindings come from the existing control profiles.

**Traffic.** `render_3d/traffic.gd` samples a pair of closed curves in metres. Drivers check the road ahead, including pedestrians and parked rides. Treat each bumper and side as a face of a rotated rectangle. Push the rider clear along the shortest path and remove closing speed along that direction. Leave the sideways component alone so a scrape can turn into a pass. A damped spring brings the car back to its path. The bus uses its own schedule. Vehicle contacts, lane offsets and driver positions are temporary. Keep these visitors out of the saved soil and pathfinding grids.

**Check a change.** `tests/lanes.gd` measures the mesh bounds for the trousers, checks dismounting, sliding, grip, stopping, yielding, two kinds of bump, lane recovery and the switch from friends to rivals. It checks the width of both routes every half metre. Set `MOSSBECK_SHOTS` to an existing folder and run with a display to inspect the poses. Repeat the yard check in both story and quick start.

The saved courtyard map reserves the original delivery tile at (−2, 25). When setting up navigation, keep live visitors separate from that map so moving a neighbour cannot invalidate a saved farm. Check the older courtyard with the OLD_YARD fixture in `tests/yard_access.gd`.

The start positions live in `sim/ings.gd`. Only `front_start()` in `front_door.gd` chooses a new parking spot. `I.START` still holds the recovery and Miller’s Run locations. Save slots with 11, 13 or 14 vehicle entries remain readable. After the first race finish the list grows to 16 entries for best hundredths and wins.

The golf course crosses two terrain meshes. Both use `sim/links.gd` for their heights. Move a gate there and the spline, painted fairway, rag markers, racing lines and map follow it. The jumps, sand and greens are separate surveyed positions. The loops in `sim/links_race.gd` use actual metres travelled. For a gate to count, the quad must cross its plane forward and inside the two poles. Checking just the current segment keeps the test small and prevents a shortcut over the middle from counting as a lap.

The ride integrates short steps in `render_3d/rides.gd`. Draw the clubhouse, poles and moving rivals in `render_3d/links.gd`. The club allows wheel marks through `sim/earth.gd` without granting farm ownership. On finishing, credit the barn once and save the result with the ordinary farm. The competition state stays out of farm snapshots.

Run `tests/quad_start.gd` for mounting and parking, `tests/cup.gd` for a complete drive and `tests/roads.gd` for the original jumps. With `CUP_KEYS=1` the test driver uses taps instead of analogue steering. Set `TEST_FPS` to 30, 60 or 120 to compare physics steps.

## One good outing

1. **Old Chapel / Swap** takes you to the porch. Walk through the open doors. The neighbours have brought 18, 22 and 26 cm pans and the wrong lids. Walk up to a table and press **E** or confirm to pick up a spare. Match it to a pan. A poor fit stays in your hand. Finish the circle and watch everyone head home. You can save halfway through.
2. **Unknowable Growable** takes you to Jo. Talk to her first, then follow the green dots. At each bed, ask what people would like to grow, then interact again to lend a hand. Look for the school, station, canal and five other spots. The square on the compass marks the chapel. Away from your land, use your boots. Planning, time trials and farm management are for your holding.
3. **Pip** is the scruffy terrier with the blue collar. Stand still on the green south of the chapel and watch the dogs meet. Give Pip time to settle on the farm or send her home from the book. Bracken, the working collie, still needs adopting through Farm & crew. Herding takes precedence over play.
4. **Pip’s rat run** starts on your land. Hold **W** to run, steer with **A/D** and tap **Space** to leap. On a pad use the left stick and the confirm button. The scent helps steer around bends. Time a dash alongside a rat to tag it or stay within nine metres as it bolts down a hole. Clear all three. Hop logs and avoid bales and barrels. Follow the sticks and planks for a boost. **R** retries the same run. **Q** or Back leaves. Try again after parking somewhere different.
5. **Ride Sorrel** for a wall jump. Build up speed and press **Space** just before the stones. On foot, press Space once to jump and again to catch a reachable lip. Look for stacked timber and crates leading to the shop roofs.
6. **Quad bike** waits along the lane to the left of Mabel in Quick Start and beside the orchard in Inheritance. Stand near it, face it and press **E** or confirm. Ride straight ahead to explore or press **R** while mounted to line up with the hay jump. Accelerate straight between the flags. The orange dot shows the next turn of Miller’s Run. For the beck jump, take the boards northwards beside the harvest bridge. The mill and viaduct have their own jumps. Allow about 20 metres to get up to speed.
7. **Combine** starts on the north edge of the wheat. Lower its header and drive south. **Tractor** lowers the seed drill instead. Go over stubble to establish living cover. Compare the soil score today and after six weeks. The model rewards coverage and time, with a penalty at year end for leaving land bare. The score is a gameplay index.
8. **Timey Wimey** starts with **T** on your own ground. Play the forecast without a queued job. Watch the farmer nip off on errands and come back. Queued jobs take priority. These little trips leave your saved position, resources and time points alone.

| Riding | Keyboard | Controller |
| --- | --- | --- |
| Mount or interact | E | Confirm |
| Steer, accelerate, reverse | WASD | Left stick or triggers |
| Jump, stop, toggle implement | Space | Confirm |
| Slide on the quad | Hold Shift while steering | Hold left shoulder while steering |
| Look around | Mouse | Right stick |
| Wider view | V | Left face button |
| Recover at Lower Ings or last race gate | R | Top face button |
| Dismount or leave | Q | Back |

Driving and the pursuit hold the farm clock. Leave a ride on the ground before walking off. On loading a farm you resume on foot. Parked rides, harvest, seed cover, town gardens, pan lids and rat-run wins belong to that save. An unfinished chase is temporary. Use a separate save slot if you also play older versions.

## Inside the project

- The playable square is 2,016 metres across. The nearby garden has individual crops. The valley wheat uses 720 four-metre cells. See `sim/ings.gd` for the land boundary, road survey and save fields. Older saves receive a fresh valley ledger.
- `sim/rat_run.gd` samples a 79 × 79 metre patch once per start. It blocks the live buildings, plant sites, walls, water and parked vehicles. A weighted grid search discourages retracing the last leg. It samples the path every 40 cm, checks the width at each point and leaves intersections clear of props. A retry keeps the route seed. A new outing changes it. If the local area is too confined, the course tries the home yard.
- `render_3d/kennel.gd` owns the temporary scenery and camera. A tag is nonlethal. Steering is assisted along a path. The event does not simulate a permanent rodent population. The dogs use local movement rules and animation. They can regroup after a long separation.
- `render_3d/chapel.gd` draws the neighbours, tables and procession. Only the arrangement of the lids persists. The chapel is open. Most shopfronts are exterior scenery.
- The Godot Workshop has a separate editable Parish scene. Run the project to see the scripted game. Changes to the study scene do not propagate to the procedural game automatically.

## Rani’s forest garden

From a Quick Start farmyard, press **F10 → Rani’s PDC · Tutorial**. In Inheritance choose **F10 → Neighbours → Pear Tree · PDC**. Press **E** at Pear Tree Croft to talk to Rani. Join her Permaculture Design Course and follow the gold marker between the numbered signs. Press **E** at each stop. Look around before deciding. Rani will give a hint if you want to try again.

The six stops cover observation, compost, water, planting layers, habitat and sharing the harvest. Walk under the vines, follow the overflow and look for places where light reaches the ground. Each lesson leaves you a practical idea to try back home. Progress travels with your save. Ask Rani for your field notes to revisit a lesson. This is an optional introduction to play.

## A crown or a whole tree

Inside the tool shed press **I → Cutting → Chainsaw**. Find mature hazel on the verge near the shed or grow hazel, willow or alder. Face the stem from about a metre and a half away. Look for the cut ring.

* Hold **right mouse / LT** for a vertical strike. The branch on your side goes first. Release, walk round and choose another. Each gives one green for the heap. Taking all four leaves a high pollard. Individual shoots take 180 game days to fill out again.
* Hold **left mouse / RT** for a horizontal strike. The trunk carries its remaining branches down. You get one log and the base starts growing again. The axe still takes three chops.
* Release early or look away to stop the cut. Press **0** to put the tool away. The old apple, scenery and neighbours’ gardens stay intact.

The fall is a visual and sound effect. Timber goes into your inventory on the cut. Fallen branches settle and disappear.
