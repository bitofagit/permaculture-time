# Listening to the garden

## Choose what to hear

Open **Settings → Sound mix** from the title or pause menu. Drag a slider for music, birdsong, running water, rain, sound effects or footsteps. The volume changes as you drag and saves when you let go.

Click the speaker beside **Music** to listen to the garden on its own. Click again to bring the music back. **Mute all** silences every channel and keeps the mix. **Restore defaults** resets all six levels. These settings apply across farms on this computer.

Use **↑ ↓** to choose a channel, **← →** to adjust by five percentage points and **Space** to mute or restore that channel. **Home** sets the level to zero and **End** sets it to full. On a controller use the D-pad and the confirm button. **Esc** or Back returns to the previous screen. **M** toggles all sound in this menu. During a walk **M** opens the map.

## Timber and your own recordings

Listen for the motor loading up, a creak, the break, the rush of leaves and the first heavy impact. The last twigs patter down as the music returns. Impact follows the moving branch or bole. A short branch can hit the ground long before a whole crown.

Start with the Pollarding sheet in the recording workbook beside the Playtests folder. Put your PCM WAV files in the **overrides/sfx** folder beside the app and restart. Use the names on the Takes sheet. The game rotates through available suffixes from _01.wav to _08.wav, skipping gaps. Keep each file under 8 MiB. A missing file uses the built-in effect. Try one replacement first, such as **trunk_land_01.wav**. Listen to a full cut and to one you stop partway through.

The stems are chainsaw_limb, chainsaw_cut_wood, tree_strain, limb_snap, trunk_crack, limb_rush, trunk_rush, limb_land, trunk_land and twig_settle. Older branch_creak and chainsaw_cut_wood takes also cover missing strain and limb motor takes. All ten built-in effects were synthesised for this build with audio/make_timber.py. Piano and seasonal cues dip by up to 9 dB. Dialogue and unconnected ideas in the workbook are recording plans.

The parlour ensemble shuffles 157 public-domain scores, about 7 hours and 8 minutes of music. Listen for strings under Debussy’s *Clair de lune*, or a glint of chip sound among the faster notes. Use **Next** on the title or pause screen to change pieces. You’ll hear every piece once before the next shuffle. Four seconds of garden sounds separate pieces. The ensemble makes room for the seasons, falling timber and time-pin music. Changing farm speed leaves the music at its original tempo. See the [scores and editions](PARLOUR.md).

## Behind the scenes

The pianist reads the entire score. Low notes bring in the bass, held chords bring in the strings, and the top line passes between a soft reed and bell tones. In a few arrangements, a brief chip voice doubles quick notes. Every part follows the score's timing and pitches. The orchestrator never rolls the farm's random generator.

There are 36 reusable voices across six stereo mixer strips. Each strip has its own gain, panning and low cut. The chip strip also rolls off the top end. Busy passages ease back automatically. The music shares a small room, a compressor and a peak limiter before it reaches the master bus. Wildlife, tools and your own `garden.mid` use separate paths.

### Personal mix

To change the balance on Mac, choose **Go → Go to Folder** in Finder and enter `~/Library/Application Support/Godot/app_userdata/P4S - Mossbeck/`. Open or create **parlour-mix.cfg** as plain text. Restart after changing it. Set any channel to **-60** for silence. Set `room` between 0 and 0.38. To hear the built-in instruments only, set `local_samples=false`. Remove the settings file to restore defaults.

```ini
; Permaculture Time • personal music mix
; Values are dB. Set a part to -60 to silence it. Restart to apply.
[mix]
master_db=2.0
piano_db=-1.3
bass_db=-7.5
strings_db=-11.8
reed_db=-12.4
bells_db=-11.5
chip_db=-18.0
room=0.135
local_samples=true
```

The game can also use single notes you are licensed to play locally. Keep these in the **parlour_instruments** folder beside the mix file, outside the game and any shared archive. Use PCM WAVs shorter than 10 seconds and smaller than 1.5 MB. Name them by sound and MIDI key, for example `grand60.wav` for middle C.

| Sound | MIDI roots |
|---|---|
| grand | 36, 48, 60, 72, 84 |
| mallet | 36, 48, 60, 72 |
| thumb | 60, 72 |
| byte | 60, 72 |

Missing notes use the built-in instruments. The shared game contains no Ableton samples. The original instrument samples can be rebuilt with `python3 tools/parlour_piano.py` and `python3 tools/ensemble_tones.py`. Run `tests/parlour.gd`, `tests/ensemble.gd` and `tests/quick_mute.gd` after changing the mix. Pass `-- --capture` for isolated game tests. The ensemble test also accepts `-- --capture --stock` to check the shared bank.


Spring begins with plucked strings and a rising answer. Summer brings a broad brass swell. Autumn leaves space around the lower instruments. Winter has a short, quiet hearth theme. February brings a planting reminder without a second winter cue. The earlier backing loop and time-pin beat remain as a fallback when the piano is unavailable. The seasonal cues still play over a dip in the piano level.

The mix waits for the destination month to hold for 0.42 seconds. Dragging, rewinding and queued calculations defer the announcement. Brief transitions use real seconds even during a year forecast. Fast arrivals get a small lift. The underlying score recedes and returns around the cue. These are occasional musical events rather than a loop of constant fanfares.

To take a break, use **F9 → People → Stay a while** in the present. This selects real time and quiets the music. Press H to restore the display. Use **Mute** at the bottom left of the title screen, pause menu or Inspector’s casebook. **M** toggles sound at the title screen and in Settings. In play it opens the survey map. The master switch is saved locally in `user://sound.cfg`. Using **Unmute** leaves your current rain setting alone.

## Bring a part from Ableton

1. Use **Mods → Open local overrides folder** on the title screen. Work only with music and sounds you are entitled to use.
2. Put an exported Standard MIDI file called `garden.mid` there. A type 0 or 1 file with ticks per quarter note and its own tempo events works. The file supplies every note, velocity and timing decision.
3. Add a short, dry PCM WAV of middle C, MIDI 60, named `C4.wav`. Use note number 60 regardless of your instrument’s octave label. For optional percussion put a single hit in `drum.wav` and the drum part on MIDI channel 10.
4. Relaunch and press T on the farm. Leave the preview open. The piano recedes while your part plays. Move the files out and restart to keep the piano playing through the time pin.

The sample player has 16 voices with simple envelopes and pitches one source across the keyboard. It reads note on, note off, running status and tempo changes. It skips pedal, bend, programme and instrument changes. It accepts up to 32 tracks, 512 KiB of event data, 8,192 note and tempo events, ten minutes and 12 MiB per sample. This prototype schedules events on rendered frames, so it is unsuitable for sample-accurate synchronisation. No live Ableton connection is required.

A public-domain composition can still have protected editions, arrangements and recordings. Check the rights in every layer and every intended release territory. [UK copyright terms](https://www.gov.uk/copyright/how-long-copyright-lasts).
