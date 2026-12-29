# Baskets in the lane

Permaculture Time 0.2.54 · Mossbeck

## If you want to catch them at it

On a fresh **Quick start** or **Inheritance** morning, stroll towards the **MARKET** sign beside the produce barn. Leave the clock at normal speed and give Nell the morning off. Look along the lane and back towards the shelves. Around **07:40:30** Mabel comes up with a basket of windfalls. Linger a few paces away for a bit of gossip. Watch what she takes home.

You can follow either of them, interrupt for an ordinary chat or carry on with your day. There is no prompt to start the scene. The first basket belongs to Mabel and the herbs are Nell’s. Their private swaps leave your stores and chalkboard alone. Kit brings carrots on other days. Sometimes nobody comes.

## Try it with your own harvest

1. Leave **Sharing shelf** on **Automatic**. On a farm that hasn't yet shared food, use **Store** at the produce barn between **07:05 and 17:56**. Twelve apples make a good test. Put a few more aside if you’ve promised any to Kit.
2. Close the book. At the second change of the clock minute, the first collection is due. The visitor starts walking earlier. If you take the food out or promise it to someone else, Nell checks again. With twelve unpromised apples and the usual reserve of six, nine should remain.
3. Read the chalkboard on the barn door. Two mornings later at seven, look for a different crop coming the other way. Subsequent rounds begin at seven, at most once a week for outgoing baskets. Existing farms with exchanges already on the board continue on that rhythm.
4. Try pinning **T** just after storing a first surplus. Watch the visit from low overhead, skip beyond it, then scrub back to the pin. The original stock returns. Choose the present you want to keep. You never have to witness a collection for it to count.

The dialogue is captioned. Keep the speakers in view, stay close and leave the HUD visible. Fast skips and rewinds stay quiet. If Nell has a job on, the visitor can use the shelf unattended. **By hand** leaves exchanges to you. **Off** stops the visits. Solo farms have no neighbours.

## Why this happens here

The weekly round alone was easy to miss at a second per second. A personal visit early on establishes that these two have a life together. The first daytime surplus makes it possible to notice a connection between filling a shelf and seeing a basket go home. Subsequent visits can be missed without losing food, progress or a conversation the player needs.

## Notes for the next coder

- **Booking.** The barn controls in `village.gd` ask `sim/common_table.gd` to invite a neighbour on the first eligible deposit. `expected()` checks the edible surplus after the household reserve and accepted orders. `sim/walk.gd` processes the appointment when a clock step crosses it, including a large step. Only `give()` and `collect()` book the sharing transfers.
- **Receipts.** A dated receipt holds the meeting minute, neighbour, crop and signed quantity. Negative means out of the barn, positive means in. The old three-part common table loads with no invitation or receipt. Keep validation in `sim/farm_files.gd` consistent with snapshot and restore. A manual confirmation updates stock immediately. Its later walk is visual. Only the most recent manual transaction needs a scene if several happen in quick succession.
- **Staging.** `sim/lane_visit.gd` samples the farm minute plus the fractional minute. In a window of 43 seconds either side of the meeting, project a pending exchange before the handoff or a receipt afterwards. Private visits use zero portions and have no receipt. Speech and gestures can be reconstructed from a date without storing animation frames.
- **People.** `render_3d/doorstep.gd` poses the existing neighbours and Nell. It samples the route by distance, reuses a path for Nell and passes the baskets from one hand to another. `render_3d/hod.gd` builds the baskets. Keep talk targets, collision and framing with the person. Leave the saved navigation mask alone. Release the pose on departure, cancellation or rewind.
- **Listening.** `ui/market.gd` draws one speaker at a time. Captions fade between seven and ten metres, require a clear view and stop above 4×. A close Ponder view counts as listening. A queued farm job takes precedence over chatting.
- **Regression.** From the project root, run `godot --headless --path . --script res://tests/lane_calls.gd -- --capture`. The test uses a disposable farm. Also check `tests/larder.gd` for quantities and `tests/market_state.gd` for access. Watch from both ends of the lane after moving a building, changing a character mesh or adjusting the clock.

One useful playtest question is whether someone who happened to be walking past could tell which basket was going home with whom.
