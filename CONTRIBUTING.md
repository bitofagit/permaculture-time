# Your first change to Permaculture Time

You can help with a line of dialogue, a drawing, a gardening observation or a rule in the simulation. Pick **one small change you can see**. Here are three ways in, starting with one that needs no terminal.

## 1 · Give the title screen a new invitation

1. Expand the source ZIP or use a local checkout. In Godot, import [project.godot](project.godot) from this folder. We test with Godot 4.6.2. Let the first import finish.
2. Press **F5** or use **Run Project**. Find the words **Choose a tale** beside **Stories**. Stop the running game with **F8** or the stop button.
3. In the FileSystem panel, open [ui/start.gd](ui/start.gd). Search for `Choose a tale`. Replace only the words inside the quotation marks with `Pull up a chair`. Save the script.
4. Run the project again. The new invitation should sit between **Stories** and its arrow. Select Stories, then go back. The books should still open.

You just edited a label. The button has a separate name in the code, `"stories"`, that tells [front_door.gd](front_door.gd) what to open. Keep that name intact when editing the words. Undo your practice change before starting a different contribution.

**Only see one node in the editor?** That is expected. [main.tscn](main.tscn) starts with Mossbeck. While the game runs, switch the Scene panel to **Remote** to see what [main.gd](main.gd) has built. Workshop scenes are separate snapshots.

## 2 · Give Mabel a new line or a new cloth

**For a writer** — Open [sim/lane_visit.gd](sim/lane_visit.gd) and find `Ooh, that smells like Sundays.` Try a short last reply to Nell's offer of rosemary. Keep the five lines, quotation marks and commas. The two speakers alternate. Try reading your line aloud in three seconds.

**For an artist** — Open [render_3d/hod.gd](render_3d/hod.gd) and find `b33229`. Try `375e8a` for blue checks on the cloth. The six digits give the red, green and blue parts of the colour, two digits each. The neighbouring cream checks give you a comparison.

**See the result** — Use a fresh Quick start on a test farm. Keep the clock at 1×, sharing on Automatic and Nell free. Look towards the produce barn from the MARKET sign around 07:40:30. Stay a few paces away with the HUD visible. The first meeting uses the neighbours’ own produce. [Baskets in the lane](docs/LANE_VISITS.md) explains how to see the later visits.

Starting a farm can change your autosave. Use a manual slot for any farm you want to keep. The editor and standalone game can share the same user data. The exercise below works entirely in memory.

## 3 · Predict an apple delivery

[tests/first_basket.gd](tests/first_basket.gd) makes a fresh farm, puts apples in the barn and runs two minutes of chores. Read it from top to bottom. No graphics, key presses or waiting for real time.

Open a terminal in the folder containing `project.godot`. If the command `godot` starts your editor, use the following commands. The first one prepares assets and script names on a fresh checkout.

```sh
godot --headless --import
godot --headless --script res://tests/first_basket.gd
```

On a Mac with Godot in Applications, you can use this after importing the project in the editor.

```sh
/Applications/Godot.app/Contents/MacOS/Godot --headless --script res://tests/first_basket.gd
```

Look for these lines.

```text
7 stored, 0 shared, 7 left
8 stored, 2 shared, 6 left
12 stored, 3 shared, 9 left
PASS First basket
```

What happens with **ten**? Keep six at home, leave a single spare alone and give at most three. Add a line under the other examples in `_initialize()` using your prediction for the second number.

```gdscript
    check_basket(10, 7)
```

Try a deliberately wrong answer once. Read the failure, trace the choice through `expected()` in [sim/common_table.gd](sim/common_table.gd), then fix the prediction. A test compares the result with an answer you worked out independently.

## When something goes wrong

- If you see a parser error, read the first red message. Check that line and the one above for a missing quote, comma, closing bracket or change in indentation.
- If the project opens but your change is missing, save the script and run the project again. Check the project path if you have several copies.
- To follow an action, click the gutter beside a line of code to set a breakpoint. Try the action in the game. When Godot pauses, inspect the variables in the debugger and then resume. Remove the breakpoint when you finish.

## Share your work

Keep related edits together. Describe what you changed, why, and one way somebody else can reproduce the result. Include a screenshot for a visual change or a small before-and-after example for a rule. A useful bug report can be a contribution on its own.

Leave local saves, editor caches, personal settings and exported games out of a code change. Use assets you have permission to contribute and include their source and terms. If a gameplay rule changes, record the reason and a check in the [living design document](docs/DESIGN.md).

**Next read** · [Follow a feature through the code](docs/CODE_MAP.md)

## Rights and credits

By submitting an original contribution for inclusion, you agree to share it under the [Permaculture Time Non-commercial Licence](LICENSE). You keep your copyright. This gives the project permission to share your work under those terms. Under section 3A, creators can show your contribution in free-to-watch YouTube videos, Shorts and livestreams and earn YouTube ad revenue. Other commercial uses of your contribution require separate written permission from you.

Only submit work you have the right to share. For third-party material, include its source, creator, licence and required credits, and check that the terms allow distribution with the game.

When sharing a build, include [LICENSE](LICENSE), [the engine notices](docs/THIRD_PARTY.txt), [the piano credits](docs/PARLOUR.md) and the font licences for [Caveat](art/caveat-OFL.txt), [DM Sans](art/dmsans-OFL.txt) and [Fraunces](art/fraunces-OFL.txt) alongside it. Keep any other required credits and identify your changes.
