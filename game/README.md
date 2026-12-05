# The game (Godot 4.7)

One Godot project with both versions of Superb Hawk:

| Folder | What it is |
|---|---|
| [v1/](v1) | Superb Hawk v0.9 (May 2014), ported from XNA as it was. One file per 2014 class: `game1.gd` (Game1.cs), `sprite_manager.gd`, `background_manager.gd`, `hud_manager.gd`, `sprites.gd`, `c_button.gd`, and `statics.gd` for the fields the classes shared. The game ticks every 60 ms, like the original. |
| [v2/](v2) | The full game from the 2014 design: `main.gd` (menus, Hawk Market, challenges, tutorial, credits, game over), `world.gd` (one flight), `data.gd` (every number and list in one place), `art.gd` (things drawn in code), `audio.gd`, `save.gd` (progress, on this device only). |
| [original/](original) | Copies of the 2014 sprites, backgrounds and menu pictures the games load, from [legacy/](../legacy). Godot can only load files inside its project, so this copy can't be avoided; if a 2014 picture ever changed in `legacy/` (it shouldn't), copy it here too. |
| [audio/](audio) | Music and sounds, all made by [tools/game/make_audio.py](../tools/game/make_audio.py). See [audio/README.md](audio/README.md). |
| [fonts/](fonts) | Free fonts, with their licenses. See [fonts/README.md](fonts/README.md). |
| [tests/](tests) | Headless tests (run in CI) and `shots.tscn`, which plays a script of taps and saves screenshots. Not exported. |
| `experimental_banner.gd` | The "Experimental stuff!" banner on both main menus (#7). Deo's words, one copy for both games (the top of the repo's README repeats them). In v1 it's a port extra, like the Back key. |
| `boot.gd` | Picks the version: `game.html?v=1` or `?v=2` on the web, `-- --v=1` / `-- --v=2` on a desktop, else a small chooser. |

## Run, test, export

You need [Godot 4.7](https://godotengine.org) (the standard build, not .NET).

- **Run:** open `game/project.godot` and press F5, or `godot --path game -- --v=2`.
- **Test:** `godot --headless --path game -s res://tests/test_v1.gd` and `godot --headless --path game res://tests/test_v2.tscn`.
- **Screenshots:** `godot --path game res://tests/shots.tscn -- --scene=res://v2/main.tscn --plan=v2 --out=/tmp/shots` (add `--invulnerable` for a long flight). Use `xvfb-run` on a machine with no screen.
- **Web export:** `mkdir -p public/play && godot --headless --path game --export-release "Web" ../public/play/game.html`, then `npm run build` and `npm run preview` from the repository root. CI does this on every push to `main`; `public/play/` is never committed.

The web export has no threads, so it runs on GitHub Pages without special headers. Both versions share one engine (`game.wasm`, about 10 MB to download) and one data pack (`game.pck`, about 4 MB), so a visitor who plays both downloads them once.
