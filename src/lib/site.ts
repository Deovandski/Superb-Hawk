// Shared helpers for pages and components.
import config from '../../site.config.json' with { type: 'json' };

export const site = config;

// One source for what the site says about itself. Pages, the layout and the app manifest read these; don't type them
// again anywhere (see "One source" in CLAUDE.md). `npm run init -- <repo> --name "…"` fills in SITE_NAME.
/** The site's name: header, home page, browser tab and installed app. */
export const SITE_NAME = 'Superb Hawk';
/** One or two sentences: the home page's description for search engines and link previews, and the app's. */
export const SITE_DESCRIPTION =
  'Superb Hawk, a 2014 college game about a hungry young hawk, brought back to play in the browser: the original as it was (v1) and the full game its design asked for (v2).';
/** What a shared link shows (LinkedIn, WhatsApp, Discord…): a 1200 × 630 picture in public/, made from
 *  tools/link-preview.html, and its description. */
export const LINK_PREVIEW = { src: 'link-preview.jpg', alt: SITE_NAME };
/** Browser bar and app colour: the icon's background. CSS can't import this, so --night in site.css repeats it. */
export const THEME_COLOR = '#0e131c';
/** localStorage key for Settings. Base.astro puts it on <html data-store>, where its inline script and
 *  src/scripts/settings.ts both read it. */
export const STORAGE_KEY = 'Superb-Hawk-site';

/** The base path without a trailing slash: "/Superb-Hawk", or "" at a domain root. */
export const BASE = (config.base || '').replace(/\/$/, '');

/** A link inside the site: url('v2/') -> "/Superb-Hawk/v2/". tools/i18n.ts moves these into each language. */
export function url(path = ''): string {
  return `${BASE}/${path.replace(/^\//, '')}`;
}

/** The repository on GitHub, for "source" and "issues" links. */
export const REPO_URL = 'https://github.com/Deovandski/Superb-Hawk';

/** The header menu (NavMenu in Base.astro). Superb Hawk keeps the header to the name and the Settings gear (Deo's
 *  choice): the list is empty on purpose, so there's no menu, and pages link to each other instead. */
export const NAV: { href: string; label: string }[] = [];

/** Is this menu link the page you're on? A link to a page matches that page and the pages under it; the home link only
 *  matches the home page. Links to a #section or another site never do. */
export function isCurrent(href: string, pathname: string): boolean {
  if (href.includes('#') || /^[a-z]+:/i.test(href)) return false;
  const path = (p: string) => p.replace(/\/?$/, '/');
  return path(href) === url() ? path(pathname) === url() : path(pathname).startsWith(path(href));
}
