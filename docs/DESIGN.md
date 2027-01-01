# Permaculture Time · Living design document

Updated for 0.2.70. Start here when adding a system. Keep the decisions that affect play in this file, the algorithms and tests in the linked notes, and ideas that have yet to ship under **Open questions**.

## What a day at Mossbeck should feel like

A player can spend an evening figuring out why a bank is drying out. Another can stand at the gate watching a conversation and go home with an idea for supper. Both have learnt something about this place. The garden should become a more forgiving, sociable place to live as you care for it.

The farm carries on when the player looks away. Allow an event to be missed. Leave evidence at the place it happened so someone who comes along later can still piece together the story. Keep the player in control of their view, tools and time. Never require attendance for an ordinary visit.

## The shape of a season

**Observe → try a change → follow the effects → choose what to keep.** On foot, notice a thirsty patch or a tired worker. Use the goggles to follow water, roots or shade back to a likely cause. Test an idea on a small patch by hand or queue work from Ponder on land you manage. Timey-wimey lets you explore the consequences. Leave some room for weather and uncertainty. When the experiment is over, there should still be something worth watching at walking pace.

**Inheritance** gives this loop a reason. Dad’s papers, the sick field and the beck tell the player what happened. The little herb garden and orchard give them somewhere manageable to start. A paid job can keep the household going while the land recovers. As the farm becomes productive, surplus can turn into ordinary acts of neighbourliness. Keep the family’s difficulties in view without making anyone the butt of the joke.

**Other ways in** serve different players. Quick start offers a working farm. Inspector Gardener makes tracing a cause the game itself. Creative makes experiments cheap. Keep scenario choices explicit. The default game should feel grounded even where the owl, goggles or clock let us bend reality.

## Decisions to carry forward

1. **Show consequences first.** A heavier basket, a slower walk, neighbours who know you and worms returning to a spadeful of earth are part of the interface. Use notifications sparingly for risks and decisions. Give the player a place to look for precise figures.
2. **Make the default generous and reversible.** Ordinary routines should work without a checklist. Protect commitments and essentials. Let someone take the chalk, tune a reserve or stop a routine. Use the same rules from the physical object and its overhead counterpart.
3. **Keep one account of the world.** Ground level, Ponder, goggles and the timeline show different views of the same farm. Only simulation code moves produce or gives credit. A gesture, line of dialogue or frame of animation must never award an item.
4. **Respect the player's clock.** One second is one second at normal speed. Time exploration can run years of change. Keep the full-year strip and fine adjustment across midnight. Make ordinary work readable at human speed and retain the result when a player skips the sight of it.
5. **Teach by inviting a second look.** Show the neighbouring cause, the stock that changes and a consequence. Separate observation from prediction. Local circumstances matter. Keep precise readings available in the lenses, and make prices, quantities and commitments clear where players spend things.
6. **Make kindness specific.** People have their own work, habits and a sense of humour. A good line mentions something a particular person would have noticed. Avoid treating a visit like a tutorial or a reputation payout.

## Current examples and where to look

| Player notices | Optional closer look | Engineering notes |
| --- | --- | --- |
| Someone coming up the lane carrying a basket | Linger within earshot, visit the produce barn or look at the chalkboard later | [Lane visits](LANE_VISITS.md) |
| The shelves empty and fill, workers rest and grow stronger | Farm & crew, People, Sharing shelf or Show figures | [Sharing and conditioning](THE_SHARING_SHELF.md) |
| The tired valley soil starts to support life | Turn a spadeful and compare two dates with the close lens | [Soil life](SOIL_LIFE.md) and [the big field](RETURN_TO_THE_BIG_FIELD.md) |
| A house full of small clues to a family's history | Investigate the rooms or manage the same holding from above | [Inheritance](INHERITANCE.md) and [the estate](ESTATE_SYSTEM.md) |
| The seasons change, a sapling grows, muddy tracks fade | Follow one tree or patch of ground across seasons | [Tree time](TREE_TIME.md) and [mud and light](MUD_AND_LIGHT.md) |

## Where to make a change

For a first contribution, see [Your first change](../CONTRIBUTING.md) and [Follow a feature through the code](CODE_MAP.md). Keep these routes working as the farm grows. When changing a tricky rule, leave a small example beside the calculation showing what the player should notice. For saved numbers, name their units and explain what must remain true after a rewind.

Start with `main.tscn` and `main.gd` for the playable farm. Workshop scenes are for inspection. Editing a Workshop snapshot alone will not change the runtime farm. Earlier versioned notes record what was true at release. For current behaviour check the implementation, the tests and the latest decision below.

| Change | Read first | Preserve |
| --- | --- | --- |
| A regular chore, transfer or annual event | `sim/walk.gd` in `advance()` and `chores()`, then the owning system such as `sim/common_table.gd` | A long time step crossing the event and a series of short steps have the same result. |
| A plan, forecast or scrub | `sim/timeline.gd`, `tests/forecast.gd`, `tests/time.gd` | Keep replay work bounded per frame. The clock uses elapsed time. The drawing rate can vary. |
| Persistent data | `sim/walk.gd` in `snapshot()` and `restore()`, `sim/farm_files.gd`, `tests/saving.gd` | Validate before use. Default missing fields on old farms. Clear state from the previous farm on load. |
| A person or prop | `main.gd` in `present()`, then `render_3d/` and the related `ui/` view | Reuse the same actor. Draw from farm state and current time. Talking, collision and camera aim follow the visible person. |
| A visible hint | The view that owns the interaction and `tests/controls.gd`, `tests/controller.gd` | Make it readable near the action. Keep Back available. Never seize the camera to explain an ordinary routine. |

See [Low Res and High Res](MACBOOK.md) for the desktop presets, default settings and export checks.

## Decision history

| Release | Decision | Reason and check |
| --- | --- | --- |
| 0.2.52 | Show soil recovery in the valley through living soil. | Compare spadefuls before and after care. A number alone tells the player little about what changed. |
| 0.2.53 | Share surplus by default and keep figures on the chalkboard. | Protect the pantry and accepted orders, then let neighbours help each other. Check the reserve and the option to stop. |
| 0.2.54 | Give the neighbours a private life as well as a route for household exchanges. | A weekly transaction is easy to miss at normal speed. Check that an empty barn still allows a chat, a real basket changes stock exactly once and absent players suffer no penalty. |
| 0.2.54 Low Res | Scale the 3D world on high-resolution displays while preserving the same simulation. | Keep the HUD readable on lighter hardware. Check the actual scale, memory footprint and saved farm. |
| 0.2.55 | Park the [quad](THE_INGS.md) within reach on a fresh farm. | In tests/quad_start.gd, mount straight away at either entrance, ride forward past the first obstacles and save. Continue restores the new parking place. Keep the recovery point next to Miller’s Run. |
| 0.2.55 | Let the player hear birds and water over their boots. | Store the footstep level with sound preferences, independently of farm saves. In tests/footsteps.gd, check both menus, mute, reload and [personal recordings](RECORDING.md). |
| 0.2.55 | Keep [Moor End](THE_INGS.md) open for wandering, jumping and two-lap quad races. | A rider can join directly or follow the high lane. Prize vegetables enter ordinary barn stock. Check the finish once, retire without payment, reload the best time, and wash the tyre marks away with rain. |
| 0.2.56 | Give [Mossbeck and Moor End](THE_INGS.md) an ordinary day, including homes, conversations, a bus route and a round of golf. | Let players discover the connection on foot. Keep the jumps open and bring out the race gear for the Cup. Run `tests/village_life.gd` and `tests/cup.gd`. |
| 0.2.56 | Reserve the walking interaction for something present. Keep wildlife surveying on F4. | Empty countryside should stay quiet. Check the square, forecourt, old market and stone circle in `tests/village_life.gd` and `tests/one_walk.gd`. |
| 0.2.57 | Let the player spot [the cost of green stripes](THE_INGS.md#reading-the-turf). | A dry verge, a morning sprinkler and a dated water bill tell the story together. The club’s choices are local to Moor End. Test all nine lenses and the journal in `tests/turf_view.gd`. |
| 0.2.58 | Let the farmer settle into the saddle and keep both feet in the stirrups. | Sorrel waits in the yard. Preserve saved parking. Check both sides and the back at a walk, gallop and jump, then dismount. |
| 0.2.58 | Make the [two-lap dare](THE_INGS.md#quad-racing) a private wager between friends. | Replace the club counter and chequered arch with an invitation from Bea and rags tied to sticks. Keep the same two laps, winnings and records. The quad can slide under handbrake. |
| 0.2.58 | Give the roads a little company. | One market pickup, one post van and the 6. Use yielding and forgiving bumps. Check clearance, deflection and recovery in `tests/lanes.gd`. |
| 0.2.59 | Let a crossing go wrong without losing the harvest. | [Quad rewind](THE_INGS.md#quad-rewind) runs back to a dry stop. The player decides whether to rewind, swim on or come back later. Keep farm time and race prizes independent. |
| 0.2.59 | Let players read the landscape through movement. | Give fast crests airtime, wet grass less grip and shallow fords a visible invitation. Let Sorrel turn in place and swim. Run `tests/river.gd` before changing the terrain. |
| 0.2.60 | Give players a way out of a field even without a run-up. | Keep owned walls whole. Share a height profile between tyres and visible banks. Check both directions and protect the deed boundary in `tests/wall_jumps.gd`. |
| 0.2.60 | [Keep the selected lens still during analysis](THE_INGS.md#field-goggles). | Click studies a specimen, Shift cycles and the shoulder supports a hold or a double tap. Preserve the patch journal and the handbrake. |
| 0.2.60 | Make a bed a comparison experiment. | Observe water stress at different heights. Flower plugs can support visits in season. Use the existing crop model and keep its 33 saved identities stable. |
| 0.2.61 | [Let players see what crowding means](THE_INGS.md#five-toes-in-the-mud). | Mo opposes the cull. Keep all eight cows and the badgers. Open a second feeding yard in both outcomes. Preserve both scans and avoid inferring the source of infection. |
| 0.2.61 | [Give the neighbours a voice in the future of the wood](THE_INGS.md#gran-and-the-wolf). | Ask again after Gran receives the letter. Compare browsed and guarded saplings over time. A feasibility study leaves the wolves offstage. |
| 0.2.61 | [Keep streets clear and stock safely enclosed](THE_INGS.md#take-the-long-way-home). | Move walls to the verge, give jumps a separate approach and protect Mossbeck from randomly broken stonework. Check traffic, gated entrances and animal routes together. |
| 0.2.62 | Call Jo’s community growing group Unknowable Growable. | Use `Ings.GROUP_NAME` for the striped stall, farm book and conversations. Keep previous planting agreements and beds intact. |
| 0.2.62 | Give [Thimble End](THE_INGS.md#the-thirteenth-plot) two sides worth hearing. | Seed access and seed conservation both matter. Let growers tell the story, let the player gather clues in any order and make either agreement visible on the ground. |
| 0.2.62 | Keep the farm piano varied and quiet. | [Deal all 26 pieces](PARLOUR.md) before reshuffling. Leave room for birds, allow a skip and make the music independent of simulation speed. |
| 0.2.63 | Press M to report a [precise place](THE_INGS.md#survey-map) from any part of the valley. | Pause movement and clocks. Keep the pin and the player separate so a driver can report an obstruction across the river. Preserve the game’s signed X and Z even in a north-up view. |
| 0.2.64 | Park the [quad](THE_INGS.md) along the lane on new farmyard starts. | Leave the centre of the yard clear. In `tests/quad_start.gd`, walk left past Mabel, mount and ride past the house. Keep immediate mounting in Inheritance and restore saved positions on Continue. |
| 0.2.65 | Rani teaches at Pear Tree Croft. A saw can take one branch or a whole crown. | Keep the six lessons optional, with retries, saved notes and no time limit. Save individual cut dates. Derive shoots from farm time and drive the sound of contact from the fall. Test with tests/food_forest.gd and tests/pollards.gd. |
| 0.2.66 | Wildlife keeps its home range and reacts to the walker, engines and tools. | Store encounters separately from the farm ledger. Keep animal identities when scenery changes. Exercise the river and orchard in `tests/hedgerows.gd` and the valley, wood and pollinators in `tests/ranges.gd`. |
| 0.2.67 | The parish grows to 2,016 m across. Keep the canal level and the road below Nine Arches open. Starlings gather above Curlew Moss near sunset. | Use `sim/canal.gd` for the canal route and access points. Regenerate the relief after boundary changes. The flock uses fixed time steps and stores individual poses alongside the other wildlife. Exercise `tests/navigation.gd`, `tests/moor_ridge.gd` and `tests/starlings.gd`. |
| 0.2.68 | Let the music breathe around wildlife sounds. | [Shuffle all 157 scores](PARLOUR.md) once per cycle. Give sustained chords and fast figures different colours. Keep optional private notes outside the project. |
| 0.2.69 | Work the wheat field, watch the crew, pull up a cabbage and see growth during a time drag. | Keep the 4 m wheat parcels distinct from garden cells. The crew reads the live queue. Each cabbage belongs to one place at a time. Compare forecasts after release and rollback. Check music-only mute and opening a livestock scan with J. |
| 0.2.70 | Adjust six sound channels from either settings menu. | Store exact percentages on release, keep old preset fallback values and use a shared layout for the title and pause menus. |

When playtesting changes a decision, append the release, what changed, why and how to check it. Update the linked feature note with the data owner, load behaviour and a reproducible example. Keep proposals in the last section until they work in the playable farm.

## Review before shipping

Try the feature on foot, in the overhead view, at ordinary speed and after a long skip. Check keyboard, mouse and controller paths together. Save halfway through, move away, come back, reverse and replay. Inspect the old save path. Look for a duplicated person, a hand holding air, an invisible interaction point, an unearned reward, a forced camera or an unnecessary pop-up. Keep expensive detail local. A farm on an older laptop should spend very little time on a conversation no one can see.

## Open questions

Should familiarity eventually change who visits whom? Should a visitor sometimes bring a seed swap, or simply come to sit by the fire? How should larger households share work without a personnel spreadsheet? Expand these through playtesting. The current cast and the small seasonal return gifts do not imply a fully simulated village economy.
