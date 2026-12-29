# MacBook playtest · Apple silicon · 8 GB

Permaculture Time 0.2.54

Download the ZIP, expand it and open **Permaculture Time.app**. Keep the extracted app in its own folder if you also have the universal version. The two versions share a farm folder on the same Mac. Farm saves stay on that computer. The download contains the game only.

The title screen should show **Settings → Graphics → Light**. Try the lane visit, a look around town and a year in Timey-wimey. Full and Ultra are still selectable. The MacBook version starts on Light again after a restart. This private playtest has a local signature and has not been notarised by Apple.

## Decision

Keep the whole valley, all characters, farm rules and save data in the 8 GB edition. Reduce graphics work first. The display can have four times as many pixels in full screen as the window, so a fixed percentage alone is a poor way to control the cost. The UI remains at display resolution.

- The Godot **MacBook** export preset sets `mac_lite`. The **Mac** preset keeps its existing defaults.
- `main.gd` selects Light before building the estate. It also uses the existing 4 ms replay budget for background forecast work. The simulated time step and crop rules are unchanged.
- `physics_juice/weather.gd` uses the square root of the target pixel count divided by the current pixel count as the linear scale, clamped to 0.25–0.76. At 2560 × 1664 this is about 0.49 on each axis, giving roughly one million 3D pixels. Recalculate on resize. Leave the HUD and pointer mapping alone.
- Light uses distance haze and shorter shadows. Multisample antialiasing, glow, screen-space ambient occlusion and volumetric fog are off. The MacBook preset uses a 2048-pixel directional shadow map at all settings.

## Reproduce and check

From the project root on macOS with Godot 4.6.2 and its Mac export templates, run `bash tools/macbook.sh "/absolute/path/to/new.zip"`. The stock template includes both architectures. The script copies the arm64 slice into a fresh staged app, signs that copy locally, checks the signature and zips the app. The staging directory is printed so the export log can be inspected.

Extract the resulting archive into an empty folder. Use the executable inside the bundle with `--resolution 2560x1664 --audio-driver Dummy --fixed-fps 30 --quit-after 740 -- --verify --capture`. Capture suppresses automatic window sizing. Confirm the launch log shows Light, scale about 0.49 and shadow size 2048. Check the timeline rollback and market round trip. Follow up with an ordinary launch to check the menu and a full-screen resize. Fixed time steps support repeatable checks and cannot establish actual frame rate.

The 0.2.54 automated release run on an M4 Pro measured roughly 1.88 GB peak process footprint at that resolution using macOS time -l. That is a short run on different hardware. Long play sessions and the actual frame rate on an 8 GB M2 still need physical playtesting.
