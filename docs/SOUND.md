# Listening to the garden

## Timber and your own recordings

Listen for the motor loading up, a creak, the break, the rush of leaves and the first heavy impact. The last twigs patter down as the music returns. Impact follows the moving branch or bole. A short branch can hit the ground long before a whole crown.

Start with the Pollarding sheet in the recording workbook beside the Playtests folder. Put your PCM WAV files in the **overrides/sfx** folder beside the app and restart. Use the names on the Takes sheet. The game rotates through available suffixes from _01.wav to _08.wav, skipping gaps. Keep each file under 8 MiB. A missing file uses the built-in effect. Try one replacement first, such as **trunk_land_01.wav**. Listen to a full cut and to one you stop partway through.

The stems are chainsaw_limb, chainsaw_cut_wood, tree_strain, limb_snap, trunk_crack, limb_rush, trunk_rush, limb_land, trunk_land and twig_settle. Older branch_creak and chainsaw_cut_wood takes also cover missing strain and limb motor takes. All ten built-in effects were synthesised for this build with audio/make_timber.py. Piano and seasonal cues dip by up to 9 dB. Dialogue and unconnected ideas in the workbook are recording plans.

A soft piano plays 26 public-domain MIDI pieces, about 68½ minutes of music. The title and pause screens show the piece and a **Next** button. Each session starts with a new shuffle. Four seconds of garden sounds separate pieces. Seasonal arrivals and your own time-pin performance take priority. Farm time never alters the pianist’s speed. See the [list of works and source editions](PARLOUR.md).

The [piano programme](../audio/parlour.gd) draws from a separate random generator, keeping playlist choices independent of farming outcomes. Only one MIDI score is decoded at a time. Five pitched samples share sixteen reusable voices. Rebuild the samples with `python3 tools/parlour_piano.py`. Run `tests/parlour.gd` and `tests/quick_mute.gd` after changing the mix.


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
