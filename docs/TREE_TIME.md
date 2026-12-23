# Tree age, animation and time replay

Mossbeck 0.2.21 · Godot 4.6.2

A useful design question for each new object is whether its state at a date depends on everything that happened before it. Crown size currently depends on species, starting age, starting size and calendar time. Soil water depends on rain, earlier stores, drainage, evaporation and work on the land. Treating those two cases differently saves a great deal of work.

## Where the state lives

| State | Code | What to preserve |
| --- | --- | --- |
| The 52 established trees | `render_3d/orchard.gd`, `sim/walk.gd` | Each stable root position indexes its own species and estimated starting age. Both dictionaries are in the byte snapshots. |
| Trees planted by the player | `sim/garden.gd`, `render_3d/crops.gd` | Keep the original `planted_at` minute. Ripeness and time alive are independent. The established apple at garden index zero is rendered only by the orchard. |
| Seasonal growth | `sim/tree_age.gd` | Pure function of time. Original transforms belong to the initial scene. Never replace them with the last preview's transforms. |
| Water, jobs and crop health | `sim/timeline.gd`, `sim/events.gd`, `sim/outlook.gd` | Keep the event sequence, seed and state at the pin. Replay from a compatible checkpoint. |
| Climber | `render_3d/field_camera.gd`, `render_3d/climbing.gd`, `time_walk.gd` | Save the tree, approach direction and climb progress. Rebuild the pose and fork height from the current crown. |
| Distant woodland | `render_3d/surface.gd`, `render_3d/canopy.gdshader` | One shared MultiMesh draws 35 ash trees. Calendar uniforms open and close the crowns. Background trees have no individual farm records. |

The game keeps a single farm session. Quitting starts a fresh farm next time. A pin captures the current session. Keeping a future retains its calendar and tree records. A rewind takes the calendar and records back together. A preview may temporarily show the requested date while the water simulation catches up.

## Age and size

The first day is 30 September. The calendar repeats every 365 days. For an established tree the displayed age in whole years is its stored estimate plus the number of elapsed farm anniversaries. In the HUD, a tilde marks an estimate. A newly placed tree shows elapsed time since planting, even if the player placed a mature specimen. Picking fruit preserves that time.

The original scene contained no planting dates. The opening ages are authored estimates from species, model size and a small deterministic variation by position. The initial size is unchanged. The model makes an older tree extend more slowly than a younger tree of the same species. For context on the factors used by real British forestry growth models, see [Forest Research's Forest Yield overview](https://www.forestresearch.gov.uk/tools-and-resources/fthr/forest-yield/). The game's coefficients are illustrative. No field data were fitted.

### Growing seasons as a closed-form calculation

1. Convert time to a whole day on the farm. Add `Season.START_DAY` to put January at day zero.
2. Within each year, set `u = clamp((day_of_year - 75) / 190, 0, 1)`. Smoothstep gives `s = u²(3 - 2u)`. Its slope is zero at both ends. Trees grow during the active months and rest over winter.
3. The cumulative season count is `floor(date / 365) + s - 1`. The offset makes the first September zero. At New Year, the integer part gains one as the fractional part resets from one to zero. For later plantings subtract the cumulative count at planting.
4. Let `a` be starting age, `t` elapsed growing seasons and `r` the species pace. Use `p = r / (1 + 0.021a)` and `f(t) = pt / (1 + 0.042t)`. Height multiplies by `1 + f` and width by `1 + 0.73f`. The derivative `p / (1 + 0.042t)²` decreases smoothly. The gain stays below `p / 0.042` even on very long trials.

For a fir initially estimated at 21 years, the first growing season adds about 1.6% to height. A 7 m model would gain roughly 11 cm. Repeatedly visiting a date gives the same size. Applying the multiplier to last frame's scale would introduce exponential growth and make results frame-rate dependent.

The established grove skips work when the day or cumulative season has not changed. A fresh evaluation costs O(N) for N trees regardless of the time jump. Existing plant stages, site response and vigour still determine the base size of player plantings. Their small secondary growth multiplier uses elapsed seasons since planting.

**Limits.** The new increments scale the existing models. They do not simulate branch formation, pruning, senescence, disease or competition. The farm uses initial trunk obstacles and an initial shelter map. Visual shadows move with the enlarged crown. Recomputing crop shelter from the rendered scene during a seek would let the user's viewing path change the crop result. If shelter becomes dynamic, update affected grid cells at deterministic simulation boundaries and rebuild from the restored farm date before advancing.

## Climbing geometry

Measure the local canopy bounds once at registration. Put the fork relative to terrain at `max(2.1, crown_height × scale_y - 1.74)` metres. The climbing leader stretches below the fork. The fork itself has fixed metre-scale contacts. The farmer remains 0.48 m from the axis on the approach side. The original platform is gone.

The limb solver uses the right triangle formed by half the shoulder-to-hand distance and a limb segment. For segment length L and endpoint separation d, the perpendicular bend is `sqrt(max(0, L² - d²/4))`. Project the bend direction off the limb axis and offset the midpoint. The same construction works for knees. The clamp prevents invalid roots at full reach. Large changes in body size require retuning the targets.

The side camera orbits the contact point. Goggles and first person clear a narrow sightline at the fork. The grip is a visual animation. No branch strength, fall safety or real climbing judgement is modelled.

## Why a whole-farm forecast costs more

The farm has 81 × 81 cells. The detailed simulation advances in minutes. A coarse forecast can advance to the next hourly boundary, stopping at an earlier recorded action. Queued work still uses minute steps. The daily water pass runs over the grid, while hourly weather drives growth. Totals and job order must survive rewind. See [simulation contracts](CONTRACTS.md) for the approximations.

The timeline retains up to 54 state checkpoints, including the pin. It removes closely spaced interior entries first. A backwards seek restores the latest checkpoint at or before the target and replays forward. Memory for snapshots is bounded by their count times their individual size. The action log and individual snapshot size can grow. New systems should measure those separately.

Each seek call gets a soft wall-clock budget of 8.5 ms, or 4 ms in lighter graphics mode. At least one pulse runs per call. The final pulse can exceed the budget. Lowering it yields more often and may take more displayed frames to reach the target. The simulated pulse size stays unchanged, so machine speed does not change the outcome.

## Reproduce the measurements

Run from the project root with the Godot executable on PATH.

```sh
godot --headless --import
godot --headless --script res://tests/tree_time.gd
godot --headless --script res://tests/forecast.gd
godot --headless --script res://tests/controls.gd
```

For rendered checks, set SHOT to a writable folder. Run `godot --fixed-fps 30 -- --capture --branches`. Repeat with `--woods` and `--fell`. These exercise contact points, orbit, goggles, both firs, mixed woodland, thaw and rewind. Fixed-frame capture is unsuitable for measuring interactive frame rate.

### One development run on an Apple M4 Pro

Godot 4.6.2, headless. The tree probe discarded 50 warm-up calls and measured 1,000 alternations. The farm test started a fresh year forecast under each budget. Rendering and display waits were excluded.

| Work | Median | 95th percentile |
| --- | ---: | ---: |
| Same-day tree cache hit | below timer resolution | 1 µs |
| 52 trees, one-year jump | 19 µs | 22 µs |
| 52 trees, ten-year jump | 18 µs | 26 µs |

| Replay setting | Batches | 95th percentile | Longest | Total elapsed in test |
| --- | ---: | ---: | ---: | ---: |
| Standard | 93 | 10.84 ms | 11.22 ms | 963 ms |
| Light | 183 | 5.43 ms | 5.64 ms | 953 ms |

The two finished farm snapshots matched byte for byte. The standard test held 54 snapshots totalling 20,796,260 bytes, about 19.8 MiB of payload. This excludes container overhead, the action log, the renderer and assets. Timings vary. These results do not establish performance on an older computer or a densely planted farm.

## When adding interacting objects

* Give movable or replaceable objects persistent IDs before allowing two generations of tree to occupy one coordinate. Save birth time and changes such as planting, felling and pruning in event order.
* For local interactions, index nearby objects by grid cell. A naive all-pairs loop over 10,000 objects checks 49,995,000 pairs. Query only cells within the interaction radius, then compare squared distances. Sort simultaneous decisions by stable ID. Test unusually crowded cells as well as sparse ones.
* Keep visual sway on the GPU. Simulate consequential wind damage on the farm clock and record its seed. Camera visibility must never decide which plants receive water.
* Before changing pulse size, test interventions just before and after a boundary. Compare the same seed and event log after direct playback, scrub, rewind and commit. Check the water ledger as well as the final snapshot.
* Profile total frame time, largest simulation slice and memory on the slowest available target. A fast tree update cannot compensate for excessive overdraw, too many shadow casters or a costly daily water pass. If that pass dominates, partition its work and publish one complete day atomically.
