# AI Disclosure

This repository was built with an AI assistant, **Claude** (by Anthropic), working from Deovandski's originals and direction. This page says plainly which parts are human work, which parts the AI wrote, and how the two fit together. Keep it up to date as the project grows.

## The short version
- **The ideas and the originals are human-made.** Superb Hawk itself (the 2014 game, its design document, its sprites, backgrounds, menus and code) was made in 2014 by The C Team, a student group led by Deovandski Skibinski Junior, who owns the game. It is kept as it was in [legacy/](legacy).
- **No AI-generated images.** Every picture in the games is either a 2014 original or drawn by code the AI wrote (flat shapes: the fence, drone, hunters, kids, wind, power-up badges, clouds and hills). The website's screenshots are taken from the running games.
- **Some things are AI-written, and they're labeled.** Both Godot ports (v1 translates the 2014 C# class by class; v2 is new code that follows the 2014 design), the new music and sound effects (written as notes and waves in code, not generated audio), the website's code and its text, the build and test tools, and the docs, including the summary of the 2014 design.
- **The translations are AI-written, and every translated page says so.** The website is offered in Chinese, Japanese, Portuguese, Spanish, Arabic, Korean, Malay, Thai, German, Vietnamese, Italian, French, Hindi and Indonesian. Claude translated the English ahead of time (not machine translation on the fly), following the author's rules: names are written by sound, never translated. Each translated page carries a banner saying it was AI-translated from the original, with a link to the English. English is the source; if a translation and the English disagree, the English wins.
- **A human decides.** Deovandski directs the work, sets the rules and chooses what gets committed.

## Attribution statement
Modeled on the questions in IBM's [AI Attribution Toolkit](https://www.research.ibm.com/blog/AI-attribution-toolkit) (what AI was used, what it contributed, how much humans shaped it, and who is accountable):

> **AI system:** Claude, a large language model by Anthropic, used as an assistant with access to the repository files and the 2014 project folder (November 2026).
> **Human contribution:** the 2014 game, its design document and all of its art (The C Team, led by Deovandski); the direction for 2026 (keep the original, port it as v1, finish the design as v2); the rules; review and approval of every commit.
> **AI contribution:** choosing what to keep from the 2014 folder and removing names; porting v0.9 to Godot; designing and coding v2 from the 2014 design document; composing the music and sounds in code; drawing the missing obstacles and icons in code; the website, tests and workflows; the docs.
> **Human modification:** Deovandski reviews and requests changes.
> **Accountability:** Deovandski Skibinski Junior.

## File by file

| Path | Where it comes from | What the AI did |
|---|---|---|
| [legacy/](legacy) | The 2014 v0.9, by The C Team. | Picked the files to keep, removed the team members' names from the source headers, and removed location (GPS) data from the metadata of one photo, `MainMenu.JPG`, without touching the picture (the only two changes), and wrote [legacy/README.md](legacy/README.md) and [legacy/docs/ORIGINAL-DESIGN.md](legacy/docs/ORIGINAL-DESIGN.md) (a summary of the 2014 design document and change log). |
| [game/v1/](game/v1) | The 2014 C# code in legacy/. | **Ported by the AI** to GDScript, class by class, keeping the numbers and the order of steps. |
| [game/v2/](game/v2) | The 2014 design document's lists (obstacles, power-ups, market, challenges, boss, sounds). | **Designed and written by the AI**, including the tuning (speeds, costs, targets) the 2014 document left open, and the art drawn in code (`art.gd`). |
| [game/original/](game/original) | Copies of the 2014 pictures. | Copied unchanged. |
| [game/audio/](game/audio), [tools/game/make_audio.py](tools/game/make_audio.py) | New. | **Composed by the AI** as notes and waveforms in code. |
| [game/fonts/](game/fonts) | Liberation Sans, DejaVu Sans Mono, Archivo Black, Fira Sans (free fonts). | Chosen and copied with their licenses. |
| [game/tests/](game/tests), [game/boot.gd](game/boot.gd), [game/export_presets.cfg](game/export_presets.cfg) | New. | Written by the AI. |
| [src/](src) | Facts from the 2014 originals; the template's layout. | Designed and coded the pages and the `GodotGame` component (adapted from Deovandski/Deovandski's `YouTube.astro`). The Stats for nerds page (`/debug/`) and its `TerminalScreen` come from Deovandski-repo-template, with a Game section added. The site's text is AI-written from the originals. Screenshots in `src/assets/screens/` were taken from the running games. |
| [src/lib/hawkSprite.ts](src/lib/hawkSprite.ts), [tools/game/hawk_sprite.py](tools/game/hawk_sprite.py) | The wings-up frame of the 2014 Hawk sprite sheet. | Shrunk by a script the AI wrote to 32 × 32 pixel art for the loading screen, keeping the drawing's own colours. Nothing drawn by hand. |
| [public/icons/](public/icons), [public/icon.svg](public/icon.svg) | A frame of the 2014 Hawk sprite. | Made into app icons by the AI. |
| [tools/](tools) | `i18n.ts` is a TypeScript port of [HusbandOutWorld's](https://github.com/Deovandski/HusbandOutWorld) `tools/i18n.py`. | Written by the AI. |
| [public/link-preview.jpg](public/link-preview.jpg) | A screenshot of v2. | Laid out by the AI in HTML and CSS (`tools/link-preview.html`). |
| [content/i18n](content/i18n) | The website's English. | **Translated by the AI**, segment by segment. Name spellings in each `glossary.json` follow the author's rule (by sound, never translated) and match HusbandOutWorld's. |
| [.github/](.github) | The workflows of Deovandski's other repositories, and sinoi-the-fisherman's Godot export. | Written by the AI. |
| [README.md](README.md), [CLAUDE.md](CLAUDE.md), [docs/](docs), [PRIVACY.md](PRIVACY.md), [SECURITY.md](SECURITY.md), this page | Patterns from Deovandski's other repositories. | Written by the AI, from [Deovandski-repo-template](https://github.com/Deovandski/Deovandski-repo-template). |

## Contributing
PRs are welcome, with or without AI help. If you used AI for a contribution, say so in the PR description and add a line to the table above.

Every issue, pull request or suggested code from anyone other than Deovandski is flagged (the `needs-deo-interview` label) for him to talk with you first. Nobody, human or agent, runs its code until he has reviewed and approved it.

© Deovandski Skibinski Junior.
