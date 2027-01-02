# Village to Megacity

One thatched hut, one vegetable patch and one dirt path: grow them into a megacity. Put two equal buildings together to get a better one, keep homes, food and work in step, and choose the character of every new street: market, garden or craft. That choice stays. Carts turn into trams, lamps come on at night, and landmarks rise behind the roofs. When the city is full of life, found the next one.

A BanianTree Games project, made with Godot 4.7.2. See [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md) for what is done and what is not.

## Play and change it
Open the folder in Godot 4.7.2 and press Play, or use a Codespace. Q, W and E build homes, food and work, Space puts equal buildings together. A switches the autopilot, S changes the speed. Drag, or use the left and right arrows, to turn the 3D view.

```bash
godot --headless --path . --import
godot --headless --path . -s tests/run_tests.gd
godot --headless --path . res://tests/smoke.tscn
```

- Rules: `scripts/game.gd`. Picture area: `scripts/stage.gd`. Screen: `scripts/main.gd`.
- Numbers: `configurations/game.json`. Texts: `localization/en.json`.
- 3D models are made by `tools/build_models.py` (Blender, `-b --factory-startup -P`) into `assets/models.bin`. Pictures for cards are cut by `tools/build_art.py`, sounds are made by `tools/build_audio.py`.
- The shared code in `addons/bt_engine` is copied from [baniantree-game-engine](https://github.com/tgopinath1992/baniantree-game-engine) by `tools/sync_engine.sh`. Do not edit it here.

Every push is tested and built in the cloud. Code and art are all rights reserved, see [LICENSE](LICENSE) and [ASSET_LICENSES.md](ASSET_LICENSES.md).
