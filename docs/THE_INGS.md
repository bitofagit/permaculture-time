# The pan lid swap and the lower valley

**Permaculture Time 0.2.49** · Mac playtest

Use **F10 → Rides & dogs** during play. On a controller, open the journal and choose **Farm book**. The buttons take you to the rides where you last parked them. The rest of the valley stays connected, so you can walk or ride between places too.

## One good outing

1. **Old Chapel / Swap** takes you to the porch. Walk through the open doors. The neighbours have brought 18, 22 and 26 cm pans and the wrong lids. Walk up to a table and press **E** or confirm to pick up a spare. Match it to a pan. A poor fit stays in your hand. Finish the circle and watch everyone head home. You can save halfway through.
2. **Incredible Edible** takes you to Jo. Talk to her first, then follow the green dots. At each bed, ask what people would like to grow, then interact again to lend a hand. Look for the school, station, canal and five other spots. The square on the compass marks the chapel. Away from your land, use your boots. Planning, time trials and farm management are for your holding.
3. **Pip** is the scruffy terrier with the blue collar. Stand still on the green south of the chapel and watch the dogs meet. Give Pip time to settle on the farm or send her home from the book. Bracken, the working collie, still needs adopting through Farm & crew. Herding takes precedence over play.
4. **Pip’s rat run** starts on your land. Hold **W** to run, steer with **A/D** and tap **Space** to leap. On a pad use the left stick and the confirm button. The scent helps steer around bends. Time a dash alongside a rat to tag it or stay within nine metres as it bolts down a hole. Clear all three. Hop logs and avoid bales and barrels. Follow the sticks and planks for a boost. **R** retries the same run. **Q** or Back leaves. Try again after parking somewhere different.
5. **Ride Sorrel** for a wall jump. Build up speed and press **Space** just before the stones. On foot, press Space once to jump and again to catch a reachable lip. Look for stacked timber and crates leading to the shop roofs.
6. **Quad bike** starts facing the hay jump. Accelerate straight between the flags. The orange dot shows the next turn of Miller’s Run. For the beck jump, take the boards northwards beside the harvest bridge. The mill and viaduct have their own jumps. Allow about 20 metres to get up to speed.
7. **Combine** starts on the north edge of the wheat. Lower its header and drive south. **Tractor** lowers the seed drill instead. Go over stubble to establish living cover. Compare the soil score today and after six weeks. The model rewards coverage and time, with a penalty at year end for leaving land bare. The score is a gameplay index.
8. **Timey Wimey** starts with **T** on your own ground. Play the forecast without a queued job. Watch the farmer nip off on errands and come back. Queued jobs take priority. These little trips leave your saved position, resources and time points alone.

| Riding | Keyboard | Controller |
| --- | --- | --- |
| Mount or interact | E | Confirm |
| Steer, accelerate, reverse | WASD | Left stick or triggers |
| Jump, brake, toggle implement | Space | Confirm |
| Look around | Mouse | Right stick |
| Wider view | V | Left face button |
| Recover at starting place | R | Top face button |
| Dismount or leave | Q | Back |

Driving and the pursuit hold the farm clock. Leave a ride on the ground before walking off. On loading a farm you resume on foot. Parked rides, harvest, seed cover, town gardens, pan lids and rat-run wins belong to that save. An unfinished chase is temporary. Use a separate save slot if you also play older versions.

## Inside the project

- The playable square is 1,440 metres across. The nearby garden has individual crops. The valley wheat uses 720 four-metre cells. See `sim/ings.gd` for the land boundary, road survey and save fields. Older saves receive a fresh valley ledger.
- `sim/rat_run.gd` samples a 79 × 79 metre patch once per start. It blocks the live buildings, plant sites, walls, water and parked vehicles. A weighted grid search discourages retracing the last leg. It samples the path every 40 cm, checks the width at each point and leaves intersections clear of props. A retry keeps the route seed. A new outing changes it. If the local area is too confined, the course tries the home yard.
- `render_3d/kennel.gd` owns the temporary scenery and camera. A tag is nonlethal. Steering is assisted along a path. The event does not simulate a permanent rodent population. The dogs use local movement rules and animation. They can regroup after a long separation.
- `render_3d/chapel.gd` draws the neighbours, tables and procession. Only the arrangement of the lids persists. The chapel is open. Most shopfronts are exterior scenery.
- The Godot Workshop has a separate editable Parish scene. Run the project to see the scripted game. Changes to the study scene do not propagate to the procedural game automatically.
