# Music and sounds

Everything here is made from plain waves by [tools/game/make_audio.py](../../tools/game/make_audio.py): each tune is written out there as notes, and the effects are shaped noise and tones. Nothing is sampled. Change a tune there and run the script again (it needs Python with numpy, and ffmpeg).

**Why not the 2014 songs?** v0.9 played "The Rest is Silence" on the menu and "Bumpandrun" in game, by Derek R. Audette (© MMX Derek R. Audette). They were licensed for the game, and the license allows using them in a production but not sharing the files themselves. A public repository would share them, so they aren't here, and `v1_menu` and `v1_game` stand in for them.

| File | Used for |
|---|---|
| `v1_menu.ogg`, `v1_game.ogg` | v1's menu and in-game music (stand-ins for the 2014 songs) |
| `v2_menu.ogg` | v2's menus |
| `v2_forest.ogg`, `v2_desert.ogg`, `v2_city.ogg` | v2's scenarios: relaxing for the forest, upbeat for the desert ("country") and the city, as the 2014 design asked |
| `v2_boss.ogg` | v2's RC helicopter boss |
| `sfx_*.ogg` | v2's sound effects from the 2014 list: munch, thud, bigger-bird screech, zap, start-up, engine, electricity, wind, rocket, mini-hawk chirps, slingshot, and a few more (shot, flap, pick-up, click, game over, challenge) |
