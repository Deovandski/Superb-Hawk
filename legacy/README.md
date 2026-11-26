# Superb Hawk, the 2014 original (v0.9)

This folder keeps the original Superb Hawk, as it was handed in at the end of the class, for history. Nothing here is built or changed by the website or the Godot ports; they keep their own copies of what they use.

## The story

Superb Hawk began in spring 2014 as a group project for **CSCI 313** at **North Dakota State University**. A team of four students, "The C Team", made it in four short iterations (February to May 2014) with **XNA Game Studio 4.0** for **Windows Phone 7.1/7.8**, plus a Windows version for teammates who couldn't run the phone tools. Deovandski led the team, merged everyone's work into each version and kept the Windows version going. At the end of the class he took full ownership of the game, with the plan to bring a v1.0 with more backgrounds, obstacles, power-ups and challenges to the Windows Phone Store in July 2014. That v1.0 never shipped; [v2](../game/v2) on the website is that plan finished in 2026.

The pitch, from the design document: *"Superb Hawk is an infinite running platform where the player controls the height of the main character Hawk while it flies around eating birds and avoiding obstacles."* Catch phrase: *Hawk! Hawk! Superb Hawk.* Inspirations named there: Flappy Bird (the scrolling background) and Jetpack Joyride (food as currency).

## What's here

| Path | What it is |
|---|---|
| [Superb Hawk_WGV - v0.9 (Windows game version)/](<Superb Hawk_WGV - v0.9 (Windows game version)>) | The Windows version of v0.9: the Visual Studio 2010 solution, the C# source, and every sprite, background, menu picture and font description the game loads. The Godot ports start from this copy. |
| [Superb Hawk - v0.9 (Windows Phone version)/](<Superb Hawk - v0.9 (Windows Phone version)>) | The Windows Phone version of v0.9: the solution, the C# source (the same code apart from touch input and how low Hawk can fly) and the phone app project. Its content files are the same as the Windows version's, so they aren't repeated. |
| [docs/](docs) | The poster (May 2014), the first game logo, the class project banner, the v0.9 screenshots from the final report, and [ORIGINAL-DESIGN.md](docs/ORIGINAL-DESIGN.md): the design document and the change log, summarised. |

### How the code is laid out

- `Game1.cs`: the game states (main menu, tutorial, playing, game over), menu buttons and music.
- `Managers/SpriteManager.cs`: spawns obstacles and food by scenario, moves them, checks collisions, raises the difficulty.
- `Managers/BackgroundManager.cs`: Deovandski's "multiple background" algorithm. Two lists of 800-pixel backgrounds take turns; a scenario repeats 2, 4 or 6 times before another one is picked.
- `Managers/HUDManager.cs`: score, stamina bar and the debug text (it started as `UserInputCounter.cs`).
- `Managers/Sprites/`: `Sprite`, `AutomatedSprite` (obstacles and food) and `UserControlledSprite` (Hawk).
- `cButton.cs`: the pulsing menu buttons.

The C# files open in Visual Studio 2010 with the Windows Phone SDK 7.1 (XNA 4.0). They don't build with today's tools, which is why the game was ported to Godot instead.

## What was left out, and why

- **People's names.** The owner asked that team members' names, and documents about them, stay out of this public repository. The only change made to any file kept here: the lines that listed the team members by name in each source file's header comment were removed. Left out for the same reason: the legal agreements, status reports, individual design reviews, the final report's team evaluation, and the iteration spreadsheets.
- **The music.** v0.9 played "The Rest is Silence" (menu) and "Bumpandrun" (in game) by Derek R. Audette (© MMX Derek R. Audette), under a license bought for the game. That license allows using the songs in a production but not sharing the files themselves, so the MP3s are not in this repository, and the ports play new stand-in tunes instead.
- **Build output and machine files.** `bin/`, `obj/`, `.suo`, `.user`, `.cachefile` and `Thumbs.db` files, the compiled `.xap`, and the Visual Studio and Windows Phone SDK installers.
- **Older versions and prototypes.** The v0.2 to v0.8 zips, prototypes, lab assignments and example games, the announcement videos and the presentation. They repeat what v0.9 has, are very large, or show people.

## Playing it

- [v1 on the website](https://deovandski.github.io/Superb-Hawk/v1/) is this v0.9, ported to Godot as it was (code in [game/v1](../game/v1)).
- [v2 on the website](https://deovandski.github.io/Superb-Hawk/v2/) is the game the 2014 design asked for (code in [game/v2](../game/v2)).
