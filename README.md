# Mossbeck · P4S

**Flight 1 · Follow the rain**
An offline walk in a fictional Yorkshire catchment, built in Godot 4.6.2. The farm gate opens straight onto the hill.

## The first walk

Walk through the gate, past Nell and the apple tree. Pick a patch where you expect water to pool to a depth of at least 100 mm. Aim the gold ring and press **E**. Watch the rain from the ground before trying **G**. Use your ears as well as your eyes. Where does water speed up? Where does it slow?

After the storm, the top of the results card shows the peak water depth and total infiltration at your flag. The bar underneath accounts for all rain across the hillside. Press **E** again for a fresh attempt. Try to collect the Soak, Runoff and Pool stamps. Your stamps and best depth last until you quit.

| Input | Action |
| --- | --- |
| W A S D, Shift | Walk, run or pan in the air |
| Mouse drag, arrow keys | Turn and look around |
| V, scroll wheel | Change first or third person, adjust distance |
| E | Plant the flag and call rain, or reset after a result |
| G, scroll wheel | Put on the survey goggles and zoom, or return to the farmer |
| Space, F | Pause the storm, cycle 1×, 4× and 16× |
| R, N | Replay the same flag or clear the storm to choose another spot |
| Home | Return to the gate without clearing the storm |
| H, M | Hide the interface, mute sound |
| L, F11 | Toggle lighter graphics, toggle full screen |
| Esc or J | Open or close field notes. Q quits while the notes are open |

Click the on-screen key prompts to use them. Gold lines connect places of equal height one metre apart vertically. Pale arrows show the direction water can travel. Bright blue picks out wetter areas. The centre ring samples the closest square metre.

## Run and check

Open project.godot with Godot 4.6.2 and press F6 on main.tscn or F5 on the project. The included GLBs and WAVs let you run without Blender, Python, an account, an external AI service or a network connection.

```sh
godot --headless --import
godot --headless --script res://tests/balance.gd
godot --headless --script res://tests/controls.gd
godot --headless --fixed-fps 30 -- --verify
```

The standalone app accepts the same `-- --verify` switch. It runs one compressed storm, raises the goggles, checks the peak class and water budget and then exits with a success or failure code. The Windows GUI executable and its PCK must stay together. On Windows, run `Mossbeck.exe -- --verify` from the extracted folder. Check the Godot log in the game's user data directory for CHECK PASS. A human playtest is still needed.

Use the supplied Mac and Windows release presets with matching export templates. Choose a fresh destination for each build. The Mac build is signed locally for playtesting. It has no Apple distribution certificate or notarisation. The Windows executable is unsigned.

## Try your own art and rain

Beside the app bundle or EXE, make a folder called `overrides`. Use trusted, self-contained files. Reload the game after a change.

* `apple.glb` replaces the hero apple. Mesh bounds are centred, grounded and scaled to 6.4 m. Use a small static tree with embedded materials. Its gameplay footprint stays the same.
* `rain.ogg` or `rain.wav` replaces the shower loop. Ogg Vorbis takes priority over PCM WAV.
* Each override can also live in `user://overrides`. A matching file beside the packaged game takes priority. The editor only uses the user folder. Move a file back out and relaunch to restore the default.

The licensed typefaces ship with their SIL Open Font Licences in art/. The original modelling and sound scripts live in tools/. Running those scripts overwrites the corresponding generated art or sound, so work in a separate checkout.

See [the simulation notes](docs/CONTRACTS.md) for units, assumptions and the limits of this flight.
