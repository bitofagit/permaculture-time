# How Mossbeck accounts for the rain

## Scope and ownership

Flight 1 is a single fictional Yorkshire hill. The player predicts, observes and replays. It is a simplified teaching model. It cannot predict flood depth on a real property or specify how to build drainage. The field, weather and absorption rates are authored for legibility. No real-site measurements were used.

| Owner | Responsibility |
| --- | --- |
| sim/valley.gd | Authoritative height, clay mask, path and sample address |
| sim/rain_field.gd | Fixed-step water transfers, accumulated stores and per-patch records |
| sim/walk.gd | Walk clock, helper path, scoring and the three session stamps |
| render_3d | Ground and water meshes, camera, walkable area, actors, flag, goggles and asset import |
| physics_juice | Weather, wildlife and visual tracers derived from the latest flows |
| audio | Loops, effects and the location of nearby flowing water |
| main.gd and ui/ | Input, clock dispatch, readouts and drawing |

No camera, animation, sound, file or wall clock is read by RainField. The current walk controller queries the scenery for collisions. Those collisions, the helper and the predictive flag have no effect on water. The worker is a walking companion this week. There is no persistent save, worker job, excavation or backwards stepping yet. The journal is session-only.

## Units and time

The 81 × 81 samples represent 6,561 square metres. X increases eastward and Z southward. The low boundary at Z = −40 is open. Other edges are closed. Elevation is in metres above an arbitrary local datum, stored as integer micrometres for head comparisons. A whole micrometre over one square metre equals one millilitre. Divide a local volume by 1,000 for depth in mm. Divide a field total by 6,561,000 for average depth in mm.

192 steps at 0.25 seconds of playback give a 48-second event at 1×. Rain falls for 144 steps and drains for another 48. The time is compressed. The rainfall schedule gives 37.147 mm everywhere. Each step adds rain, takes a limited amount into soil and then routes excess downhill. The synthetic absorption limit ranges from 27 to 202 mL per step by clay cover. It is a cumulative sink with no saturation, evaporation or return flow.

Each wet cell selects the lowest hydraulic head among itself and its four orthogonal neighbours. The transfer is capped at about three quarters of available water and half the positive head difference. Integer rounding is deterministic. An independent next buffer receives transfers before the grid swaps. The open row exports remaining water after infiltration. There is no diagonal flow or sediment transport. The visible trees and buildings have no canopy or roof catchment in this version.

## Regression baseline

| Store at step 192 | mL | Share of input |
| --- | ---: | ---: |
| Input | 243,721,467 | 100.0% |
| Absorbed into soil | 168,808,649 | 69.3% |
| Still on the surface | 41,500,226 | 17.0% |
| Passed the low boundary | 33,412,592 | 13.7% |
| Unaccounted | 0 | 0.0% |

At every step, input equals absorbed plus remaining surface plus exported. Flow is a last-step transfer. Transport counts repeated movements through a square. Neither is another store. The highest peak is 1,277.053 mm at X = 2, Z = −5. A patch receives water from neighbours, so its peak can exceed the field's rainfall depth.

## How the flags work

Pool takes precedence if peak depth reaches 100 mm. Otherwise Runoff applies when absorption is less than half the direct rain or outgoing transfers exceed 40 L. The rest earn Soak. These are game thresholds, and a patch can experience several processes. A stamp remembers the latest representative location for that category. R repeats from zero water at the same flag. N clears the storm and keeps stamps. F changes the step rate without changing rainfall.

Gold contours are interpolated from the landscape at one-metre intervals. A blue arrow uses the latest transfer direction or the local downhill gradient where no water is moving. The shaded surface, ripples and tracer flecks make thin flows easier to see. The measurement at the centre ring comes from the nearest simulated square. The graphic is interpolated between squares and exaggerates very shallow films.

## Before Flight 2

Ask a fresh player to point out a runoff route before showing the goggles. Record whether the slope, bare clay, moving flecks or sound helped them. Fix any obstruction to judging depth or aiming first. Keep the unchanged storm as a control. Define an explicit ruleset, a serialisable worker and a reversible record of soil edits before adding a job. Test 120 steps forward, 60 back and 60 forward against the same state, resources and water budget.
