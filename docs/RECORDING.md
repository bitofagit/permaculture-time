# The Mossbeck recording book

## Timber and your own recordings

Listen for the motor loading up, a creak, the break, the rush of leaves and the first heavy impact. The last twigs patter down as the music returns. Impact follows the moving branch or bole. A short branch can hit the ground long before a whole crown.

Start with the Pollarding sheet in the recording workbook beside the Playtests folder. Put your PCM WAV files in the **overrides/sfx** folder beside the app and restart. Use the names on the Takes sheet. The game rotates through available suffixes from _01.wav to _08.wav, skipping gaps. Keep each file under 8 MiB. A missing file uses the built-in effect. Try one replacement first, such as **trunk_land_01.wav**. Listen to a full cut and to one you stop partway through.

The stems are chainsaw_limb, chainsaw_cut_wood, tree_strain, limb_snap, trunk_crack, limb_rush, trunk_rush, limb_land, trunk_land and twig_settle. Older branch_creak and chainsaw_cut_wood takes also cover missing strain and limb motor takes. All ten built-in effects were synthesised for this build with audio/make_timber.py. Piano and seasonal cues dip by up to 9 dB. Dialogue and unconnected ideas in the workbook are recording plans.

There are 390 cues here. The 38 marked **Connected** have a trigger in 0.2.45. **Planned** is a wish list for later. The 1541 numbered takes include alternatives. One good take per connected cue is plenty for a first pass.

## Record your footsteps

In 0.2.55 you can also replace the built-in boot sound. This is separate from the original cue checklist. Record one soft step or mouth sound per take. Trim each to 25–600 ms. Use 48 kHz, mono, 16-bit PCM WAV. Name the first file `boot_step_01.wav` and put it in `overrides/sfx` next to the app. The editor uses `user://overrides/sfx`.

Restart and try walking in **Settings → Footsteps → Soft**. Add takes through `boot_step_08.wav` for variety. The game plays them in number order, skips gaps and preserves their original pitch. Remove the files and restart to use the built-in step again. **Faint** and **Off** work with either source.

## First session at the fold

Start with the six connected handler calls, one low ewe, the single alert bark and a small paw shuffle. Add the two halves of the creaky gate. Give each call a quiet version and one that carries across a field. Leave a little air at both ends. The call that sounds like “kimbay” is **Come-bye**. We use it for a clockwise cast and **Away to me** for the other flank. [Logan Whistles command guide](https://www.thebordercollie.co.uk/pages/sheepdog-whistle-commands/1000)

**Second session** — Barrow handles, fork into straw, a tip onto the heap, a moist scoop and a cabbage settling into the tray. Finish with a scythe swish, a strimmer clipping a tuft, the hedge trimmer and the short cut through wood. Use your own recordings or foley. You can imitate the animals and tools.

## Putting your own WAVs in Mossbeck

Use 48 kHz 16-bit PCM WAV, preferably mono, under 8 MiB per file. Try `handler_come_bye_01.wav` in `overrides/sfx` beside the Mac app and relaunch. For a Godot editor run use `user://overrides/sfx`. Choose **F9 → Build → Sheep → Shepherd the flock** and switch flank. The game rotates through up to eight takes per connected stem. Keep clips short. A handler waits for a previous call to finish. Empty slots are silent. Sounds here are optional and separate from the existing farm ambience.

In the offline recording book, tick the takes as you go and **export your checklist** to keep a portable copy. Use the CSV for exact names. P1 covers core cues, P2 adds detail and P3 adds atmosphere. Optional loops are listed for later. The read-only checker runs with `python3 check_takes.py overrides/sfx` from the playtest folder. It checks filenames, levels and duplicates without playing audio.

## Connected

### Shepherd

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `handler_away_to_me_01.wav` | 4 | 2 | 1 | “Away to me!” Anticlockwise. One long call, one clipped |
| `handler_come_bye_01.wav` | 4 | 2 | 1 | “Come-bye!” Clockwise. Warm, then projected across the fold |
| `handler_lie_down_01.wav` | 4 | 2 | 1 | “Lie down.” Quiet authority, leave a breath afterwards |
| `handler_steady_01.wav` | 3 | 1 | 1 | “Steady.” Let the second syllable settle |
| `handler_thatll_do_01.wav` | 4 | 2 | 1 | “That’ll do.” Soft praise after the last one crosses |
| `handler_walk_on_01.wav` | 4 | 2 | 1 | “Walk on.” Gentle release from the crouch |

### Dog

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `collie_crouch_shift_01.wav` | 3 | 3 | 1 | low body settle with paw scrape and cloth rustle |
| `collie_isolated_bark_alert_01.wav` | 4 | 2 | 1 | single dry bark then silence keep space |

### Sheep

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `ewe_bleat_low_01.wav` | 5 | 2 | 1 | distinctive low individual bleat close |

### Cattle

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `cow_low_close_01.wav` | 4 | 3 | 1 | close low moo with breath after |

### Compost

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `compost_shovel_in_01.wav` | 6 | 2 | 1 | Shovel dumps kitchen scraps into compost close |

### Donkeys

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `donkey_bray_close_01.wav` | 4 | 4 | 1 | full bray close with breath recovery |

### Ducks

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `duck_quack_close_01.wav` | 5 | 2 | 1 | close quack isolated with water air |

### Geese

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `goose_honk_close_01.wav` | 4 | 2 | 1 | close honk isolated with open air |

### Goat

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `goat_bleat_nasal_01.wav` | 5 | 2 | 1 | nasal individual bleat close and dry |

### Harvest

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `basket_set_down_01.wav` | 4 | 1 | 1 | Full wicker basket set on table close |
| `cabbage_cut_01.wav` | 4 | 1 | 2 | Knife cuts cabbage stem close |

### Hens

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `hen_cluck_close_01.wav` | 5 | 2 | 1 | close cluck isolated in coop air |

### Horses

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `horse_snort_rest_01.wav` | 4 | 2 | 2 | soft snort while standing still |

### Motor

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `chainsaw_cut_wood_01.wav` | 4 | 4 | 1 | Chainsaw bites into dry log close |
| `hedge_trimmer_cut_01.wav` | 4 | 3 | 1 | Trimmer blades cut leafy hedge close |
| `strimmer_cut_grass_01.wav` | 4 | 3 | 1 | Strimmer line cuts long grass close |

### Peacock

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `peacock_call_close_01.wav` | 3 | 4 | 1 | close peacock call then silence |

### Pigs

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `pig_grunt_close_01.wav` | 5 | 2 | 1 | close short grunt with snout breath |

### Pitchfork

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `fork_stab_compost_01.wav` | 6 | 1 | 1 | Fork tines stab wet compost heap close |
| `fork_stab_hay_01.wav` | 6 | 1 | 1 | Pitchfork tines stab dry hay bale close |
| `fork_turn_compost_01.wav` | 6 | 2 | 1 | Fork turns wet compost with squelch close |

### Vegetation

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `scythe_swing_01.wav` | 6 | 2 | 1 | Scythe blade sweeps through long grass close |

### Wheelbarrow

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `barrow_handle_lift_01.wav` | 4 | 2 | 1 | Hands lift tinny barrow handles close |
| `barrow_set_down_01.wav` | 4 | 1 | 1 | Empty barrow legs drop onto stone close |
| `barrow_tip_dump_01.wav` | 4 | 2 | 1 | Barrow tips and dumps wet soil close |
| `barrow_load_thud_01.wav` | 4 | 1 | 2 | Heavy sack dropped into metal barrow close |

### Wood

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `gate_creak_close_01.wav` | 4 | 2 | 1 | Wooden gate swings shut and latches close |
| `gate_creak_open_01.wav` | 4 | 3 | 1 | Wooden farm gate creaks open close |

### Cutting tools in the shed

Axe, loppers, secateurs and sickle use these four filenames in order. The axe plays once at the end of a successful cut.

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `axe_chop_log_01.wav` | 6 | 2 | 1 | Axe bites dry firewood log close |
| `shears_cut_01.wav` | 6 | 1 | 2 | Hand shears cut thin hedge twigs close |
| `secateurs_snip_01.wav` | 6 | 1 | 1 | Secateurs snip green stem close |
| `wheat_cut_hand_01.wav` | 6 | 2 | 2 | Hand sickle cuts dry wheat close |

## Planned

### Shepherd

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `handler_easy_lass_01.wav` | 3 | 2 | 2 | “Easy, lass.” Low, patient cattle reassurance |
| `handler_gate_01.wav` | 2 | 2 | 2 | “Mind the gate!” Project to a distant helper |
| `handler_get_out_01.wav` | 3 | 2 | 2 | “Get out!” Give the flock some space |
| `handler_good_dog_01.wav` | 4 | 2 | 2 | “Good dog.” Smile, close and after a long run |
| `handler_here_01.wav` | 3 | 1 | 2 | “Here!” Calling Bracken to heel |
| `handler_look_back_01.wav` | 3 | 2 | 2 | “Look back!” A stray ewe over the shoulder |
| `handler_stand_01.wav` | 3 | 1 | 2 | “Stand.” A still voice, no urgency |
| `handler_whistle_attention_01.wav` | 3 | 1 | 2 | One short attention whistle, clean tail |
| `handler_whistle_recall_01.wav` | 3 | 2 | 2 | Familiar recall whistle, one near, one far |
| `handler_breath_run_01.wav` | 4 | 3 | 3 | Catch breath after crossing a field, no words |

### Dog

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `collie_pant_rest_01.wav` | 5 | 8 | 1 | close relaxed pant after work no bark |
| `collie_trot_gait_yard_01.wav` | 4 | 5 | 1 | medium distance rhythmic pad hits on packed dirt |
| `collie_walk_gait_grass_01.wav` | 4 | 6 | 1 | close mic dry footsteps with light collar jingle |
| `collie_arrival_yard_01.wav` | 3 | 5 | 2 | approach gait then stop and pant |
| `collie_bark_pair_01.wav` | 4 | 2 | 2 | Two close barks, excitement then listening |
| `collie_isolated_bark_far_01.wav` | 3 | 2 | 2 | distant single bark with yard air |
| `collie_lie_down_01.wav` | 3 | 3 | 2 | weight drop then quiet settle on straw |
| `collie_pant_hot_01.wav` | 4 | 6 | 2 | heavier open mouth pant near shade |
| `collie_run_gait_path_01.wav` | 3 | 4 | 2 | farther pass with faster stride and breath |
| `collie_shake_coat_01.wav` | 3 | 2 | 2 | full body shake with fur and collar |
| `collie_bark_play_01.wav` | 4 | 2 | 3 | High bright invitation in the yard |
| `collie_sniff_ground_01.wav` | 4 | 4 | 3 | close nose work on soil and grass |
| `collie_whine_wait_01.wav` | 3 | 2 | 3 | Quiet impatient whine at a closed gate |

### Sheep

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `ewe_bleat_high_01.wav` | 5 | 2 | 1 | brighter individual bleat with short tail |
| `flock_walla_distant_01.wav` | 4 | 12 | 1 | wide stereo distant flock murmur keep low |
| `lamb_bleat_thin_01.wav` | 4 | 2 | 1 | thin lamb bleat isolated in open air |
| `sheep_graze_close_01.wav` | 4 | 8 | 1 | close nibble and tear of short grass |
| `ewe_answer_lamb_01.wav` | 4 | 3 | 2 | Muffled response, some low breaths between calls |
| `flock_turn_wool_01.wav` | 4 | 3 | 2 | Wool and soft hooves bunching through a gate |
| `flock_walla_mid_01.wav` | 3 | 10 | 2 | mid field flock walla with light wind |
| `lamb_lost_contact_01.wav` | 3 | 2 | 2 | Short questioning baa, leave room for answer |
| `ram_bleat_deep_01.wav` | 3 | 3 | 2 | deep individual bleat with chest resonance |
| `sheep_arrival_pen_01.wav` | 3 | 6 | 2 | hooves and soft bleats entering yard |
| `sheep_escape_scatter_01.wav` | 3 | 4 | 2 | sudden flock scatter then settling hooves |
| `sheep_graze_flock_01.wav` | 3 | 10 | 2 | group grazing texture across pasture |
| `sheep_hoof_walk_01.wav` | 4 | 5 | 2 | small hoof steps on dry soil |
| `sheep_relief_after_scatter_01.wav` | 3 | 6 | 2 | flock settles with relieved bleats and grazing |
| `sheep_rest_ruminate_01.wav` | 3 | 9 | 3 | quiet chewing and occasional shift |

### Ambience

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `autumn_moor_loop_01.wav` | 3 | 15 | 1 | Autumn moor wind and dry leaves wide |
| `spring_moor_loop_01.wav` | 3 | 15 | 1 | Spring moor wind and new grass wide |
| `summer_farm_loop_01.wav` | 3 | 15 | 1 | Summer farm breeze and insects wide |
| `winter_moor_loop_01.wav` | 3 | 15 | 1 | Winter moor wind and sparse quiet wide |
| `dawn_farm_loop_01.wav` | 3 | 12 | 2 | Dawn farmyard quiet air loop wide |
| `dusk_moor_loop_01.wav` | 3 | 12 | 2 | Dusk moor still air loop wide |

### Bees

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `bee_buzz_close_01.wav` | 4 | 4 | 1 | close single bee buzz pass |
| `bee_buzz_hive_01.wav` | 4 | 8 | 1 | hive entrance buzz texture close |
| `bee_arrival_hive_01.wav` | 3 | 5 | 2 | returning buzz thickening at hive |
| `bee_buzz_blossom_01.wav` | 3 | 6 | 2 | foraging buzz among open blossoms |
| `bee_dusk_quiet_01.wav` | 3 | 8 | 3 | buzz thinning as light falls |

### Boots

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `boot_step_dirt_dry_01.wav` | 8 | 1 | 1 | Dull boot on packed dry earth track close |
| `boot_step_dirt_wet_01.wav` | 8 | 1 | 1 | Heavy boot on rain soaked clay path close |
| `boot_step_dry_grass_01.wav` | 8 | 1 | 1 | Crisp boot through dry summer pasture close |
| `boot_step_gravel_01.wav` | 8 | 1 | 1 | Boot scuffs loose farm track gravel close |
| `boot_step_mud_deep_01.wav` | 8 | 1 | 1 | Slow boot sinks into thick farmyard mud close |
| `boot_step_mud_shallow_01.wav` | 8 | 1 | 1 | Light step through thin puddled mud mid |
| `boot_step_mud_squelch_01.wav` | 8 | 1 | 1 | Wet boot pulls free from sticky mud close |
| `boot_step_puddle_01.wav` | 6 | 1 | 1 | Boot splashes shallow rain puddle close |
| `boot_step_snow_fresh_01.wav` | 8 | 1 | 1 | Soft boot compresses fresh powder snow close |
| `boot_step_stone_path_01.wav` | 8 | 1 | 1 | Hard boot on uneven dry stone path close |
| `boot_step_straw_01.wav` | 8 | 1 | 1 | Boot rustles dry straw in farmyard close |
| `boot_step_wet_grass_01.wav` | 8 | 1 | 1 | Soft boot on damp meadow grass close |
| `boot_step_wood_plank_01.wav` | 8 | 1 | 1 | Boot on hollow barn floorboards close |
| `boot_scuff_stone_01.wav` | 4 | 1 | 2 | Boot toe scuffs dry stone step close |
| `boot_step_bracken_01.wav` | 6 | 1 | 2 | Boot crushes dry moorland bracken close |
| `boot_step_cobble_01.wav` | 8 | 1 | 2 | Firm boot on wet market cobbles close |
| `boot_step_hay_01.wav` | 6 | 1 | 2 | Boot through loose dry hay loft close |
| `boot_step_heather_01.wav` | 6 | 1 | 2 | Boot brushes springy moor heather close |
| `boot_step_ice_01.wav` | 6 | 1 | 2 | Careful boot on slick yard ice close |
| `boot_step_leaf_litter_01.wav` | 8 | 1 | 2 | Boot through dry autumn leaf litter close |
| `boot_step_long_grass_01.wav` | 6 | 1 | 2 | Boot parts tall uncut grass with rustle close |
| `boot_step_snow_crust_01.wav` | 8 | 1 | 2 | Boot cracks thin frozen snow crust close |
| `boot_step_wood_wet_01.wav` | 6 | 1 | 2 | Damp boot on wet wooden porch boards close |
| `boot_turn_mud_01.wav` | 4 | 1 | 2 | Boot pivots in thick mud with squelch close |
| `boot_land_hay_01.wav` | 4 | 1 | 3 | Soft jump landing onto loose hay close |
| `boot_run_gravel_01.wav` | 6 | 1 | 3 | Quick light run on farm gravel mid |

### Cart

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `cart_load_crate_01.wav` | 4 | 2 | 1 | Wooden crate set onto cart bed close |
| `cart_wheel_cobble_loop_01.wav` | 3 | 8 | 1 | Wooden cart wheel rolls on cobbles mid |
| `cart_wheel_dirt_loop_01.wav` | 3 | 8 | 1 | Cart wheel rolls packed dirt track mid |
| `cart_brake_wood_01.wav` | 4 | 2 | 2 | Wooden cart brake lever pulled close |
| `cart_wheel_mud_loop_01.wav` | 3 | 8 | 2 | Cart wheel rolls through muddy lane mid |

### Cats

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `cat_arrival_barn_01.wav` | 3 | 5 | 2 | approach then settle on straw |
| `cat_meow_soft_01.wav` | 4 | 2 | 2 | soft meow isolated keep space |
| `cat_purr_close_01.wav` | 3 | 8 | 2 | close purr while resting nearby |
| `cat_groom_lick_01.wav` | 3 | 6 | 3 | close grooming lick texture dry |
| `cat_rest_sun_01.wav` | 3 | 9 | 3 | quiet breath in warm spot |
| `cat_walk_silent_01.wav` | 3 | 4 | 3 | near silent pad steps on boards |

### Cattle

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `cattle_graze_close_01.wav` | 4 | 9 | 1 | close grass tear and wet chew |
| `cattle_arrival_gate_01.wav` | 3 | 7 | 2 | heavy hooves arriving at yard |
| `cattle_drink_trough_01.wav` | 3 | 5 | 2 | muzzle in water with drips |
| `cattle_escape_trot_01.wav` | 3 | 5 | 2 | sudden trot away then slow |
| `cattle_graze_herd_01.wav` | 3 | 12 | 2 | herd grazing texture with occasional low |
| `cattle_relief_drink_01.wav` | 3 | 5 | 2 | after run herd drinks with slow breath |
| `cattle_walk_mud_01.wav` | 4 | 6 | 2 | slow hoof suction in soft mud |
| `cattle_walla_field_01.wav` | 3 | 12 | 2 | distant herd walla under open sky |
| `cow_low_distant_01.wav` | 3 | 4 | 2 | distant low across meadow air |
| `cattle_rest_ruminate_01.wav` | 3 | 10 | 3 | quiet rumination and tail swish |

### Clothes

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `coat_on_01.wav` | 4 | 2 | 1 | Heavy coat put on with cloth rustle close |
| `jacket_rustle_01.wav` | 6 | 1 | 1 | Waxed jacket rustle as arms move close |
| `boot_lace_01.wav` | 4 | 2 | 2 | Boot lace pulled tight close |
| `glove_pull_01.wav` | 4 | 1 | 2 | Work glove pulled onto hand close |
| `scarf_wrap_01.wav` | 4 | 2 | 2 | Wool scarf wrapped around neck close |
| `pocket_search_01.wav` | 4 | 1 | 3 | Hand searches coat pocket close |

### Compost

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `compost_lid_close_01.wav` | 4 | 1 | 1 | Compost lid drops onto wooden bin close |
| `compost_lid_open_01.wav` | 4 | 2 | 1 | Wooden compost bin lid lifts close |
| `compost_heap_settle_01.wav` | 4 | 3 | 2 | Compost heap settles with wet rustle close |
| `fork_spread_01.wav` | 4 | 2 | 2 | Loose clods landing over dry then wet ground |
| `heap_fork_pull_01.wav` | 4 | 2 | 2 | Damp straw peeling away from a compact mat |

### Crops

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `wheat_rustle_loop_01.wav` | 3 | 8 | 1 | Dry wheat field rustle loop mid |
| `barley_rustle_01.wav` | 4 | 3 | 2 | Barley heads brush in light wind close |
| `corn_husk_peel_01.wav` | 4 | 2 | 3 | Corn husk peeled by hand close |

### Donkeys

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `donkey_graze_close_01.wav` | 3 | 8 | 1 | close nibble on dry grass |
| `donkey_arrival_yard_01.wav` | 3 | 5 | 2 | arrival steps then quiet stand |
| `donkey_bray_distant_01.wav` | 3 | 5 | 2 | distant bray across farm air |
| `donkey_escape_trot_01.wav` | 3 | 4 | 2 | short trot away then stop |
| `donkey_walk_gait_01.wav` | 3 | 6 | 2 | smaller hoof walk on dirt path |
| `donkey_rest_shade_01.wav` | 3 | 8 | 3 | soft breath and occasional stamp |

### Ducks

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `duck_wading_shallow_01.wav` | 4 | 6 | 1 | feet and body wading in shallows |
| `duck_wings_flap_01.wav` | 4 | 3 | 1 | wet wing flap then settle |
| `duck_arrival_water_01.wav` | 3 | 5 | 2 | splash arrival into pond edge |
| `duck_dabble_feed_01.wav` | 4 | 5 | 2 | bill dabble and water drip |
| `duck_escape_takeoff_01.wav` | 3 | 3 | 2 | running takeoff splash then wings |
| `duck_walla_pond_01.wav` | 3 | 10 | 2 | pond walla of mixed duck voices |
| `duck_rest_bank_01.wav` | 3 | 8 | 3 | quiet preen and soft murmur |

### Eat

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `apple_crunch_01.wav` | 6 | 1 | 1 | Close apple bite with juicy crunch |
| `bread_tear_01.wav` | 4 | 1 | 2 | Fresh loaf torn by hand close |
| `carrot_bite_01.wav` | 4 | 1 | 2 | Close raw carrot bite crisp |
| `cheese_cut_01.wav` | 4 | 1 | 3 | Knife cuts firm farm cheese close |
| `soup_sip_01.wav` | 4 | 1 | 3 | Quiet sip from warm bowl close |

### Electricity

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `switch_light_off_01.wav` | 4 | 1 | 1 | Bakelite light switch clicked off close |
| `switch_light_on_01.wav` | 4 | 1 | 1 | Bakelite light switch clicked on close |
| `bulb_hum_loop_01.wav` | 3 | 8 | 2 | Old bulb and fitting hum loop close |
| `fuse_box_open_01.wav` | 4 | 1 | 2 | Metal fuse box door opened close |
| `generator_loop_01.wav` | 3 | 10 | 2 | Small farm generator hum loop mid |
| `generator_start_01.wav` | 3 | 3 | 2 | Farm generator catches then settles mid |
| `generator_stop_01.wav` | 3 | 2 | 2 | Farm generator winds down mid |
| `plug_insert_01.wav` | 4 | 1 | 2 | Plug pushed into wall socket close |
| `plug_remove_01.wav` | 4 | 1 | 2 | Plug pulled from wall socket close |
| `fence_tick_loop_01.wav` | 3 | 8 | 3 | Fence energiser tick loop mid |

### Geese

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `goose_wading_01.wav` | 4 | 6 | 1 | heavy wading steps in shallows |
| `goose_wings_flap_01.wav` | 3 | 3 | 1 | broad wing flap and water spray |
| `geese_walla_pond_01.wav` | 3 | 10 | 2 | distant geese walla on water |
| `goose_arrival_water_01.wav` | 3 | 5 | 2 | splash arrival and settle on water |
| `goose_escape_takeoff_01.wav` | 3 | 4 | 2 | running takeoff with heavy wingbeats |
| `goose_rest_bank_01.wav` | 3 | 8 | 3 | quiet rest with occasional murmur |

### Goat

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `goat_graze_browse_01.wav` | 4 | 8 | 1 | leaf strip and chew on hedge browse |
| `goat_arrival_yard_01.wav` | 3 | 5 | 2 | small herd arrival with mixed bleats |
| `goat_bleat_kid_01.wav` | 4 | 2 | 2 | high kid bleat with open air |
| `goat_escape_leap_01.wav` | 3 | 3 | 2 | quick leap and landing then pause |
| `goat_hoof_climb_01.wav` | 3 | 4 | 2 | light hooves on stone and wood |
| `goat_walla_pen_01.wav` | 3 | 10 | 2 | pen walla of mixed goat voices |
| `goat_rest_chew_01.wav` | 3 | 8 | 3 | slow cud chew in shade |

### Harvest

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `apple_drop_basket_01.wav` | 6 | 1 | 1 | Apple drops into wicker basket close |
| `apple_pick_01.wav` | 6 | 1 | 1 | Apple twists free from branch close |
| `carrot_pull_01.wav` | 6 | 1 | 1 | Carrot pulled from loose earth close |
| `potato_pull_01.wav` | 6 | 2 | 1 | Potato plant pulled from damp soil close |
| `berry_pick_01.wav` | 6 | 1 | 2 | Fingers pick ripe berries close |
| `egg_collect_01.wav` | 4 | 1 | 2 | Egg lifted from straw nest close |
| `sack_fill_grain_01.wav` | 4 | 3 | 2 | Grain poured into cloth sack close |

### Hens

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `hen_scratch_litter_01.wav` | 4 | 6 | 1 | scratch and peck in dry litter |
| `hen_arrival_run_01.wav` | 3 | 5 | 2 | feet arrival into run with clucks |
| `hen_escape_flutter_01.wav` | 3 | 3 | 2 | sudden flutter then quiet landing |
| `hen_walla_yard_01.wav` | 3 | 10 | 2 | yard walla of mixed hen voices |
| `hen_wings_flap_01.wav` | 3 | 2 | 2 | short wing flap on perch |
| `hen_dust_bath_01.wav` | 3 | 6 | 3 | body shuffle in dry dust |
| `hen_rest_roost_01.wav` | 3 | 9 | 3 | soft roost murmur at dusk |

### Horses

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `horse_graze_close_01.wav` | 4 | 8 | 1 | close tear and chew of pasture grass |
| `horse_walk_gait_01.wav` | 4 | 6 | 1 | steady walk hoofbeats on packed yard |
| `horse_arrival_stable_01.wav` | 3 | 6 | 2 | hooves arriving then halt and blow |
| `horse_drink_bucket_01.wav` | 3 | 5 | 2 | lips in water with drips |
| `horse_escape_canter_01.wav` | 3 | 5 | 2 | canter away fading into field |
| `horse_trot_gait_01.wav` | 4 | 5 | 2 | trot cadence with light snort |
| `horse_rest_stall_01.wav` | 3 | 9 | 3 | quiet stall shift and straw |
| `horse_shake_mane_01.wav` | 3 | 2 | 3 | head shake with mane and halter |

### Household

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `fire_crackle_loop_01.wav` | 3 | 10 | 1 | Cottage hearth fire crackle loop close |
| `kettle_pour_01.wav` | 4 | 2 | 1 | Kettle pours hot water into mug close |
| `mug_set_table_01.wav` | 4 | 1 | 1 | Mug set on wooden kitchen table close |
| `chair_scrape_01.wav` | 4 | 1 | 2 | Wooden chair scraped on stone floor close |
| `curtain_draw_01.wav` | 4 | 2 | 2 | Cloth curtain drawn on rail close |
| `match_strike_01.wav` | 4 | 1 | 2 | Match struck and flame catches close |

### Insects

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `cricket_dusk_field_01.wav` | 4 | 12 | 1 | cricket chorus rising at dusk |
| `insect_dawn_thin_01.wav` | 3 | 10 | 1 | dawn insect bed thinning as birds rise |
| `cricket_night_close_01.wav` | 3 | 8 | 2 | close cricket chirp with space |
| `fly_buzz_barn_01.wav` | 4 | 3 | 2 | housefly buzz near open door |
| `grasshopper_day_01.wav` | 3 | 4 | 2 | dry grasshopper rasp in sun |
| `beetle_rustle_leaf_01.wav` | 3 | 3 | 3 | small beetle in dry leaves |
| `midge_evening_air_01.wav` | 3 | 6 | 3 | fine evening midge haze texture |

### Joinery

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `peg_mallet_01.wav` | 4 | 1 | 2 | Mallet seats wooden peg joint close |
| `chisel_wood_01.wav` | 4 | 2 | 3 | Chisel cuts mortise in dry oak close |
| `plane_wood_01.wav` | 4 | 3 | 3 | Hand plane shaves pine board close |

### Leaves

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `leaf_fall_single_01.wav` | 6 | 2 | 2 | Single dry leaf lands on path close |
| `leaf_pile_kick_01.wav` | 4 | 2 | 2 | Boot kicks dry leaf pile close |

### Market

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `crate_stack_01.wav` | 4 | 1 | 2 | Wooden produce crate stacked close |
| `sack_drop_stall_01.wav` | 4 | 1 | 2 | Grain sack dropped on stall boards close |
| `awning_flap_01.wav` | 4 | 2 | 3 | Canvas market awning flaps in breeze mid |
| `coin_wood_counter_01.wav` | 4 | 1 | 3 | Coins set on wooden market counter close |

### Mice

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `mouse_escape_dart_01.wav` | 3 | 2 | 2 | sudden dart then complete silence |
| `mouse_rustle_straw_01.wav` | 4 | 4 | 2 | tiny straw rustle in barn corner |
| `mouse_scurry_boards_01.wav` | 4 | 3 | 2 | quick scurry across dry floorboards |
| `mouse_nibble_grain_01.wav` | 3 | 5 | 3 | close nibble on dry grain |
| `mouse_rest_nest_01.wav` | 3 | 6 | 3 | faint nest movement at night |

### Motor

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `chainsaw_loop_01.wav` | 3 | 10 | 1 | Chainsaw idle motor loop close |
| `chainsaw_start_01.wav` | 4 | 3 | 1 | Chainsaw catches then settles to idle close |
| `chainsaw_stop_01.wav` | 4 | 2 | 1 | Chainsaw motor dies and blade slows close |
| `hedge_trimmer_loop_01.wav` | 3 | 10 | 1 | Hedge trimmer blades chatter loop close |
| `hedge_trimmer_start_01.wav` | 4 | 3 | 1 | Hedge trimmer blades start up close |
| `hedge_trimmer_stop_01.wav` | 4 | 2 | 1 | Hedge trimmer blades slow and stop close |
| `strimmer_loop_01.wav` | 3 | 10 | 1 | Strimmer motor and line whir close |
| `strimmer_start_01.wav` | 4 | 3 | 1 | Strimmer motor catches and rises close |
| `strimmer_stop_01.wav` | 4 | 2 | 1 | Strimmer motor dies and line slows close |

### Owls

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `owl_dusk_arrival_01.wav` | 3 | 6 | 1 | crepuscular first call as light drops |
| `owl_hoot_close_01.wav` | 3 | 3 | 1 | close owl hoot then long silence |
| `owl_hoot_distant_01.wav` | 3 | 4 | 2 | distant hoot across dark fields |
| `owl_wings_silent_01.wav` | 3 | 3 | 2 | soft wingbeats passing overhead faint |
| `owl_rest_perch_01.wav` | 3 | 8 | 3 | quiet perch shift in barn loft |

### Peacock

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `peacock_call_distant_01.wav` | 3 | 5 | 2 | distant call across garden air |
| `peacock_walk_display_01.wav` | 3 | 6 | 2 | slow walk with train drag |
| `peacock_wings_rustle_01.wav` | 3 | 3 | 2 | train and wing rustle on gravel |
| `peacock_rest_perch_01.wav` | 3 | 8 | 3 | quiet perch shift at dusk |

### Pigs

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `pig_graze_root_01.wav` | 4 | 7 | 1 | snout rooting in soft soil |
| `pig_arrival_pen_01.wav` | 3 | 5 | 2 | trot arrival and settle in straw |
| `pig_eat_slop_01.wav` | 3 | 6 | 2 | wet feeding sounds keep animal only |
| `pig_escape_squeal_01.wav` | 3 | 3 | 2 | brief alarm then retreat no scream stack |
| `pig_grunt_walla_01.wav` | 3 | 8 | 2 | pen walla of mixed grunts |
| `pig_wallow_mud_01.wav` | 3 | 6 | 2 | body roll and mud squelch |
| `pig_relief_wallow_01.wav` | 3 | 6 | 3 | settled wallow after brief alarm |
| `pig_rest_straw_01.wav` | 3 | 8 | 3 | straw rustle and sleepy grunts |

### Pitchfork

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `fork_lift_hay_01.wav` | 6 | 2 | 1 | Fork lifts and tosses loose hay close |
| `fork_drop_metal_01.wav` | 4 | 1 | 2 | Pitchfork dropped on stone with clang close |
| `fork_scrape_floor_01.wav` | 4 | 2 | 2 | Fork tines scrape dry barn floor close |

### Pondlife

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `dawn_pond_quiet_01.wav` | 3 | 10 | 1 | dawn pond bed before birds fully rise |
| `frog_croak_dusk_01.wav` | 4 | 6 | 1 | dusk frog croak from pond edge |
| `dragonfly_wing_buzz_01.wav` | 3 | 3 | 2 | dragonfly wing buzz over water |
| `fish_rise_plop_01.wav` | 4 | 2 | 2 | single rise plop then rings |
| `frog_chorus_night_01.wav` | 3 | 12 | 2 | night frog chorus across water |
| `pond_wading_margin_01.wav` | 3 | 5 | 2 | light wading along muddy margin |
| `reed_rustle_wind_01.wav` | 3 | 7 | 3 | reeds moving at water margin |
| `water_ripple_rest_01.wav` | 3 | 8 | 3 | gentle pond surface at rest |

### Props

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `book_close_01.wav` | 4 | 1 | 1 | Book closed with soft thud close |
| `book_open_01.wav` | 4 | 1 | 1 | Hardcover farm book opened close |
| `book_page_turn_01.wav` | 6 | 1 | 1 | Single book page turned close |
| `brass_buckle_click_01.wav` | 4 | 1 | 1 | Brass buckle clicked shut close |
| `button_fasten_01.wav` | 6 | 1 | 1 | Coat button pushed through hole close |
| `goggles_on_01.wav` | 4 | 1 | 1 | Brass goggles placed on face close |
| `book_set_shelf_01.wav` | 4 | 1 | 2 | Book slid onto wooden shelf close |
| `button_tin_rattle_01.wav` | 4 | 1 | 2 | Tin of buttons shaken close |
| `goggles_set_down_01.wav` | 4 | 1 | 2 | Brass goggles set on wooden bench close |
| `goggles_strap_01.wav` | 4 | 1 | 2 | Goggle strap pulled and seated close |
| `goggles_focus_01.wav` | 4 | 1 | 3 | Brass focus ring turns and catches |
| `journal_pencil_01.wav` | 4 | 2 | 3 | Thick pencil scratches on rough paper |
| `owl_lens_01.wav` | 3 | 1 | 3 | Two little lens caps nudging together |
| `time_pin_01.wav` | 3 | 1 | 3 | Tiny clockwork detent with a felt stop |

### Rabbits

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `rabbit_graze_nibble_01.wav` | 4 | 6 | 1 | close nibble on clover patch |
| `rabbit_arrival_run_01.wav` | 3 | 4 | 2 | hops arriving into the run |
| `rabbit_escape_bolt_01.wav` | 3 | 2 | 2 | sudden bolt through long grass |
| `rabbit_hop_close_01.wav` | 4 | 3 | 2 | soft hop landings on soil |
| `rabbit_thump_alert_01.wav` | 3 | 1 | 2 | single hind thump then freeze |
| `rabbit_rest_hutch_01.wav` | 3 | 8 | 3 | quiet rest with nose twitch rustle |

### Smallbirds

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `dawn_chorus_open_01.wav` | 4 | 14 | 1 | dawn chorus rising over hedges |
| `dusk_chorus_fade_01.wav` | 4 | 12 | 1 | crepuscular chorus thinning into dusk |
| `finch_song_hedge_01.wav` | 4 | 6 | 2 | hedge song with space between phrases |
| `smallbird_wings_flush_01.wav` | 3 | 2 | 2 | tiny wing flush from bush |
| `sparrow_chirp_close_01.wav` | 5 | 2 | 2 | close sparrow chirp isolated dry |
| `wren_burst_close_01.wav` | 3 | 3 | 2 | short wren burst then quiet |
| `bird_rest_roost_01.wav` | 3 | 8 | 3 | soft roost chatter at last light |
| `swallow_pass_air_01.wav` | 3 | 4 | 3 | swift aerial pass overhead faint |

### Stock

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `alpaca_hum_01.wav` | 3 | 3 | 3 | Small nasal hum, quiet field |
| `buffalo_wallow_01.wav` | 3 | 5 | 3 | Mud displacement and water running off |
| `camel_breath_01.wav` | 3 | 3 | 3 | Heavy breath near the shelter |
| `guinea_fowl_chatter_01.wav` | 3 | 4 | 3 | Small group calling near a run |
| `llama_call_01.wav` | 3 | 2 | 3 | Short individual call at the shelter |
| `pigeon_coo_01.wav` | 3 | 4 | 3 | Soft coos ringing in the loft |
| `quail_chirp_01.wav` | 3 | 2 | 3 | One small close call, bedding beneath |
| `turkey_gobble_01.wav` | 3 | 3 | 3 | Single distant bird with space around it |
| `yak_grunt_01.wav` | 3 | 2 | 3 | Single low grunt, distant field |

### Tack

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `harness_buckle_01.wav` | 4 | 1 | 1 | Leather harness buckle fastened close |
| `reins_take_01.wav` | 4 | 1 | 1 | Leather reins gathered in hand close |
| `bridle_bit_01.wav` | 4 | 1 | 2 | Bridle bit and leather handled close |
| `harness_jingle_01.wav` | 4 | 2 | 2 | Harness leather and brass shift close |
| `saddle_set_01.wav` | 4 | 2 | 2 | Saddle set onto wool blanket close |

### Tools

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `axe_split_log_01.wav` | 4 | 2 | 1 | Axe splits seasoned log with crack close |
| `bucket_set_down_01.wav` | 4 | 1 | 1 | Metal bucket set on stone floor close |
| `hammer_wood_01.wav` | 6 | 1 | 1 | Hammer strikes nail into soft pine close |
| `hoe_chop_soil_01.wav` | 6 | 1 | 1 | Hoe blade chops dry bed soil close |
| `spade_dig_soil_01.wav` | 6 | 2 | 1 | Spade blade cuts damp garden soil close |
| `spade_lift_soil_01.wav` | 6 | 2 | 1 | Loaded spade lifts then dumps wet earth close |
| `bucket_lift_full_01.wav` | 4 | 1 | 2 | Full water bucket lifts with handle clink close |
| `ladder_set_wood_01.wav` | 4 | 2 | 2 | Wooden ladder feet set on boards close |
| `mallet_stake_01.wav` | 4 | 1 | 2 | Wooden mallet drives garden stake close |
| `rake_gravel_01.wav` | 6 | 2 | 2 | Metal rake drags farm gravel close |
| `rake_leaves_01.wav` | 6 | 2 | 2 | Garden rake gathers dry leaves close |
| `saw_hand_wood_01.wav` | 4 | 3 | 2 | Hand saw cuts dry timber close |
| `spade_scrape_stone_01.wav` | 4 | 2 | 2 | Spade edge scrapes buried stone close |
| `tool_hang_hook_01.wav` | 4 | 1 | 2 | Tool hangs on iron barn hook close |
| `trowel_soil_01.wav` | 4 | 1 | 2 | Small trowel scoops potting soil close |
| `tool_drop_wood_01.wav` | 4 | 1 | 3 | Wooden handled tool drops on boards close |
| `whetstone_blade_01.wav` | 4 | 3 | 3 | Blade drawn along wet whetstone close |

### Trees

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `leaf_rustle_oak_loop_01.wav` | 3 | 8 | 1 | Oak canopy leaf rustle loop mid |
| `branch_creak_01.wav` | 4 | 2 | 2 | Tree branch creaks in wind mid |

### Vegetation

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `balsam_cut_hand_01.wav` | 6 | 2 | 1 | Blade cuts wet balsam stems close |
| `bracken_cut_hand_01.wav` | 6 | 2 | 1 | Hand blade cuts dry bracken stems close |
| `bramble_cut_hand_01.wav` | 6 | 2 | 1 | Blade cuts thorny bramble canes close |
| `scythe_whet_01.wav` | 4 | 2 | 2 | Whetstone strokes scythe blade close |
| `scythe_lay_down_01.wav` | 4 | 1 | 3 | Scythe laid gently on dry grass close |

### Water

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `stream_flow_loop_01.wav` | 3 | 10 | 1 | Small moor stream flow loop mid |
| `tap_close_01.wav` | 4 | 1 | 1 | Yard tap closed and water stops close |
| `tap_open_01.wav` | 4 | 2 | 1 | Yard tap opened with water rush close |
| `watering_can_pour_01.wav` | 4 | 2 | 1 | Watering can pours onto soil close |
| `gutter_drip_loop_01.wav` | 3 | 8 | 2 | Gutter drip onto stone loop close |
| `rain_barrel_drip_01.wav` | 4 | 3 | 2 | Rain barrel drip into water close |
| `trough_fill_loop_01.wav` | 3 | 8 | 2 | Water filling stone trough loop close |
| `storage_tank_slosh_01.wav` | 4 | 2 | 3 | Water sloshes in metal storage tank close |

### Weather

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `rain_heavy_loop_01.wav` | 3 | 12 | 1 | Heavy rain on barn roof loop mid |
| `rain_light_loop_01.wav` | 3 | 12 | 1 | Light rain on grass and leaves mid |
| `wind_moor_loop_01.wav` | 3 | 12 | 1 | Open moor wind loop wide |
| `snow_wind_loop_01.wav` | 3 | 10 | 2 | Snow laden wind across yard loop mid |
| `thunder_distant_01.wav` | 3 | 4 | 2 | Distant thunder over moor wide |
| `wind_barn_loop_01.wav` | 3 | 10 | 2 | Wind around barn corners loop mid |
| `hail_roof_loop_01.wav` | 3 | 8 | 3 | Hail on corrugated roof loop mid |

### Well

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `well_bucket_lower_01.wav` | 4 | 3 | 1 | Well bucket lowered on rope close |
| `well_bucket_pour_01.wav` | 4 | 2 | 1 | Well bucket poured into trough close |
| `well_bucket_splash_01.wav` | 4 | 2 | 1 | Well bucket hits water with splash close |
| `well_rope_wind_01.wav` | 4 | 3 | 1 | Well windlass rope wound up close |

### Wheelbarrow

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `barrow_wheel_gravel_loop_01.wav` | 3 | 8 | 1 | Tinny barrow wheel rattles on gravel close |
| `barrow_wheel_mud_loop_01.wav` | 3 | 8 | 1 | Loaded barrow wheel squelches through mud close |
| `barrow_wheel_stone_loop_01.wav` | 3 | 8 | 1 | Tinny wheel bumps over dry stone close |
| `cabbage_roll_out_01.wav` | 4 | 2 | 1 | A soft thud, rattle and diminishing roll |
| `barrow_rattle_empty_01.wav` | 4 | 2 | 2 | Empty tin barrow rattles while rolling close |
| `barrow_wheel_grass_loop_01.wav` | 3 | 8 | 2 | Barrow wheel rolls through long grass close |
| `barrow_wheel_wood_loop_01.wav` | 3 | 6 | 2 | Barrow wheel rolls on hollow barn boards close |
| `cabbage_nest_01.wav` | 4 | 1 | 2 | Outer leaves creasing against another head |

### Wildlife

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `wildlife_dawn_change_01.wav` | 4 | 12 | 1 | dawn wildlife bed opening slowly |
| `wildlife_dusk_change_01.wav` | 4 | 12 | 1 | crepuscular wildlife bed shifting slowly |
| `bat_dusk_flutter_01.wav` | 3 | 4 | 2 | dusk flutter overhead keep faint |
| `fox_distant_bark_01.wav` | 3 | 3 | 2 | distant fox bark at field edge |
| `hare_bolt_grass_01.wav` | 3 | 2 | 2 | hare bolt through long grass |
| `wildlife_escape_brush_01.wav` | 3 | 3 | 2 | brush escape then still air |
| `badger_night_snuffle_01.wav` | 3 | 4 | 3 | night snuffle near sett path |
| `deer_distant_step_01.wav` | 3 | 5 | 3 | soft distant steps in woodland |
| `hedgehog_rustle_hedge_01.wav` | 3 | 4 | 3 | small hedge rustle at dusk |
| `squirrel_scamper_bark_01.wav` | 3 | 3 | 3 | scamper on tree bark overhead |

### Wood

| First take | Count | Sec | Priority | Direction |
|---|---|---|---|---|
| `door_barn_close_01.wav` | 4 | 2 | 1 | Barn door shuts with wooden thud close |
| `door_barn_open_01.wav` | 4 | 2 | 1 | Heavy barn door swings open close |
| `door_cottage_close_01.wav` | 4 | 1 | 1 | Cottage door closes and latch seats close |
| `door_cottage_open_01.wav` | 4 | 2 | 1 | Cottage door opens with latch click close |
| `floorboard_creak_01.wav` | 6 | 1 | 1 | Single floorboard creak under weight close |
| `gate_latch_lift_01.wav` | 4 | 1 | 1 | Iron gate latch lifted close |
| `cupboard_open_01.wav` | 4 | 1 | 2 | Wooden cupboard door opens close |
| `gate_latch_close_01.wav` | 4 | 1 | 2 | A springy metal catch, then the gate settles |
| `shutter_close_01.wav` | 4 | 1 | 2 | Wooden shutter closed and hooked close |
| `stair_creak_01.wav` | 6 | 1 | 2 | Wooden stair tread creaks close |
| `window_sash_open_01.wav` | 4 | 2 | 2 | Wooden sash window slides up close |
| `beam_settle_01.wav` | 4 | 2 | 3 | Old barn beam settles with low creak mid |
