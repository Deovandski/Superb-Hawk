# Reusable components

Components here follow "Build reusable components" in CLAUDE.md: one `.astro` file each, no imports from the
site, everything in through props or data attributes, scoped styles themed with CSS custom properties.
Copy one into another repo as is.

| Component | What it is | Used on |
|---|---|---|
| [GodotGame.astro](GodotGame.astro) | A browser game (a Godot web export or any game page) behind a press-to-play cover: nothing loads until play is pressed, then it opens in a frame with a Full screen button and a link to the game on its own. Adapted from Deovandski/Deovandski's `YouTube.astro`. | v1 and v2 pages |
| [InstallApp.astro](InstallApp.astro) | An "Install app" button for an installable site (PWA): shown only when the browser can install it right now, otherwise a short line on how (open in Chrome on Android, Share → Add to Home Screen on iPhone), and "You're using the installed app" inside the app. Copied unchanged from Deovandski/Deovandski. | Settings dialog (#1) |
| [PixelLoader.astro](PixelLoader.astro) | A full-screen cover while a page loads: a 32 × 32 pixel-art sprite under a speech bubble, drawn at build time (no image file). It lifts once the scripts have run and the fonts are in (at most 8 s), never shows without JavaScript, and only bobs without reduced motion. Copied from Deovandski/Deovandski. | Every page (in `Base.astro`, #3), with the Hawk from `src/lib/hawkSprite.ts` |
| [TerminalScreen.astro](TerminalScreen.astro) | An old computer terminal (green on black, amber headings) that types its text out fast, one character at a time; click or a key shows it all, reduced motion shows it at once, always left to right. Copied from Deovandski-repo-template. | Stats for nerds (`/debug/`, #2) |
| [PhotoViewer.astro](PhotoViewer.astro) | The one photo viewer (lightbox) for a page: every content picture, gallery button and link to an image file opens in it, with its caption and date; ‹ › between pictures. From Deovandski/Deovandski, with translatable words and dates in the page's language. | Every page (in `Base.astro`) |

## PhotoViewer

```astro
---
import PhotoViewer from './reusable/PhotoViewer.astro';
---
<!-- once, at the end of the layout's <body> -->
<PhotoViewer />
```

| Prop | Default | |
|---|---|---|
| `label` | `"Photo"` | The dialog's name for screen readers. |

What opens in it, with no extra markup:
- **any `<img>` with alt text**; ‹ › step through the other visible pictures on the page, or in the nearest `[data-zoom-group]`;
- **links straight to an image file** (they open in the viewer instead of leaving the page);
- **gallery buttons**: `<button data-gallery="name" data-full="big.webp" data-alt="…" data-date="YYYY-MM-DD">`; ‹ › step through the same gallery.

**Pictures added after the page loads** (a tab's content, a gallery, search results) need nothing extra: the viewer
watches for new pictures and links and gives them the same tab stop, "Enlarge" name and zoom cursor. Give a picture its
`alt`, and its `width` when it's small, before adding it to the page; a change to those afterwards isn't noticed.

It skips decorative pictures (`alt=""`), pictures inside links or buttons, the header and nav, maps,
pictures under 64px, and anything in `[data-no-zoom]`. `data-zoom` forces a picture on.

The caption is the alt text, then the date in the page's language: `data-date="YYYY-MM-DD"` or
`data-date-label`, else a `YYYY-MM-DD` at the start of the file name. The picture shown is `data-full`, else
the largest srcset size. Its button labels and the "Enlarge" word sit in its markup, so translations cover
them. Theme with `--photo-viewer-accent`, `--photo-viewer-bg`, `--photo-viewer-text`, `--photo-viewer-muted`
and `--photo-viewer-backdrop` (set in `src/styles/site.css`). Keyboard: Tab to a picture, then Enter or
Space; ← → move between pictures; Esc closes and returns focus.

## GodotGame

```astro
---
import GodotGame from './reusable/GodotGame.astro';
---
<GodotGame src={url('play/game.html?v=2')} title="Superb Hawk v2" poster={cover.src} hint="Hold to climb, let go to glide." />
```

| Prop | Default | |
|---|---|---|
| `src` | (required) | The game's page. A Godot web export without threads works on GitHub Pages as is. |
| `title` | (required) | On the play button, and the frame's title for screen readers. |
| `poster` | none | A picture URL for the cover. |
| `ratio` | `"5:3"` | The game's shape, `w:h`. |
| `play` | `"Play {title}"` | The play button's name for screen readers. |
| `note` | `"Loads when you press play"` | The small line under the title. |
| `fullscreen` | `"Full screen"` | The Full screen button (hidden where the browser can't do it). |
| `open` | `"Open the game on its own"` | The link to the game's page (empty: no link). |
| `hint` | none | A line under the frame, for controls. |

Theme with `--game-accent`, `--game-on-accent`, `--game-text`, `--game-muted`, `--game-width` and `--game-radius`.
After it loads, the game gets the keyboard focus. Every word is a prop, so translated pages translate it.

## InstallApp

An "Install app" button for a site that's installable (a web app manifest and a service worker). The browser fires
`beforeinstallprompt` when the site can be installed; a tiny inline script keeps that event, and the button calls its
`prompt()`. When the browser can't install it right now, a short line says how: on Android, open the page in Chrome (links
opened from WhatsApp, Instagram or Gmail land in a viewer with no install option); on iPhone and iPad, Share → Add to
Home Screen; elsewhere, which browsers can. Inside the installed app it says so. Nothing is saved.

```astro
<InstallApp />
```

| Prop | Default | |
|---|---|---|
| `text` | | Replace any of its words: `install`, `installed`, `done`, `android`, `ios`, `other`. |

Theme with `--install-accent`, `--install-ink` and `--install-muted`. Its words sit in a hidden block in its markup, so
the site's translations reach them.
