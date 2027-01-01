# Low Res and High Res

The [downloads](../README.md#download-and-play) contain the same game, controls and farm data in two graphics profiles. Each ZIP contains one edition. Changing the graphics setting during play leaves the edition name alone. Restarting restores the download’s starting graphics profile.

| Default | Low Res | High Res |
| --- | --- | --- |
| Graphics | Light | Full |
| 3D image | Scales with the window | Full viewport |
| Directional shadow map | 2048 | 4096 |
| Interface | Native | Native |
| Windows | x64 | x64 |
| macOS | Intel and Apple silicon | Intel and Apple silicon |

The Low Res profile sets the `low_res` feature. In Light mode it aims for 1,024,000 rendered pixels with a scale from 0.25 to 0.76 per axis. It uses shorter shadows and turns off glow, multisampling and ambient occlusion. It budgets 4 ms per frame for forecast replay. The game uses the same simulation step in both editions.

## Build from source

Open `project.godot` with Godot 4.6.2 and install its matching export templates. Press **F5** to run in the editor. To build from the project root, choose one of the four presets under **Project → Export**, or run these commands from a Mac with Godot on your path. Put builds outside the project directory.

```sh
mkdir -p ../builds
godot --headless --import
godot --headless --export-release "Mac - Low Res" "../builds/Permaculture Time - Mac - Low Res.zip"
godot --headless --export-release "Mac - High Res" "../builds/Permaculture Time - Mac - High Res.zip"
godot --headless --export-release "Windows - Low Res" "../builds/Permaculture Time - Windows - Low Res.exe"
godot --headless --export-release "Windows - High Res" "../builds/Permaculture Time - Windows - High Res.exe"
```

Keep each Windows executable next to its matching data pack. Extract the Mac ZIPs into separate folders. The public Mac apps have edition labels in Finder and use the universal template. The older `tools/macbook.sh` helper produces an Apple silicon only build for local testing.

## Check an export

Run the executable with `--headless --fixed-fps 30 --quit-after 2000 -- --verify --capture`. Check for the correct edition, the shadow map size and both gameplay pass messages. Use the game’s title screen and **Settings → Graphics** for a visual check. Try **L** on foot, then resize the window and verify the text remains clear.
