# Superb Hawk

[![Group](https://raw.githubusercontent.com/Deovandski/Superb-Hawk/badges/group.svg)](https://github.com/Deovandski/Repo-Badges#who-uses-it) [![Tests](https://raw.githubusercontent.com/Deovandski/Superb-Hawk/badges/tests.svg)](https://github.com/Deovandski/Superb-Hawk/actions/workflows/ci.yml) [![Coverage](https://raw.githubusercontent.com/Deovandski/Superb-Hawk/badges/coverage.svg)](https://github.com/Deovandski/Superb-Hawk/actions/workflows/ci.yml)

> [!WARNING]
> **Experimental stuff!** Deo is archiving his game dev learning in public: humble, failure-driven, and kept for good.

*Hawk! Hawk! Superb Hawk.* A young hawk leaves the nest and has to eat or starve: hold to fly up, let go to glide, catch the small birds and dodge everything else.

**Play it in your browser:** https://deovandski.github.io/Superb-Hawk/

Superb Hawk began in spring 2014 as a group project ("The C Team") for the CSCI 313 class at North Dakota State University, made in C# with XNA Game Studio 4.0 for Windows Phone. Deovandski led the team and took full ownership of the game when the class ended. In 2026 it came back in three parts:

| | What it is | Where |
|---|---|---|
| **The 2014 original** | v0.9 as it was handed in: source, sprites, backgrounds, poster and a summary of the design document. Kept for history and never changed (team members' names were removed at the owner's request). | [legacy/](legacy) · [page](https://deovandski.github.io/Superb-Hawk/original/) |
| **v1** | v0.9 ported from XNA to Godot as it was: the same numbers, the same order of steps, the same quirks. | [game/v1/](game/v1) · [play](https://deovandski.github.io/Superb-Hawk/v1/) |
| **v2** | The game the 2014 design document planned: hunger and food, hunters, power grids, wind, seven power-ups, the Hawk Market, challenges and an RC helicopter boss. | [game/v2/](game/v2) · [play](https://deovandski.github.io/Superb-Hawk/v2/) |

## Repository layout

```
legacy/                the 2014 v0.9 (Windows and Windows Phone versions) and its docs; never changed
game/                  one Godot 4.7 project with both versions (game.html?v=1 or ?v=2)
  v1/                  the 2014 code, ported class by class
  v2/                  the full game
  original/            copies of the 2014 pictures the games load
  audio/ fonts/        new music and sounds (made in code), free fonts
  tests/               headless tests and a screenshot script
src/                   the website (Astro + TypeScript): home, v1, v2 and the original
  components/reusable/ GodotGame (press-to-play game frame), PhotoViewer
public/play/           the game's web export, made by CI (not committed)
tools/game/            make_audio.py: writes every sound in game/audio/
content/i18n/          the website's translations
```

## Build and run

- **The game:** [Godot 4.7](https://godotengine.org). Open `game/project.godot` and press F5. Tests, screenshots and the web export: [game/README.md](game/README.md).
- **The website:** Node 22. `npm ci`, then export the game into `public/play/` (see game/README.md), then `npm run check`, `npm test`, `npm run build` and `npm run preview`.
- **Deploy:** every push to `main` runs the game tests, exports the game and deploys the site to GitHub Pages ([.github/workflows/pages.yml](.github/workflows/pages.yml)).

The website itself follows [Deovandski-repo-template](https://github.com/Deovandski/Deovandski-repo-template): 15 languages translated ahead of time, a Settings gear, `llms.txt` for AI tools, and an installable app. Rules for working on it are in [CLAUDE.md](CLAUDE.md).

## Who made it

The 2014 game was made by The C Team for CSCI 313; Deovandski led it and owns it. The 2026 Godot ports, the website and the new music and art were built with Claude (Anthropic) under Deovandski's direction ([AI disclosure](AI-DISCLOSURE.md)).

Brought to you by Deovandski, author of the [#HusbandOutWorld](https://github.com/Deovandski/HusbandOutWorld) series and CEO/Founder of Wizard Deo Solutions.

## License

- Code (the website, the ports, the tools): [MIT](LICENSE).
- The 2014 game's art and documents, the fonts, and the music that isn't here: see [LICENSE](LICENSE) for what isn't covered.
- [Privacy](PRIVACY.md) · [Security](SECURITY.md)
