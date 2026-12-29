# The sharing shelf

Permaculture Time 0.2.54 · Mossbeck

Take a basket of apples to the produce barn. Face the middle bay to store them. On the left door, a stick of chalk sits on a little wooden ledge. Point at the writing and press **E** or your mapped interact button. You can also use **Sharing shelf** from the barn shelves or **F9 → People** on your own land.

## A first visit

1. Start with at least twelve spare apples on the shelves and leave sharing on Automatic. If you’ve taken Kit’s order, add three more for him. Keep the cart parked and put something different in your own basket.
2. Pin time with **T** and let the farm run for three days. Your first eligible daytime deposit can bring a collector within two minutes. After that, Nell checks for a surplus at seven each morning. A seasonal gift follows two mornings after a collection. Rewind to the pin and both changes disappear. To read the full board, return to the present you want to keep and press **E** at the door. See [Baskets in the lane](LANE_VISITS.md) to catch the visit on foot.
3. Look for a line from Mabel or Kit. Give them a different crop next time and see what they have to say. A conversation in the lane can echo a recent gift.

## Leave it to Nell, or take the chalk

- **Automatic** is the default, including on older farms. A household keeps six of each crop by default. Change that number with minus or plus. Promised food comes out of the calculation first. Spare food goes from a single shelf in lots of two or three at most once a week. An empty barn can wait.
- **By hand** lets you choose a neighbour, food and quantity. Here you can dip into the household reserve while accepted orders stay protected. **Send basket** hands over food immediately. Choose **Collect** when the neighbour's return arrives. Use the shoulder buttons or the arrows to change crop.
- **Off** stops visits, cancels any outstanding delivery and preserves the writing. **Solo** has no exchanges.
- Your basket, the wheelbarrow, the market cart and non-food crops stay out of this. A gift never completes or pays a village order. The board records twelve recent exchanges. The door shows the latest three. Use Back to return to the place you came from.

## A little stronger every morning

Look at the way Nell holds her head when she's tired. Try digging or sowing on several different days and look down at your own sleeves. Invite a volunteer or take on a paid hand from **Farm & crew → People**. Give them work on the rota or let them help with a long queue of planting. A regular hand can do a longer stint before hanging back to rest. Wages and warmth still matter.

The current household is the farmer and Nell, with room for one volunteer or paid hand. Conditioning follows the person’s work on this farm. Your saved wardrobe, face and chosen starting build stay yours. **Show figures** is there if you want the underlying numbers. It closes when you leave the farm sheet. Prices, supplies, the clock and the educational lenses still give precise readings.

## For future design and code

Show a consequence in the world first. Keep records near the place where something happened. Give players a way to inspect the numbers, change a rule or stop a routine. Reserve interruptions for decisions, hazards and things the player has just tried to do.

The authoritative state is in `sim/common_table.gd`. The seven o’clock loop and the first daytime invitation both run through `sim/walk.gd`. The invitation reserves no food. An exchange leaves a receipt for the walking scene. The household keeps one pending parcel and a capped list of signed transfers. A morning scans at most the fixed crop catalogue. There are no per-item scene nodes, network calls or real-time timers for the shelf. Reserve a new promised crop in `promised()` before adding it to the food list.

Successful work marks one bit per person. The following dawn applies at most one step per person toward sixteen active days. That timing and the quantities above are game tuning. They make practice visible without rewarding repeated clicks on a single day. During a long shift a fresh hand spends six breath per job, falling to three with practice. A short automatic rest lets them return while the lead worker carries on. Nell’s own work cost falls from five to three. The player's existing energy and skill system continues to apply.

`sim/farm_files.gd` validates the optional section. Pre-shelf saves load with fresh defaults. Time previews save and restore the same data as a normal farm. The board, sleeve width and poses are derived from this state, so rewinding requires no reverse animation history. The visitor’s return is modelled as a small seasonal gift. The game does not simulate the full contents of every neighbour’s kitchen.

Run `tests/larder.gd` with Godot’s headless script runner and `-- --capture`. Use the graphical capture route for the market sequence. The live scene builds the barn door and crew at runtime.
