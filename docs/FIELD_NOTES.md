# Mossbeck 0.2.25 • Designing a living farm

## A small orchard experiment

Open **Plants → Forest garden → Orchard edge**. Select the currant to open its card. Use the existing apple by the gate. Aim a little inside its root circle and compare with a site just outside. Look at the three lines of the placement panel. Add alpine strawberries within reach of the same tree. A tree, a bush and low plants can use different heights. Three plants can also compete. Try the design twice from one time pin, moving just one plant. Compare the dates and the almanac on the same day.

The Agroforestry Research Trust describes mixed perennial systems with multiple uses. Woodland-edge crops have different light requirements from sun-loving crops. A useful question for players is where the bright edge moves as a tree grows. [Forest gardening](https://www.agroforestry.co.uk/about-agroforestry/forest-gardening/) [RHS shade guide](https://www.rhs.org.uk/garden-design/shade-gardening)

## The roster

Keep the 33 current catalogue IDs so older farms, baskets, models, saved jobs and market stock still match. The four entry designs use eleven distinct species. They give a player a reason to try a different planting after learning the first one.

| Start with | Understorey | Low layer | Question |
|---|---|---|---|
| Apple | Blackcurrant | Alpine strawberry | Where does low cover help a sheltered fruit bush? |
| Damson | Gooseberry | Wild garlic | How will the low layer change through the year? |
| Hawthorn | Hazel | White clover | Can the hedge leave enough light and space for flowers? |
| Apple | Broad bean | Daikon | Can a sun-loving annual overlap the roots and still stay outside the canopy? |

The bands are a teaching aid. A radish occupies the bottom band but leaves a gap after harvest. A vine can cross bands. Hazel can become a canopy tree if unmanaged. Here it is a managed shrub. Comfrey, tall reeds, nettles, balsam and tomatoes have been moved out of the bottom band in the planner.

The next additions I would trial are a dwarf pear with a pollination partner, a coppiced willow with harvestable poles and a perennial allium with a different seasonal window. Introduce a cultivar only when its behaviour gives a different decision. Keep moorland and wetland species for reading a site. Omit cosmetic duplicates from the introductory collection. I would move Himalayan balsam to a recognition and management encounter. It remains in this historical catalogue for compatibility and is excluded from the four suggestions. The game is not guidance on what to sow outdoors or what to eat. [RHS on Himalayan balsam](https://www.rhs.org.uk/weeds/himalayan-balsam)

## What carried over from P4S

The original cursor refactor's data/data_guilds.gd contains five named recipes. Its data/data_superguilds.gd also contains seven designs based on roles, including two variations on a fruit tree, nutrient cycling and nitrogen fixation. Mossbeck keeps its five root-overlap challenges, their core-specific rewards and its six growth stages. The new planner accepts substitute plants by layer and behaviour. It does not award all seven older multipliers.

A printed 2× reward is a game rule. Legumes do not give a neighbouring apple an instant measured doubling. Do not extrapolate these percentages to garden yields. Emphasise mechanisms that a player can inspect, and allow a group to have both benefits and costs. [University of Minnesota review of companion planting](https://extension.umn.edu/garden-and-home/yard-and-garden/gardening-in-minnesota/companion-planting-in-home-gardens)

## Simulation and performance

* **Structure.** The diagram uses catalogue metres. A separate height band and cover flag prevent every low plant acting as mulch. A proposal assumes future size and scans the proposed location without planting. The live model waits for emergence and a tree at stage four. Two passes find the nearest overlapping canopy and the bands reaching its root circle. Tight same-band crowding costs 12%, a sun crop under the simplified crown loses 10%, and an eligible edge crop with all three bands and low cover gains 5%. The first applicable rule wins. The game reuses the root radius for crown reach. This is a deliberately coarse approximation of shade. The full surrounding landscape and the 52 pre-existing trees do not all take part in guild membership.
* **Cost.** A hover costs two linear scans. At the current 96-plant limit the structural cache costs at most two passes of 96² distance tests at establishment, emergence, crown closure, removal or restore. Each plant reads one cached number during growth. For thousands of plants, bin positions into metre-scale buckets, expand queries by the largest plausible neighbouring radius, update affected buckets on change, then run the same squared-distance test. Keep index and iteration order stable across replay. Profile before changing the current bound.
* **Ecology.** The air at 07:00 represents the day. Five activity scores run from 0 to 100. Flowers, warmth and gusts affect pollinator visits. Hosts feed aphid pressure. Yesterday's aphids draw in ladybirds. Cover and prey attract feeding birds. Roe browse young trees. Predation reduces aphid pressure. Plant stage gates the feedback. Moisture and frost gates still apply. The values are fictional, farm-wide indices. Only a player's valley observation marks a species as seen. [RHS aphids](https://www.rhs.org.uk/biodiversity/aphids) [RHS ladybirds](https://www.rhs.org.uk/biodiversity/ladybirds) [RHS deer](https://www.rhs.org.uk/biodiversity/deer) [RHS pollinator example](https://www.rhs.org.uk/plants/252187/cucurbita-pepo-soleil/details)
* **Time.** A long forecast splits growth at midnight, even after a pin at 23:47. The almanac retains 14 rows of 11 signed 32-bit integers, 616 bytes before serialisation overhead. Restoring a snapshot restores that exact history. An older farm gets one initial row. Z holds present neighbours fixed for a fast site estimate. Time trials can change the neighbours. The long-range soil forecast remains approximate.
* **Persistence.** Optional web, scenario, diary and home sections leave old garden arrays intact. Consultant progress lives in consultant.cfg. The animal poses, menu pointers, active input device and current valley location are transient. Returning to a farm resumes at the farm. Save separately before using an older build, which cannot preserve the new sections.
* **Two control schemes.** ui/controller.gd sends clicks to the existing HUD in canvas coordinates. Stick radius below 0.19 is ignored. No OS cursor warp or global event injection. A focus loss or disconnect clears held inputs. Settings shows both sticks and the last button. Remap controls stores a keyboard table and two contexts per controller family outside the farm. Test jump, back and extra buttons after changing the driver mode. Run tests/controller.gd with --fixed-fps 30 -- --capture to exercise viewport events. Actual labels, comfort and drift still need a person holding the pad. Console deployment, certification, suspend and platform storage are separate work.

## People, equipment and risk

Observing, sharing knowledge and looking after people are playable skills. The exchange, three consultancy cases, visits, convergence and favours reward noticing conditions and asking neighbours. A future community game should remember who can teach a task, who supplied seed, what failed and who has spare capacity. Rotate the venue. Let players return seed, share a failed trial and earn trust for changing their recommendation. [Holmgren principles](https://files.permacultureprinciples.com/downloads/Pc_Principles_Poster_EN.pdf) [Permaculture Association LAND](https://www.permaculture.org.uk/land) [FAO agroecology](https://www.fao.org/agroecology/overview/the-10-elements-of-agroecology/en)

| Network | Playable connection | Next experiment |
|---|---|---|
| House | Daylight → panels → battery → laptop or rotavator. Challenge starts with 20 p and a 20 p roof option. | Prioritise a pump or a fridge through a cloudy week. |
| Co-op | One shared power source → water pump or block press in the exercise. | Add bearings, repair skills, spares and a lending rota. A delayed job can make another machine idle. |
| Prunings | Decide between mulch and supervised biochar research. The board records the choice and animates the kiln. | Compare amended and control beds on two soils. Track water, pH, carbon, transport and lost mulch. A neutral outcome is possible. |
| Fire | Forecast → prior landscape decision → lightning → phased eastward spread over 35 plots → report and replay. | Model moisture, fuel continuity, ignition, wind, spotting, recovery and return of cover separately. |
| Wildlife | Annual flowers → insect activity → crop development → new flowers. | Track nesting cover and a local pollinator radius. Compare flowering gaps on two farms. |

Open Source Ecology's modular power concept inspired the shared equipment choice. A pump and a block press here are a fictional scheduling exercise. [Global Village Construction Set](https://www.opensourceecology.org/gvcs/) [Power Cube design rationale](https://wiki.opensourceecology.org/images/6/63/Power_Cube_-_Design_Rationale.pdf#page=2)

Ground cover, living roots, varied planting and lower disturbance make good subjects for a paired comparison. Biochar effects depend on the material and site. The drill does not predict real yields or teach kiln operation. [USDA soil health](https://www.nrcs.usda.gov/conservation-basics/soil/soil-health/soil-health-management) [US Forest Service](https://research.fs.usda.gov/sites/default/files/2024-05/rmrs-biochar_soil_health_web.pdf) [Utah State University](https://extension.usu.edu/planthealth/research/biochar)

The exercise is separate from the working farm. Its weather and fire spread are invented. It rewards reporting and leaving. A domestic hearth animation and carrying embers are deferred. Keep wildfire response separate from any future hearth interaction. The optional lightning charge is fantasy and is off by default. [Met Office fire weather](https://www.metoffice.gov.uk/research/climate/climate-impacts/uk-and-global-fire-weather) [Dry thunderstorm background](https://www.weather.gov/abq/clifeature2010drythunderstorms) [Scottish Fire and Rescue guidance](https://www.firescotland.gov.uk/outdoors/wildfires/how-to-report-wildfires/)

## Art direction

The buildings borrow stone courses, roof flags, mullions and the sheltered relationship of house, yard and outbuildings. The wall head is an original carving. The wildlife is stylised. Watch a kestrel alternate between hovering and gliding, or compare a hare's startle distance with the roe's. A designer can change the response radii independently of the drawings in the journal. [Yorkshire farm buildings](https://www.yorkshiredales.org.uk/uploads/documents/Traditional-Farm-Buildings-Toolkit-v4.5-Lo-Res.pdf#page=7) [Dales birds](https://www.yorkshiredales.org.uk/about/wildlife/species/animals/birds/) [Brown hare](https://www.wildlifetrusts.org/wildlife-explorer/mammals/brown-hare) [Roe deer](https://www.wildlifetrusts.org/wildlife-explorer/mammals/roe-deer)
