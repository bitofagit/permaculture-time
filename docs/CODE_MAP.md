# Follow a feature through the code

[First edit](../CONTRIBUTING.md) · [Design decisions](DESIGN.md) · [More tests](../README.md#run-and-check)

## Start with one running game

[main.tscn](../main.tscn) creates a node called Mossbeck. A **node** is an object in Godot's scene tree. The script attached to it is [main.gd](../main.gd). Godot calls `_ready()` to set things up and `_process(delta)` each frame. The game calls `present()` to bring the view up to date.

**Where did that variable come from?** The word `extends` means a script inherits the variables and functions of another script. For example, `state` appears in main.gd, but its definition, `var state:=Walk.new()`, is in [field_kit.gd](../field_kit.gd). Follow the path at the top of each file or search the project for `var state:=Walk`. Here is the full chain for that one node.

```text
main.gd
  → ui/controller.gd → ui/gestures.gd → controls.gd
  → front_door.gd → yard_work.gd → farm_session.gd
  → village.gd → gardening.gd → time_walk.gd → field_kit.gd → Node3D
```

Read the arrows as “inherits from”. The game does not run each file in that order. For example, `super._unhandled_input(event)` in controller.gd passes an event to the version of the function in gestures.gd.

| Name on Mossbeck | What it holds | Good place to start |
| --- | --- | --- |
| `state` | The current farm, including Nell, the garden, water and stores | [sim/walk.gd](../sim/walk.gd) |
| `clock` | Time, the pin, recorded actions and replay | [sim/timeline.gd](../sim/timeline.gd) |
| `cam` | Where we look and which ground point the pointer hits | [render_3d/field_camera.gd](../render_3d/field_camera.gd) |
| `hud` | On-screen controls, prompts and current selections | [ui/hud.gd](../ui/hud.gd) |
| `farmer`, `mate` | Two visible bodies, the farmer and Nell | [render_3d/walker.gd](../render_3d/walker.gd) |

## How to read a compact line

Take this line from the exercise.

```gdscript
var apple: int = farm.garden.ids["apple"]
```

Read it from the right. Find the garden on this farm. Look up the word `apple` in its dictionary of species IDs. Store the resulting whole number in a variable called `apple`. Now `farm.trade.barn[apple]` means the quantity of that crop in the barn.

| Syntax | Meaning here |
| --- | --- |
| `var farm := Farm.new()` | Make one farm. Godot infers the variable's type from the value. |
| `func check_basket(stored: int, expected_left: int) -> void` | Define a function that takes two whole numbers and gives no value back. |
| `if ...: return` | If the condition holds, leave this function immediately. Indented lines form a block. |
| `for i in 3` | Visit indices 0, 1 and 2. Arrays start at zero. |
| `a[-1]` | Read the last entry of a non-empty array. Many lookups also use −1 for “nothing found”. Check a lookup before using it as an index. |
| `% 2` | Remainder after dividing by two. This alternates the colours in the basket cloth. |
| `#` and `##` | An ordinary comment and a Godot documentation comment. The latter explains the declaration immediately below it. |

## Trace a broad bean

1. **Choose.** [data/plant_book.json](../data/plant_book.json) holds the species card. Find `broad_bean`. The ID also selects the [3D model](../art/crops/broad_bean.glb). Keep the ID and catalogue order stable because old farms store species numbers.
2. **Aim.** In [gardening.gd](../gardening.gd), search for `hud.packet=hud.selected`. A packet identifies a species. The translucent plant in [seed_preview.gd](../render_3d/seed_preview.gd) shows a possibility. The estimate comes from [prospect.gd](../sim/prospect.gd).
3. **Sow.** With the packet selected on foot, try the interact button on clear soil. Follow `interact()` in [controls.gd](../controls.gd) to `tend_by_hand()`. In [sim/walk.gd](../sim/walk.gd), `grow()` checks the resources and asks `plant()` in [sim/garden.gd](../sim/garden.gd) to create an individual.
4. **Compare.** In `plant()`, look at `kinds`, `sites` and `ages`. Two beans have the same kind and different positions in these lists. Put a breakpoint in `plant()` and look at `kind` and `p`. The starting orchard also uses this function, so resume until you reach your planting.
5. **Grow.** Follow `develop()` and `response()` in garden.gd. Compare `bed_rate()` in [patch.gd](../sim/patch.gd) for turf, the path and prepared ground. A multiplier changes progress. A probability would mean something different. [crops.gd](../render_3d/crops.gd) turns growth into visible leaves and fruit.

## Trace an apple from the shelf to a hand

| Question | Follow this code |
| --- | --- |
| Did the basket reach the shelf? | [village.gd](../village.gd) calls `move_stock()` in [trade.gd](../sim/trade.gd). Check how much moved. |
| Is it still spare? | [common_table.gd](../sim/common_table.gd) checks the reserve and orders in `expected()`. This can run many times while the visitor walks. |
| Who actually changes the stock? | `chores()` in [walk.gd](../sim/walk.gd) crosses the appointment. `exchange()` checks again, then `give()` or `collect()` moves the food and leaves a receipt. |
| Why is Mabel carrying something? | [lane_visit.gd](../sim/lane_visit.gd) reads the time and distinguishes a private visit from the farm's business. [doorstep.gd](../render_3d/doorstep.gd) moves the basket between hands. |
| Where are the words and colours? | `dialogue()` in lane_visit.gd chooses the words. `hear_lane()` in [market.gd](../ui/market.gd) draws them. The checked cloth lives in [hod.gd](../render_3d/hod.gd). |

To check your change, run [first_basket](../tests/first_basket.gd) for the quantities, [larder](../tests/larder.gd) for commitments, or [lane_calls](../tests/lane_calls.gd) for walking, speech and rewinding. For the full-game tests use the same form as this command.

```sh
godot --headless --script res://tests/lane_calls.gd -- --capture
```

## Three mistakes worth catching early

**Confusing map and screen coordinates.** On the HUD, `Vector2` counts screen units to the right and down. On the farm map it means horizontal metres. [Valley.point()](../sim/valley.gd) puts those metres into the x and z axes of a 3D point and supplies the height as y. The small garden uses one-metre cells. [The wider fields](../sim/field_soil.gd) use four-metre parcels.

**Confusing frames and farm minutes.** Try the same action at ordinary speed and in a forecast. Plants consume nutrients when they reach a stage. If you charge them for every frame that draws a leaf, a faster computer will drain the soil sooner. For a new dated action, check both `remember()` in timeline.gd and `replay()` in [events.gd](../sim/events.gd).

**Forgetting the past.** If a new fact should last, check `snapshot()` and `restore()` in walk.gd and `valid_world()` in [farm_files.gd](../sim/farm_files.gd). Try an older farm, then a new one. Save halfway through the action. Rewind and replay. A single basket must still be a single basket.

## Where else can I help?

| Interest | Starting points | Check |
| --- | --- | --- |
| Soil life and digging | [Sample data](../sim/soil_life.gd), [visible worms](../render_3d/spadeful.gd) | [Spadeful](../tests/spadeful.gd) |
| Weather and water | [Minute-by-minute water budget](../sim/rain_field.gd), [map sent to the graphics chip](../render_3d/surface.gd), [pond and stream shading](../render_3d/water.gdshader) | [Balance](../tests/balance.gd) |
| Animals and compost | [Holding](../sim/holding.gd), [pens](../sim/pasture.gd), [nutrients](../sim/root_zone.gd) | [Compost](../tests/compost.gd) |
| Keyboard and controller | [Bindings](../ui/bindings.gd), [controller input](../ui/controller.gd), [pointer](../ui/gestures.gd) | [Controller](../tests/controller.gd) and a real device |
| Inspector Gardener | [Clue cards](../sim/field_lesson.gd), [stocks and flows](../sim/field_thread.gd) | Follow a clue to the owl and try a different explanation. |
| Sound effects | [Recording list](RECORDING.md), [local takes](../audio/soundscape.gd) | Try a cue, mute it, then try it again. |
