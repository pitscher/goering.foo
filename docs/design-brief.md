# Design brief

Confirmed by the owner on 2026-12-25; the link preview and the descriptions on 2026-12-27.

## Position and voice

- The landing page is the door to the owner's tools for admins and developers and nothing more. Why: people bookmark it to reach a tool.
- At launch the list holds Pasta, open, and QRGen, planned. The bracketed private row in the artboards comes with the first private tool. Why: the page names only what exists or is planned.
- The voice is Pasta's: plain, short and exact, without exclamation marks, marketing, jokes or "we"; only the Not found page plays with its words. The page is in English only, with American spelling. Why: the tools share one voice, and the owner asked for a playful error page.
- The artboards hold the page's words, except the privacy text and these: the titles `goering.foo: tools for admins and developers`, `goering.foo: Imprint`, `goering.foo: Privacy` and `goering.foo: Not found`; and `1 tool`, `2 tools`, which a screen reader hears while the list narrows. Why: search engines and screen readers need them.
- The descriptions of the pages (`docs/tech-brief.md`, Search engines and link previews): the start page's is its lead, `Every tool runs on its own subdomain of goering.foo. Bookmark this page to reach all of them.`; Imprint's is `goering.foo is a private project and not a paid service.`; Privacy's is `goering.foo sets no cookie, runs no analytics and loads nothing from another site.` Why: the owner's decision; the start page's old description began with the headline, which a link preview already shows as its title.
- In a link preview the title is the page's headline, `Tools for admins and developers.`, `Imprint` or `Privacy`, and the site's name stands beside it; the titles in the browser's tab stay as they are. Why: the owner's decision; Apple asks to keep the site's name out of a preview's title (https://developer.apple.com/documentation/technotes/tn3156-create-rich-previews-for-messages).

## Logo

- The logo is Brackets: two angle brackets around a mint knot on a dark tile, in the same colours in both themes. On the dark ground the tile measures only 1.23:1; the brackets (12.08:1 on the tile) and the knot (9.22:1) carry the mark there. Why: the owner's pick of five directions; WCAG sets no contrast bar for a logo.
- `icon.svg` is four basic shapes without text. Why: it must read at 16 px.
- `logo.svg` and `logo-dark.svg` are the icon and the name in JetBrains Mono Bold, as outlines. Why: an SVG shown as an image loads no font.
- The picture of the link previews (`docs/tech-brief.md`, Search engines and link previews) is the icon alone, 384 px square, in the middle of the light ground. The tile measures 14.52:1 on that ground. Why: the owner's pick of five directions, against the recommendation of the brackets grown to the picture's edges on the dark ground; an app that cuts the picture to a square leaves the icon whole.
- The picture's alternative text is `The logo of goering.foo: a dark tile with two angle brackets around a mint knot.` Why: it says what is in the picture and is no caption, as the Open Graph protocol asks (https://ogp.me/).
- `favicon.ico` (32 px), `apple-touch-icon.png` (180 px, opaque, without the tile's round corners) and `link-preview.png` (opaque) are the only raster files. Why: nothing needs another one yet.

## Colour and type

- The colours are Pasta's, light / dark: ground #FAFAF9 / #141210, surface #FFFFFF / #1D1A18, divider #E7E4E1 / #2E2A27, edge #8A827B / #776F68, text #1C1917 / #F3F1EF, quiet text and links #645D57 / #A59E97, mint #047857 / #34D399, label on mint #FFFFFF / #052E21, rose #C2255C / #FF9BB5. Why: the tools share one look.
- Text measures 16.74:1 / 16.59:1 on the ground and 17.49:1 / 15.36:1 on the surface; quiet text 6.20:1 / 7.06:1 and 6.47:1 / 6.54:1. On hover a link takes the text colour, and so does the address in an open tool's row. Why: WCAG AA asks 4.5:1 for text.
- The edge of the field, the selected row, a key cap and the pressed theme button measures 3.62:1 / 3.79:1 against the ground and 3.78:1 / 3.51:1 against the surface. The divider (1.21:1 / 1.31:1), also round the theme picker and the effects' control, is decoration. Why: WCAG AA asks 3:1 for interface parts.
- Mint marks the main action and the focus, 5.25:1 / 9.72:1 on the ground. The button's label has 5.48:1 / 7.70:1, on hover (#086A4D / #51D8A6) 6.61:1 / 8.26:1, pressed (#0B5C44 / #6DDCB3) 7.99:1 / 8.83:1. Why: one colour says "press here".
- Rose marks what is gone: the four marks on the Not found page, 5.42:1 / 9.44:1. Why: Pasta's meaning of rose.
- Only the fireworks use colours as decoration. At full strength (opacity 0.85) a dot measures on the ground: mint 3.96:1 / 7.25:1, rose 4.36:1 / 7.06:1, gold (#9C6A00 / #DFB344) 3.45:1 / 7.14:1, blue (#1F66C1 / #7CB4FF) 4.07:1 / 6.60:1, violet (#7C45BE / #C4A1FF) 4.31:1 / 6.66:1, the neutral sparks in the edge colour 2.86:1 / 3.07:1. Why: the owner asked for more colours there.
- The theme follows the device; the picker overrides it, and the browser remembers the choice. Why: as Pasta has it.
- A tool's state has a glyph and a word, never colour alone. Why: WCAG 1.4.1.
- The page is set in JetBrains Mono at 400, 500 and 700, served by goering.foo itself. Text is 16/24 and small text 14/20; the field's text 20/28, on the phone 16/24; a headline 28/36, on the phone 20/28; a group headline 20/28, on the phone 16/24; the headline of the Not found page 48/56, on the tablet 32/40, on the phone 20/28. Why: the family's type, and no request goes to a third party.
- The glyphs follow Lucide, some with its geometry. Its notice is in `THIRD_PARTY_NOTICES.md`: ISC License, Copyright (c) 2026 Lucide Icons and Contributors; its icons from Feather MIT, Copyright (c) 2013-2023 Cole Bemis. Why: both licences ask for it.

## Pages

- The approved artboards are in `docs/design/pages/` and on the canvas `goering.foo design`, at the widths 375, 768 and 1920 px. They set words, structure and sizes; where one differs from this brief, the brief wins. Why: `/work` builds from both.
- The link preview is no view and has no widths: `Link-Preview` is the picture, and `Link-Preview-Cards` shows it as a card in a light and in a dark app with the words of the three pages. The cards imitate no app. Why: a preview is one picture beside words that each app sets in its own type.
- Four views are drawn in light and dark at the three widths: the start page (`C-Prompt`), Imprint, Privacy, Not found. Why: every view must look right on phone, tablet and desktop.
- States of the start page: a name typed, no match, without JavaScript and each stopped effect are drawn once, at 1920 in light. Each running effect is drawn at 1920 in light and dark and at 375 in light, the fireworks also at 768 in light. The build derives the other forms. Why: the owner's decision; the four views show how the parts change with width and theme.
- The start page is one field with the tool list under it. When it opens, the first open tool is selected and the cursor is not in the field. Why: the owner's pick of five directions; a phone must not open its keyboard.
- `/` puts the cursor in the field; typing narrows the list by name and selects the first open match; Up and Down move the selection between open tools; Enter opens the selected one; Esc clears the field and a second Esc leaves it. Letters typed outside the field do not go into it. Why: the owner's decision; the browser keeps its own search while typing.
- Planned and private tools are text, never a link, never selected. Why: there is nothing to open.
- While the list narrows, its place keeps the height of the full list (192 px in the artboards are three rows). When no tool matches, one line takes the list's place, a screen reader hears it, and the key hint stays. Why: nothing else on the page moves.
- Key caps and the key hint are for devices with a keyboard; the tablet and phone artboards leave them out. Why: a touch screen has no such keys.
- Without JavaScript the page is the headline, the lead and the list, with the theme picker as drawn, and no row looks selected. Why: the list must work alone, also for search engines.
- When a view is taller than the window, the space above the footer is at least the space under the top bar. Why: as Pasta has it; the artboards show it only through their fixed height.
- The pages run no analytics, load nothing from another site and store only the picked theme and a stopped effect. Why: the owner decided against Cloudflare Web Analytics.
- Imprint and Privacy speak for the landing page only. Why: every tool keeps its own.
- The Privacy artboards are not the source of the page's words: the groups This page and Your browser differ from what ships, the rest is the page's. The page follows the form of Pasta's privacy page: a sentence under the headline, then groups of one to three plain sentences; its words are in `src/content/privacy.md`.
- Not found is "Drop": the word `page` falls out of the headline once and lies in a heap under it. The fall ends 1.68 s after loading. Under reduced motion, in print and in forced colours the letters lie there from the start. Why: the owner's pick of five, against the recommendation of another.

## Effects

- Snow and fireworks run on the start page only, behind the content and fixed to the window, and catch no click; an artboard's frame stands for the window. They and their control are off under reduced motion, in print, in forced colours and without JavaScript. Why: decoration must not stand in the way, and without a script nobody could stop it.
- An effect runs until the visitor stops it; there is no timer. Why: the owner's decision, against the recommendation of a stop after two minutes.
- The control is a button with a glyph (6.20:1 / 7.06:1) and no words, 40 px square, 44 px on tablet and phone. It shows only while the owner has an effect switched on; under `auto` the date picks the effect it belongs to, and on a day without one it does not show (`docs/tech-brief.md`, Effects). One press stops the effect and strikes the glyph through, the next starts it again; the browser remembers the choice. One stop holds for both effects: whoever stopped either sees neither until they press the button again. Why: WCAG 2.2.2 asks for a way to stop such movement; the form is the owner's, against the recommendation of visible words.
- While an effect runs, the field, the selected row, the key caps of the hint, the theme picker and the focus ring each have a ring of 2 px in the ground colour around them; the artboards do not draw the one around the focus ring. Why: right beside an edge, a flake (2.66:1 / 2.46:1) or a dot (1.05:1 / 1.23:1) would take the edge under 3:1.
- While an effect runs, the gap between a focused part and its mint ring is filled with the ground colour too: gap, ring and the ring around it are 2 px each. Why: the owner's decision; a flake or a dot in the gap would touch the mint ring from inside.
- Under 720 px the control stands 44 px square under the top bar at the right page margin, as drawn at 375, and scrolls with the page. While it shows, the headline keeps 48 px free on both sides, the control's width and a gap of 4 px. Why: the owner's decision; from 416 to 503 px the headline would fit on one line and run under the control, and with 4 px it still stands on two lines at 320 px.
- Snow is two layers of round flakes that fall at 12 degrees to the right: radius 3 px, 600 px in 24 s, and radius 1.5 px, 600 px in 44 s. The flakes have the edge colour at 0.28 in light and 0.38 in dark; the layers have no opacity of their own. Why: an opacity on the layers about doubles the computing time.
- Quiet text keeps 4.56:1 / 4.58:1 over a flake and has 3.58:1 / 3.25:1 for a moment where two flakes cross. Why: the owner accepted the crossing with the lighter build.
- Fireworks are a rocket in the burst's first colour that rises from the lower edge, and a burst where it stops. `Fireworks-Kinds` shows the six kinds and the ten colour combinations. A grown burst is 360, 270, 216, 153 or 115 px wide at 1920, 259, 194, 155, 110 or 83 px at 768, and 170, 128, 102, 72 or 54 px at 375. Why: the owner asked for variety in shape, colour and size and, against the recommendation, for the rocket.
- 22 bursts open in 33 s, never more than two at once, spread over the whole window at every width. A script draws kind, colours and size at random; two bursts in a row differ in all three. It takes the places in random order from the 22 drawn for each width. Why: the owner wants the whole window used and no fixed sequence.
- A burst pops in, grows and fades; only scale, position and opacity change, and its angle is fixed. There is no glow, blur or flicker, and the build reuses a few elements for all bursts. Why: the effect must cost the visitor's device little, and nothing may flash.
- Bursts and rockets may pass behind text, the underline of a link and the glyph of a state. Over a dot, quiet text has 1.42:1 to 2.16:1 in light and 1.00:1 to 2.30:1 in dark, text in the text colour 3.84:1 to 5.85:1 and 2.29:1 to 5.40:1. Why: the owner's decision, for text against the recommendation.

## Files and provenance

`docs/design/` holds the masters. `/work` rebuilds the page in the stack of the tech brief and copies the icon files it ships: nothing drawn on the canvas ships as it is.

- `icon.svg`, `logo.svg`, `logo-dark.svg`: a throwaway shell script (bash 3.2.57, `bash build.sh`) from four shapes typed by hand and the letter outlines of `JetBrainsMono-Bold.ttf` 2.304, read through CoreText (Swift 6.4.4, `swift outline.swift <font.ttf> "<characters>"`) and set as paths (Python 3.9.6, `python3 -I wordmark.py "goering.foo" --x 84 --baseline 50 --scale 0.05 --fill '#1C1917'`, for the dark logo `'#F3F1EF'`).
- `favicon.ico`: sips 316 on macOS 27.3.1, `sips -s format ico -z 32 32 icon.svg --out favicon.ico`.
- `apple-touch-icon.png`: sips 316, `sips -s format png -z 180 180 <icon.svg without the tile's rx="14"> --out apple-touch-icon.png`.
- `link-preview.svg`: typed by hand: the four shapes of `icon.svg` unchanged, six times as large, on a ground of 1200 x 630 in #FAFAF9.
- `link-preview.png`: sips 316 on macOS 27.3.1, `sips -s format png -z 630 1200 link-preview.svg --out link-preview.png`; 27,503 bytes.
- `fonts/JetBrainsMono-Regular.woff2`, `-Medium.woff2`, `-Bold.woff2`, `fonts/OFL.txt`: JetBrains Mono 2.304, copied unchanged. Licence: SIL Open Font License 1.1, Copyright 2020 The JetBrains Mono Project Authors; its text lies beside the fonts.
- `pages/*.dc.html`, 40 artboards: written by Claude (Claude Code) by hand and with throwaway scripts (Python 3.9.6, `python3 -I <script>.py`), saved from the canvas and copied unchanged with `cp`. On the six `Privacy-*`, the groups Cloudflare and Logs carry the words of `src/content/privacy.md`. The effects adapt the snow and the fireworks of the owner's own Hugo theme. The artboards load nothing but the canvas's own `support.js`, which is not in the repository; without JetBrains Mono on the device they show in a fallback font. `Link-Preview-Cards` sets the words of its cards in the device's own sans-serif font.

## Open questions

- Not tested: how the snow moves on a real phone or in a browser other than Chrome, and what the effects cost there. The fireworks work there (the owner's check, 2026-12-31).
- Not tested: how the picture and the words of a link preview show in a real chat app or network. Google advises against a site's logo as this picture (https://developers.google.com/search/docs/appearance/google-images); what that costs in its image search is not measured.
