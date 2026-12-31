# Privacy

## The website

The website at https://deovandski.github.io/Superb-Hawk/ has no cookies, no analytics and no ads. Everything on it runs in your browser; nothing you type is sent anywhere. The site is hosted on GitHub Pages, so [GitHub](https://docs.github.com/site-policy/privacy-policies/github-general-privacy-statement) sees your IP address when it sends you the page.

The Settings menu (the gear, top right) saves your Language and Text size choices in your browser's local storage, under the key `Superb-Hawk-site`, so they are remembered next time. They never leave your device; clearing the site's data removes them.

**Stats for nerds.** The debug page (Settings › DEBUG, `/debug/`) shows what your browser tells the page about itself: browser and device, screen, storage use, connection, page timings. It reads this only to show it to you on that page. Nothing is saved and nothing is sent anywhere; the page only asks this website for its build file (`stats.json`) and times three small requests to it.

**Offline copies.** So the site (and the app, if you install it) opens without a connection, a service worker saves copies of the home page and of every page you open, with their styles, scripts and fonts, in your browser's Cache Storage. Images and anything from other websites are never saved. The copies stay on your device and are never sent anywhere; clearing the site's data removes them.

**Master reset.** Settings › **Master reset** removes everything above from the browser at once: your settings and the offline copies. It asks first. Your progress in v2 stays: the **Reset saved progress** button on its Credits screen removes that. It touches nothing that Deovandski's other websites saved, and nothing is sent anywhere.

The website is also offered in other languages. Those versions were translated ahead of time by AI (Claude) from the English original and say so in a banner at the top.

## The games

**v1** (the 2014 game) saves nothing.

**v2** saves your progress in this browser only (Godot's `user://` folder, which the browser keeps in IndexedDB), in one file, `superb_hawk_v2.json`, with:
- your best score and best distance, and how many flights you've flown;
- the food in your food bank, the Hawk Market upgrades you've bought, and any power-ups you've bought for your next flight;
- which challenges you've finished, and the kinds of obstacles you've flown into (for the "every kind of obstacle" challenge);
- your music and sound switches, and whether you've seen the tutorial.

It never leaves your device. The **Reset saved progress** button on v2's Credits screen erases it, and so does clearing the site's data.

**Sharing a score** (v2's Game Over screen) opens your device's own share sheet, or copies the text and a link to the clipboard when there isn't one. The game sends nothing anywhere itself; what happens next is up to you and the app you pick.

The games load only from this website: no fonts, scripts or trackers from anywhere else.

Questions: open an [issue](https://github.com/Deovandski/Superb-Hawk/issues).

Copyright (c) 2026, Deovandski Skibinski Junior.
