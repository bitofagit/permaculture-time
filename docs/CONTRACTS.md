# Mossbeck 0.2.12 simulation notes

Mossbeck models one fictional farm. Its authored soil, clock, rainfall and tool responses are for comparing experiments in play. The plant book models growth and planting patterns with illustrative parameters. The farm and its schematic groundwater section are unsuitable for real site design or plant identification.

## State and time

* sim/valley.gd owns the land and locations. X increases west and Z increases north. N faces positive Z and resets the overhead camera to the valley centre, 56 m range and 0.93 radians of downward tilt. In sim/walk.gd one minute advances the crew, then rainfall and drainage, then any gauge. The date starts at 07:40 on 30 September. A non-leap calendar repeats. The light travels east to west from 06:00 to 18:00. There is no latitude or seasonal adjustment.
* The procedural sky and shadows follow the fractional minute. The full moon follows a low southern arc every night, rising in the east. Stars and clouds are decorative. At dusk the gate, shed and farmhouse lights come on and the larks quieten.
* The live game measures active play with a monotonic timer. Menus, loss of focus and pause stop the clock. Frame captures use the recording frame rate. At 1×, sim/timeline.gd runs one minute of simulation in 60 real seconds. F changes the multiplier and Shift + F cycles backwards. The former default is available at 240×. Rest advances at 2880× and wakes the player at 06:25 at 1×.
* T records the initial second including its fractional part. Trials always enter the planning camera, paused with 240× selected. B shows plain ground and P reveals the survey controls. Walking and goggles are unavailable until the trial ends. The map pointer stays free. Both exits restore the original camera and equipment. O toggles playback, Y reverses and Backspace seeks the pin. The second T asks for confirmation. Escape retains the experiment. Confirming at the pin restores the original state. Any later choice retains that state and pending work, resets speed to 1× and discards this timeline. There is no disk save.
* sim/events.gd groups actions by farm minute and stores the phase of each input. The interactive trial records plans and queue changes. The renderer can follow Nell independently of simulation history. Camera aim, interface preferences, cosmetic poses and score are outside farm history. Tool favourites are device preferences. A paused action at the pin goes just to the right of the untouched origin.
* The first edit after a rewind drops later actions and checkpoints. Checkpoints precede that minute’s actions. Up to 54 are retained, including the original. Detailed steps checkpoint every twelve minutes and estimates once per day. Seeking starts at the nearest prior checkpoint and yields between batches. Action data grows with play. Confirmation clears both the events and snapshots.
* Every Farm point supplies one hour of detailed playback. The initial six hours increase with surveying, climbing, discoveries and practice. Creative and Dev can continue in detail. U and the day buttons choose a separate, approximate extension in all modes. The existing recorded portion stays intact. The line fades logarithmically with estimated time. The fade conveys model limits without assigning statistical confidence.
* sim/outlook.gd applies the two-day shower schedule in daily totals. Each square metre can soak up to 144 minutes of its drainage rate per forecast day. Evaporation takes up to 3.24 L, the aquifer can take surplus above 16 L and remaining soil storage is capped at 24 L. Excess leaves the model. Roof collection and hose use retain the same stores. The approximation omits detailed routing, within-day flooding and new gauge stamps. Growth checks run hourly. Nell’s queue still runs minute by minute. No seasonal growth, pests, succession or nutrient cycling are predicted.
* Multi-day playback holds the last lighting and sky conditions. The clock and farm continue to advance. Pausing shows the selected sky. The optional answering phrase in audio/turning.wav shares the original eight-bar rhythm and enters more clearly with repeat pins in one session. tools/time_music.py regenerates it.

## Pointer and animation

* ui/gestures.gd tracks a temporary Control hold separately from Tab. A hold interrupts the current tool stroke. Releasing Control restores mouse look if the view, focus and menus allow it. A secondary click can operate the HUD on macOS. Leaving the window clears the hold because the app may miss the key release.
* render_3d/farm_motion.gd integrates the elapsed frame time with a gain of 1 + 0.26 per doubling of speed, limited to 4. Weather and wingbeats use 35% and 16% of that extra speed. Pausing holds these phases. Reversing trial playback runs the animated phases back. Particle rain still falls downwards. Cosmetic poses are outside the snapshots, so a seek restores simulated positions and jobs without reconstructing every wingbeat.
* Nell's route changes once per farm minute. The renderer interpolates the most recent step within that minute. Farmer movement, jumping, swinging tools, aiming, menus and sound use their existing timing. tests/pace.gd covers focus, gestures, HUD actions, speed changes, equal walking distances on dry ground, grazing and a full job with rewind. Run a windowed capture with SHOT set to an existing directory and pass --fixed-fps 30 -- --capture --pace.

## Plants and discovery

The 33 entries in data/plant_book.json retain the July P4S plants_v3.csv identifiers, names, layers, lifecycle, days to mature and base yields. Heights, root radii, visual palettes and observation prompts are editorial choices. The game interprets the old moisture bounds as minimum soil storage and maximum tolerated standing water in mm. These values, bonuses and short orchard cycles are for play. They have no predictive value for real gardens.

* sim/garden.gd stores species indices, continuous planting positions, age, water stress, companion matches, basket totals and 12 discovery bits. The established apple occupies index zero. Space is limited to 96 plants including that tree. Centres must be more than 0.69 m apart. Hand planting uses the ground ring. Nell uses the target cell centre. The prepared planting spot is visual and leaves the soil drainage rate unchanged.
* One day of active growth adds 14,400 tenths of a minute. New Farm sowings start at zero percent. Nearby open plots within 3.55 m can receive seed jobs without increasing survey coverage. Other Farm jobs require a prior scan. Creative and Dev can set stages zero to five. Dry soil or high standing water pauses development. Stress builds for up to six hours and a plant straightens when suitable moisture returns. Growth samples the existing water model without removing additional water. There is no seasonal or nutrient solver for crops.
* The Z preview animates the species mesh without advancing the farm or changing replay. Stage k is dated at the current farm minute plus k/5 of the nominal days to maturity. This is an ideal baseline. The simulation also considers water and companions.
* A named group needs each distinct companion to overlap the core’s illustrative root radius. Seeds begin participating at the start stage. Only the core receives the July multiplier and harvest bonus, once. Mature perennials restart at bud after harvest. Annual crops leave a gap. Zero-yield plants provide scenery. Group discoveries add one forecast hour apiece.
* Orders retain the existing integer format. Tool codes 1 to 5 are unchanged. Plant codes are 6 + species index × 6 + initial stage. Each trial snapshot includes the full garden and plant orders. Discard restores the earlier journal as well as the crop state. The open page and camera remain outside the snapshot.
* tools/crops.py reads the book and makes a Blender GLB for each species. The cards show a rotating mature specimen. The five companion rules have 25 fixtures in tests/companion_cases.json covering overlap, separation, a missing partner, edge placement and repeated partners. The field test exercises 27 apples, goggles and a reversible worker planting.

## Water

One cell is 1 m². The field has 81 × 81 cells. Elevations are integer micrometres and volumes are mL. In this grid 1 L of stored water on a cell is 1 mm of depth. Flow is the volume leaving a cell in the latest minute, shown in L/min. Summing transport over many cells counts the same water repeatedly.

Rain starts at 09:00 on day one. A second shower at half intensity starts at 14:00 on day two. The schedule repeats every two days. The 144-minute full shower supplies 37.147 mm. A flag records depth, peak and transfers. After rain stops it stamps Pool at a peak of 100 mm or above, otherwise Runoff if cumulative outflow exceeds 53% of local rainfall and Soak otherwise. These are game thresholds.

The shed diverts rain from 15 cells into a 240 L butt. Overflow reaches the adjacent outlet cell. The hose takes up to 8 L from the butt first and then from a shared aquifer capped at 2,400 L, through the well. Empty stores block irrigation. All modes use the same finite water.

1. Each cell absorbs up to its current drainage rate. The base range is 27–202 mL/min. Rain that lands on the shed is counted once.
2. Excess moves towards the lowest head among four neighbours and the cell itself, capped at about three quarters of the water and half the head difference. A second buffer receives simultaneous transfers. The southern edge exports excess.
3. Every twenty minutes each cell loses up to 45 mL from soil to evaporation. A fraction of soil water above 16 L drains to the common aquifer, up to 400 mL per cell and subject to available capacity. The cutaway colours local soil and marks prior recharge. Its water level represents the shared reserve. There is no spatial groundwater solver.
4. The balance is rainfall plus the initial 110 L butt and 900 L aquifer, less surface, soil, butt, aquifer, evaporation and cumulative export. Internal hose and recharge transfers cancel. All tests expect zero residual in mL.

The hose regression in tests/time.gd places 8 L at the gate in dry weather. In this build the whole field holds 158 mL of the dose in soil after one minute and 3,434 mL after ten. The remainder is still on the surface, including any water that has travelled downhill. Playing those ten minutes at 240× gives the same snapshot as ten one-minute steps at 1×. These are values from the game model.

The isolated 192-minute regression disables the farm stores and runs one full shower with 48 minutes of drainage. Its expected totals are 243,721,467 mL input, 168,840,656 mL absorbed, 33,402,552 mL exported and 41,478,259 mL on the surface. The highest peak in that fixture is 1,278,113 mL at (2, −5).

## Observation and work

The goggles sample a view cone with approximate line-of-sight tests. Height and magnification extend range. Nearby and closely inspected cells supply finer soil detail. Ponder uses remembered survey levels with live simulated measurements. Bird’s-eye has no information overlay. A successful manual stroke also records that square in detail.

The spade lowers a cell by 20 cm per use up to 60 cm. Raking restores the original height. The hoe cuts a 6.5 cm furrow. The rotavator sweeps a 1.2 m radius along the path of its tines. Workable one-metre cells with centres in that swath receive the drainage and grade changes. Each treatment replaces its previous grade or drainage effect. These simplified effects are immediate and persist in the session. There is no sediment or crop model.

The ground and grass shaders share a continuous field of tool marks sampled twelve times per metre. Each stroke records its distance from the edge and the type of tool. Checkpoints include compressed marks, so seeking and discarding restore the same outlines even between cells. Working by hand tests the route from the player to the implement for obstructions. Holding the rotavator down samples travel more often than it awards practice. Releasing the button ends the stroke.

After three successful hands-on uses, a tool can be painted on surveyed ground. Nell takes up to 120 pending orders, avoids duplicate tool and cell pairs, follows an orthogonal route at one cell per minute and spends three minutes and five stamina on a job. A blocked job is counted and skipped. At low stamina or while idle she rests. The static navigation grid handles trees and buildings. The hose follows the player visually and can cross obstacles.

Tests in tests/time.gd cover repeatability, revised plans, checkpoint eviction, confirmation, dry hose, calendar and solar direction. tests/controls.gd exercises real game objects. tests/tour.gd uses mouse events and produces optional screen captures. tests/balance.gd preserves a fixed water reference. The release smoke test is part of main.gd.

## Tool storage

The Farm kit is a set of tools taken during the session. A new game starts with empty hands and an empty kit. Taking an implement equips it. Stowing leaves it in the kit, returning removes it. The number keys equip tools already in the kit. Creative and Dev retain free equipment access. Manual practice remains separate from possession and favourites.

The wall list has five physical slots. It saves only the preferred tool names and their order to `user://mossbeck_tool_rack.json` on this device. Empty slots are allowed. The presentation skips tools already checked out. The catalogue can show additional pages independently of hook count. A reticle ray tests the tool heads, handles and the wall board within reach. Pickup and catalogue actions are confined to the shed. The local rack preference is outside time-trial history. Automated shed checks use a separate test preferences file.

## Footing and reach

Only grounded jumps add vertical velocity. A second Space during flight requests a handhold for 0.4 seconds. The first reachable obstacle in the movement direction, or straight ahead when stationary, can start a pull. The walker can stand, walk off, or jump again after contact. The contact heights in sim/footholds.gd follow the model dimensions in tools/craft.py and tools/homestead.py. These are simplified surfaces for play. The indoor floor remains separate from the pitched roof above it.

Ground work, field markings and access to stored tools require a grounded walker. Tree climbing remains a separate single-press action. The climbing rig temporarily parts foliage around the player, then restores the normal tree and walking rig. The existing tree survey reward is unchanged. Camera and traversal state pause while overhead. Home clears the movement state.

## Yard and rain

The well has separate surfaces at 0.915 m for the rim and 2.235 m for the wooden beam. A fall over the gap between the beam and the rim settles the character onto the nearest stone. The support query takes world foot height so a roof and the furniture under it can share a footprint. Only authored static surfaces are considered. Trees still have their separate climb action.

The barrel approach curves around the corner of the shed. During a jump the camera retains the exterior view even if the path grazes the indoor footprint. The camera samples clearance along its line of sight to ease around the eaves, well and gate. tests/yard.gd covers eleven approach angles and a full camera rotation at each landing.

The rain loop follows precipitation. Cloud cover still anticipates the next shower visually. Soft is the initial level. Faint attenuates rain by 8 dB and Off pauses the rain track. A roof attenuates rain by 6 dB. Running water, birds and music have separate sources. Changing the audio mix leaves all water accounting unchanged.
