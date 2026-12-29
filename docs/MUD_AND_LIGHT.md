# Permaculture Time 0.2.50
## The morning after rain

Walk up the slope with the rising sun behind a tree. Step sideways until it peeks through the branches. Then look down at your boots. The same shower that softened the morning light has left ground that remembers your walk.

### A five-minute outing

1. **Try the light.** Start on Full. Look through the orchard towards the low sun. Press **L** to cycle through Light, Ultra and Full, or use **Settings → Graphics**. Watch where the tree shadows interrupt the shafts. Mist varies by weather, location and hour. It thins out in the planning view so you can still read the land.
2. **Try a dry start.** Use **F10 → Rides & dogs → Quad bike**. Find a clear strip of your own grass and accelerate from rest with **W**. Look back with the mouse. Look for pale dust, tumbling crumbs and a pair of tracks. **Q** gets you off on the ground. The farm clock waits while you ride.
3. **Make it muddy.** In Creative or Developer, while on foot, hold **Control** and click **Test shower** at the top, or find it under **Esc → Rules**. In Farm, check **F3** for the next shower. Close the forecast. **Shift + F** from normal speed selects the fastest regular rate. Give the rain about 50 farm minutes to wet the ground, then use **F** to return to normal. Try the same start. Expect darker clods, droplets, wet highlights and a stronger burst at take-off than at cruising speed.
4. **Run a small experiment.** Walk back and forth along one line on damp garden grass. Use **G**, then **5** for **Root zone**, and compare that strip with the ground next to it. Watch the intake limit drop as packing rises. Try the same comparison near a tree and away from its roots. Both Packed and Roots are indices out of 100. Roots measures local water demand. The millimetres describe water still in the soil.
5. **Change the result.** Take a spade or rotavator over only half the marks. Check which half now admits rain more quickly. Save on foot with **F5** and reload. Press **T** and watch a run of wetter weather. Returning to the pin restores the earlier tracks. Keeping a later present keeps its changed soil.

Older farms start with a clean contact layer. Keep a manual save if switching between releases. The standalone Mac copy and the editor use the local Mossbeck saves folder. A version installed under the external Playtests folder uses the shared Farm saves directory on that drive.

### How the simulation works

- **Contact.** The game samples distance travelled on the ground. It alternates feet and hooves, places the barrow wheel separately and uses different tyre spacings and loads. A wet pass presses a hollow and displaces a small rim. Repeated traffic deepens it. The quad, combine and tractor respond to the hollows with damped suspension. Collision and jump geometry stay stable. Particle kicks use throttle, direction and speed as an estimate of wheel slip.
- **Two scales.** On your holding the game saves relief in 8 m tiles at 12 samples per metre. Only touched tiles exist. A 48 m texture window follows the camera. The central garden also models compaction and rain intake by square metre. Farther fields use a shared surface wetness estimate. A wet sheen there is a visual effect and cannot supply irrigation.
- **Persistence.** Rain and thaw round old marks. Around 36 mm of cumulative liquid precipitation removes a print in this tuning. Compression can take longer to ease. A day of dry weather alone leaves the shape in place. Digging and foundations clear the affected ground. Sparse tiles are compressed for saves and timeline checkpoints.
- **Water.** Overlapping root zones draw from water already in the soil. Transpiration goes into the same water balance as evaporation. Ground cover reduces evaporation while living plants still use water. The detailed model updates this demand every 20 farm minutes. Distant forecasts use daily buckets. The model is for experiments in the game. Local soil tests are needed for real planting decisions.
- **Rendering.** Full and Ultra use shadowed volumetric fog with local banks over the orchard and low ground on Forward+. Light uses distance haze. The particle pool has 196 slots on Full and Ultra and 58 on Light. Debris uses gravity, wind and ground contact. Dry clods can bounce once. These particles never add water or compact the soil twice.

### Maintenance notes

Ground contacts and saved relief live in `sim/earth.gd`. See `sim/rain_field.gd`, `sim/patch.gd` and `sim/outlook.gd` for water accounting. The GPU texture window is in `render_3d/earth_surface.gd`. Mist and debris are in `physics_juice/weather.gd` and `physics_juice/soil_spray.gd`.

Run `godot --headless --path . --script res://tests/footfall.gd -- --capture` from the project directory. The test uses its own save folder. The untouched rainfall reference in `tests/balance.gd` was measured again on 0.2.49 before updating the old expected totals. Both versions recorded 243,721,467 mL in, 163,627,778 mL absorbed, 35,339,591 mL exported and 44,754,098 mL standing. The residual was zero. The squash test compares the same rooted patch with and without ground cover to isolate its evaporation saving.

### What was checked on the Mac

The signed Mac export passed all 23 contact checks, nine packaged test suites in total, and an app-level save and reload across two launches with identical farm digests. A Creative shower put moisture into the soil with zero water left unaccounted for. The visual harness also checked the daylight and moon, switching quality, indoor fog, the clear planning view, climbing and fine time control.

Short scripted runs at 1440 × 900 on the M4 Pro reached the 60 fps cap in the final orchard, valley, town, overhead and wet quad samples on each preset. Earlier orchard runs dipped to about 55 fps. With the same 53 m drive, the airborne pool peaked at 58 in Light and 194 on Full and Ultra. All three recorded 464 tyre contacts. These are short automated samples on one computer. Performance on older hardware and physical controller feel remain untested.

The optics run passed 37 checks. Seven native pointer-capture checks failed identically on 0.2.49 and 0.2.50. The test window reported no operating-system focus. Manual focus testing is still open, particularly leaving a menu, returning to a walk and putting on the goggles.
