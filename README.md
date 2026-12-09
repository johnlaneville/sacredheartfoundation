# Sacred Heart Foundation — Website Prototype

A clickable HTML prototype of the Sacred Heart Foundation site.

- **Home** is the hand-built, animated homepage from https://sacredheartfoundation.netlify.app/
  (copied into `site/home/`), wearing the shared Figma site header.
- **Every other page** is generated from the 35 Figma page designs (file `3svCVUpDMsVRR95KGOQrL8`,
  page "Full Site Draft 1", section node `388:3576`). They match the Figma artboards on desktop,
  reflow for tablet and phone, and use the homepage's motion style.

## Run it

```bash
ruby -run -e httpd site -p 8000
# open http://localhost:8000/   (home)  ·  http://localhost:8000/app.html#who-we-are  (any other page)
```

(`cd site && python3 -m http.server 8000` works too.) It must be served over http, not
opened as a file, because pages load with `fetch()`. Add `?shot` to the URL
(`/app.html?shot#who-we-are`) to hide the "All pages" bar and turn the motion off, e.g. for
screenshots. Old links in the form `/#bay-gala` still work: they redirect to `app.html#bay-gala`.

## What's here

| Path | What it is |
|---|---|
| `site/index.html` | The homepage (from the Netlify prototype). Its links/buttons go to the matching prototype pages (`data-go`) |
| `site/home/` | Homepage assets, its motion layer (`motion.css` / `motion.js`) and `source.html`, the untouched Netlify download |
| `site/app.html` | App shell for every other page: scaling, hash router (`#who-we-are`…), accordions, and all desktop / tablet / phone layout CSS |
| `site/chrome.css`, `chrome.js` | Shared site header (desktop Figma header, sticky, turns solid on scroll), nav dropdowns, phone/tablet header + menu, "All pages" switcher. Used by both documents |
| `site/motion-site.css`, `motion-site.js` | Motion for the Figma pages, in the homepage's style (see below) |
| `site/site.json` | Page list, page titles, nav dropdown menus |
| `site/pages/*.html` | One fragment per page, generated from Figma — don't edit by hand |
| `site/img/` | Images exported from Figma (named by Figma node id) |
| `data/site_pages.json` | Full Figma layer tree for every page (positions, fills, text styles) |
| `data/site_svgs.json` | SVG markup for icons/vectors, keyed by node id |
| `data/alias.json` | Image de-duplication map (node id → node id that holds the file) |
| `data/text_extra.json` | Extra text styling read from Figma (per-range styles the main export misses) |
| `data/gradients.json` | Real gradient transforms (angle + stop positions) for gradient fills |
| `data/render_bounds.json` | Figma render bounds of rotated vectors (`id → [dx, dy, w, h]`), so rotated petals/shapes aren't stretched |
| `data/opsz.json` | DM Sans optical size per text node where Figma's differs from the default (see `calibrate_opsz.js`) |
| `tools/render.rb` | **The generator.** Regenerates `site/pages/*.html` from `data/` |
| `tools/build_home.rb` | Rebuilds `site/index.html` from `site/home/source.html` (the Netlify homepage download) |
| `tools/figma-extract.js` | Figma Plugin API script used to export `data/site_pages.json` |
| `tools/calibrate_opsz.js` | Browser helper that measures which DM Sans optical size reproduces each Figma text box; output goes in `data/opsz.json` |
| `tools/render.py` | Older desktop-only generator, kept for reference; superseded by `render.rb` |

Regenerate pages after editing anything in `data/` or `tools/render.rb`:

```bash
ruby tools/render.rb      # Ruby 2.6+, no gems needed
```

## How pages are built

`render.rb` emits each page **once**, as nested HTML inferred from the Figma geometry:

- layers drawn on top of a shape become that shape's children (a button rectangle and its
  label become one `<a>`, a card panel holds its text);
- children are grouped into column stacks (`.st`), inline rows (`.ri`), split rows (`.rs`),
  bullet rows (`.rs.rb`, an icon beside its text) and card grids (`.rg`).

The same markup is laid out three ways by the CSS in `site/app.html`:

- **Desktop (≥1280px):** every node is absolutely positioned from its Figma coordinates as
  `calc(var(--u) * N)` with `--u = viewport width / 2240`, so the page is the artboard.
- **Tablet (768–1279px) and phone (<768px):** coordinates are ignored and the groups above
  flow as flex/grid. Spacing and type scale down (`--k`, `--ft` tablet / `--fm` phone font
  sizes), grids pick balanced column counts, large decorative patterns and thin divider
  lines are hidden, and a compact header with a slide-down menu replaces the Figma nav.

Things the generator handles specially (search `render.rb` for the names):

- `fix_footer_logo` — the footer wordmark is drawn in Figma as loose letter vectors; it is
  swapped for the exported logo image.
- `OVERRIDES` — per-node fixes, e.g. the Home "20+" stat (overlaps in Figma), a photo whose
  file is rotated, and three frames of rotated photos that are used as flattened Figma renders.
- `unwrap_spill` — transparent frames whose children sit outside them (or that another text
  sits inside) are unwrapped so the phone/tablet reading order follows where things actually are.
- Frames named `Embed…` (e.g. the In-Kind Google Calendar scheduler) get class `frz`: on
  tablet/phone they keep their desktop layout, scaled to the available width.
- Photo collages (only pictures / image placeholders) become an even gallery grid (`rg gal`).
- Form labels are paired with the input box under them, so two-up fields read row by row.
- Accordion panels: any frame with a text layer named `Toggle` (CMN "Know an Incredible Champion
  Child?") gets classes `acc` / `acc-hd` / `acc-tg` / `acc-bd`. Panels start open, as designed;
  clicking the title or toggle closes them. On desktop the script in `app.html` shortens the
  panel and moves everything below it up; on tablet/phone the body is simply hidden.

## Motion (`motion-site.js`)

Applied to every Figma page on load, no per-page setup. It only adds motion on top of the finished
layout (individual `translate` / `scale` properties, never the layout's own positions), and is off for
"reduce motion" visitors and `?shot` URLs.

- Content fades up as it scrolls into view, staggered; grid cards reveal as one unit.
- Headlines (40px+) rise in word by word.
- Big numbers count up (`4 Campuses`, `40+ Years`, `Nearly 100`; years like 1915 are left alone).
- Underline/squiggle layers and eyebrow accent bars draw in from the left; line icons draw themselves.
- Photos (jpg/webp, 300px+) drift slightly inside their frames with scroll.
- Leaf/petal layers (class `dec`, from layer names) drift with scroll, bob while the cursor is over
  their section and move away from it (desktop).
- Cards lift on hover, buttons lift, trailing » / › arrows slide.
- The header is one shared element (`#dh`): navy on pages whose Figma header sits on a navy bar,
  transparent over the homepage hero; on scroll it shrinks to a solid bar. Each page's own copy of the
  Figma header is still generated (class `fh`) but hidden.

## Brand tokens

- Navy `#192751` · Blue `#29439c` · Body blue `#1d4499` · Magenta `#bd2196`
- Tan `#f6f0e6` · Sky `#c4e1f6` · Teal `#23766e` / `#029598` · Mint `#7ee0d3`
- Headlines: Cormorant Garamond (Medium/Bold) · Body: DM Sans
- Content area: x 277–1952 on the 2240 artboard (1675px wide)

## Known gaps / next steps

1. Forms (newsletter, In-Kind donor form, Share Your Story, CMN nomination) are static drawings.
2. Galleries are not interactive. The Bay Gala FAQ is a static list, as drawn in Figma (no toggles).
3. A few buttons have no destination yet (Shop Wish List, sponsor packets).
4. Phone/tablet layouts are inferred automatically, so they follow the desktop design
   rather than a separate mobile design; if mobile frames are added in Figma they should be
   checked against these.
5. The homepage keeps the Netlify prototype's own content, footer and newsletter/donate dialogs; its
   "Social channels" and "Terms of Use" links have no page yet and still show a notice.
   If the Netlify homepage changes, re-download it to `site/home/source.html` and run `ruby tools/build_home.rb`.
6. Live site for reference: https://www.givesacredheart.org/ · Donate: https://support.givesacredheart.org/campaign/696694/donate
