# Tech brief

Confirmed by the owner on 2026-12-25; the section Search engines and link previews on 2026-12-27.

Every fact about a tool or a platform was looked up on 2026-12-25, those about the deploy workflow on 2026-12-26, those about search engines and link previews on 2026-12-27; "measured" means a local test build of that day with Astro 7.5.3, Wrangler 4.177.0 and Node 26.11.1 on macOS.

## Toolchain

- The page is built with Astro as a fully static site, without an adapter. Why: the owner wants to manage the content easily, and the top bar and the footer exist once. Against the recommendation of plain HTML without a build. Source: https://developers.cloudflare.com/workers/framework-guides/web-apps/astro/.
- npm and Node 26. Why: the tools share one toolchain; Astro 7.5.3 asks for Node 22.23.4 or later. Source: https://registry.npmjs.org/astro.
- TypeScript stays on major 6. Why: `@astrojs/check` 0.9.12 does not accept 7. Source: https://registry.npmjs.org/@astrojs/check and https://github.com/withastro/astro/issues/17268.
- Prettier with `prettier-plugin-astro` formats, `astro check` checks the types. Why: Biome's support for `.astro` files is experimental, and with its defaults five of six warnings on the test file were false (measured). Source: https://biomejs.dev/internals/language-support/.
- Astro's telemetry and Wrangler's metrics are off in every script and workflow. Why: no usage data leaves the owner's machine or CI. Source: https://astro.build/telemetry/.

## Content and runbooks

- The tool list, the effects setting, the words of the start page, Imprint and Privacy are content files of their own. Why: the owner changes them without touching code.
- The tool list, the setting and the start page's words are YAML, the two texts Markdown. Why: Astro reads both without another package, and a comment in a YAML file can explain a value. Source: https://docs.astro.build/en/guides/content-collections/.
- Four runbooks in `docs/runbooks/`, one screen each: change the tools, switch the effects, change a text, update the dependencies. A fifth, undo a release (Release), is not written yet. Why: the owner asked for brief instructions. Each comes with the change that makes it true.
- The owner may commit content files straight to main on github.com, also from the phone. Everything else goes through a pull request, and so does everything Claude does outside the docs. Why: a small edit needs no review, and a red check still stops the deploy. `CLAUDE.md` (Git) holds the rule; `.githooks/pre-push` stays as it is.
- The build fails on a content file with a missing or unknown value, and also on two tools with one id, an empty or missing list and an address that does not start with `https://` (`src/content.config.ts`). The gate adds what the build lets through: a text that YAML cuts off at ` #`, and a Markdown file without words. Why: without these rules all of them built without an error (measured).
- The tools are one list in one file, and the page shows them in the order of that file. Why: a collection with one entry per tool does not keep the order of its file. Source: https://docs.astro.build/en/guides/content-collections/.
- Astro's smart punctuation is off for Markdown. Why: the words reach the page as they are written. Source: https://docs.astro.build/en/guides/markdown-content/.

## Page

- No inline script, no inline style and no `style` attribute; the Content Security Policy allows only goering.foo itself. `vite.build.assetsInlineLimit` is 0, and the gate searches the built pages for all three. Why: Astro's defaults put small scripts and styles into the HTML, where a strict policy blocks them (measured); code highlighting, `define:vars`, the `<Font>` component, `transition:*` and aligned Markdown tables do the same and are not used. Source: https://docs.astro.build/en/guides/client-side-scripts/.
- `public/_headers` sets the policy, `Referrer-Policy: no-referrer` and `nosniff`, and lets browsers keep files with a hash in their name. There is no HSTS header. Why: browsers already open every `.foo` address over HTTPS only. Source: https://developers.cloudflare.com/workers/static-assets/headers/ and https://raw.githubusercontent.com/chromium/chromium/main/net/http/transport_security_state_static.json.
- The script that sets the theme is a file of its own in `public/`, loaded in the head before the styles. Why: the page must not flash in the wrong theme. Source: https://docs.astro.build/en/guides/client-side-scripts/.
- The addresses are `/imprint` and `/privacy`, without a slash at the end: `build.format` is `file`. Why: with Astro's default Cloudflare redirects `/imprint` to `/imprint/` (measured). Source: https://developers.cloudflare.com/workers/static-assets/routing/advanced/html-handling/.
- `compressHTML` is `true`. Why: Astro 7's default drops the space between words and a link on separate lines (measured). Source: https://docs.astro.build/en/guides/upgrade-to/v7/.
- The layout switches at Pasta's widths, 1024 and 720 px, and the page stays usable at 320 px. Why: the tools share one look, and WCAG 1.4.10 asks for 320 px. Source: https://www.w3.org/TR/WCAG22/.
- Under 362 px the top bar shrinks to one row and the footer to the two rows of the phone artboard, with smaller text and gaps, so that no row wraps. Why: the owner's decision, against the recommendation to wrap them; smaller touch targets, and text that a visitor enlarges can be cut off there, are accepted.
- Key caps and the key hint show on `(hover: hover) and (pointer: fine)`. Why: no media feature can detect a keyboard, so a mouse stands for it. Source: https://drafts.csswg.org/mediaqueries-5/.
- In forced colours real borders and outlines replace every edge drawn as `box-shadow` and the four marks of the Not found page. Why: that mode removes shadows and replaces colours. Source: https://drafts.csswg.org/css-color-adjust-1/.
- Without JavaScript the theme picker shows as drawn and does nothing. Why: as Pasta has it (`docs/design-brief.md`, Pages).
- Enter opens the selected tool also when nothing has the focus; on a focused link or button it does what that link or button does. Typing finds any part of a name, in upper or lower case. Why: the drawn Enter key suggests it.
- `/` puts the cursor in the field from anywhere on the page, a deliberate exception to WCAG 2.1.4 (level A), which asks for a way to turn off or remap a one-character shortcut. Why: by accident it only moves the cursor. Source: https://www.w3.org/WAI/WCAG22/Understanding/character-key-shortcuts.html.
- `Source on GitHub` stays in the footer. Why: the repository is public (Release).

## Search engines and link previews

- The aim is that a search for goering.foo by its name finds the landing page with the right title and text; nothing is built to rank for generic searches. Why: the page is the door people bookmark (`docs/product-brief.md`, goering.foo and its users), and its text is one short list.
- Only the landing page is offered to search engines; a tool decides in its own repository whether it is indexed, and Pasta is not. Why: the tools keep their own, as they do for Imprint and Privacy.
- `robots.txt` allows everything, and every page names its own address as canonical, except Not found, which names none; there is no sitemap. Why: search engines must find the page, and Not found answers at every unknown address and has none of its own. Google names a small site whose pages link each other as one that may not need a sitemap, and by the protocol a sitemap holds addresses of its own host only, so it could not list the tools. Source: https://developers.google.com/search/docs/crawling-indexing/sitemaps/overview and https://www.sitemaps.org/protocol.html.
- Every page with an address has one description in its content file; it is the meta description and the `og:description`. The start page's is its `lead`, so `src/content/start.yaml` has no key `description`; Imprint and Privacy have one each. Why: the owner's decision for the start page, where the sentence would otherwise stand twice; Google asks for a description that fits the page, WhatsApp for one that is not empty, and one sentence has one home. Source: https://developers.google.com/search/docs/appearance/snippet and https://developers.facebook.com/documentation/business-messaging/whatsapp/link-previews.
- Every page with an address carries the Open Graph tags `og:title`, `og:description`, `og:url` with the canonical address, `og:type` `website`, `og:site_name` `goering.foo` and `og:image` with its width, height and alternative text, and `twitter:card` `summary_large_image`; Not found carries none. Why: LinkedIn, WhatsApp and Slack build the preview of a shared link from these tags, Discord shows the image large only with that card, and Google reads `og:site_name` for the site's name. Source: https://ogp.me/, https://www.linkedin.com/help/linkedin/answer/a521928, https://docs.slack.dev/messaging/unfurling-links-in-messages/, https://docs.discord.com/developers/link-previews/overview.md and https://developers.google.com/search/docs/appearance/site-names.
- One image serves all three pages: 1200 x 630 px, PNG, under 600 KB, and its address changes when the image does: its name carries a hash under `/_astro/`, as the fonts and the logo have, and the tags give the full address. Why: the owner's decisions, the image against the recommendation of tags without one. Facebook asks for at least 1200 x 630 px and keeps an image until its address changes, WhatsApp asks for under 600 KB, and Facebook and Mastodon take no SVG. Source: https://developers.facebook.com/documentation/sharing/webmasters, https://developers.facebook.com/documentation/sharing/webmasters/images and https://raw.githubusercontent.com/mastodon/mastodon/main/app/models/preview_card.rb.
- The image and the words, which are the descriptions, the title of the previews and the image's alternative text, are set in `docs/design-brief.md` (Position and voice, Logo); the image's masters are `docs/design/link-preview.svg` and `link-preview.png`, and the build ships the PNG as it is, from its copy `src/assets/link-preview.png`. Why: the owner's decision for a design session before the build; Astro ships an imported PNG byte for byte when a page only names its address (measured 2026-12-27).
- No structured data. Why: JSON-LD is an inline script, which the gate refuses (Page), and `og:site_name` is the other signal that Google names for the site's name.
- No new icon file, no IndexNow and no Crawler Hints. Why: Google takes the `apple-touch-icon` of 180 px; IndexNow is for pages that change often and needs a key file and a step in the deploy; Cloudflare sends no hint where a Worker runs, and whether a Worker of static files counts is not verified. Source: https://developers.google.com/search/docs/appearance/favicon-in-search, https://www.indexnow.org/faq and https://developers.cloudflare.com/cache/advanced-configuration/crawler-hints/.
- The owner's part, outside this repository: goering.foo is a Domain property in Google Search Console, verified by a TXT record in the DNS zone that must stay, and is imported into Bing Webmaster Tools; goering.io links to goering.foo, and the GitHub repository names it as its website. Why: Google and Bing find a new site through links from pages they already know, and only the two consoles show whether a page is indexed. Source: https://developers.google.com/search/docs/fundamentals/seo-starter-guide, https://support.google.com/webmasters/answer/9008080 and https://blogs.bing.com/webmaster/september-2019/Import-sites-from-Search-Console-to-Bing-Webmaster-Tools.

## Effects

- One setting with the values `off`, `snow`, `fireworks` and `auto`; the two effects never run together. Why: the phone has a place for one control.
- `auto` shows snow from 1 December to 6 January, and in its place fireworks on 31 December and 1 January, by the visitor's own clock. Why: the page is static, so the browser compares the date.
- The browser compares the date once, when the page loads; a tab left open over midnight keeps its effect until a reload. Why: the owner's decision.
- While an effect runs, a shadow in the ground colour fills the gap at the focus ring, and under 720 px the control stands under the top bar, also under 362 px, so the bar keeps its one row. Why: the owner's decisions; what they look like is in `docs/design-brief.md` (Effects).
- The fireworks have three fixed sets of sizes and places, those of the artboards: the phone's under 720 px, the tablet's under 1024 px, the desktop's above. A place is a share of the window's width and height. Why: the owner's decision; these are the widths at which the layout switches.
- To see an effect out of season, the owner sets it in the content file locally. Why: no address parameter is needed.

## Tests and gate

- `scripts/check.sh` stays the one gate, locally and in CI: format, types, content, build, the search for inline code, tests. Why: "tested successfully" keeps one meaning.
- Steps of the gate that do not depend on each other run side by side; types, build, the search for inline code and the tests follow one another. The first failure ends the gate and shows the output of its step alone. Why: the gate takes about 15 s instead of 31 s on the owner's Mac (measured 2026-12-31); types and build write the same generated files, and the last two read the build.
- All tests in `tests/` run with Node's own test runner; the setup's own tests, `scripts/test-guards.sh` and `scripts/test-checks.sh`, are shell scripts. Why: Node 26 runs TypeScript files directly, so no test framework is needed (measured). Source: https://nodejs.org/api/typescript.html.
- No browser runs in the gate. Why: the owner's decision for a lean setup, and installing browsers in CI can stall on a slow mirror. Source: https://github.com/actions/runner-images/issues/14823.
- The tests ask the built site behind Wrangler over HTTP: addresses, status codes, headers, caching, and whether every address of its own that a page names in `href` or `src` is there. The address in `og:image` has a test of its own, which also compares the image with its master. Why: `astro preview` applies neither the headers nor the policy (measured).
- The content files are tested for the project's own rules, not for what YAML, Astro and its schema library refuse anyway. Why: every case that needs a build costs about a second.
- No test covers the look of the pages or their scripts: the field, the keys, the theme picker, the effects and their control. The one exception is the function that turns a date into the effect of `auto`: a test checks its days all year. The owner checks by eye in the local test what a change can affect. Firefox and Safari are not tested. Why: the owner's decision, against the recommendation of a small test in an emulated page. It is accepted that nothing turns red when an update breaks one of them.
- CI is one workflow. Its job `check` first scans the history for secrets, then runs the gate; on main `deploy` and `live` follow (Release). Each job stops after 5 minutes. Why: every download is a chance to stall, and a stalled one must not hold a run for long.
- CI runs for a pull request and for a push to main, and for nothing else. Why: the owner's decision; before, each commit of a pull request was checked twice. It is accepted that a branch without a pull request gets no run, and one with a merge conflict none until it is solved. Source: https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows.
- A change of docs only gets the full check too; no path is left out. Why: the owner's decision, against the recommendation to skip it. Runners are free in a public repository, so a run costs waiting time only. Source: https://docs.github.com/en/actions/reference/runners/github-hosted-runners.
- A newer push to a pull request cancels the check of the older one; on main nothing is cancelled. The cancelling stands at the job `check`, the queue for main (Release) at the workflow. Why: the result for a replaced commit helps nobody, and GitHub refuses `queue: max` together with `cancel-in-progress: true`. Source: https://docs.github.com/en/actions/how-tos/write-workflows/choose-when-workflows-run/control-workflow-concurrency.
- One command builds the site and serves it on the owner's machine with the real headers; other devices are simulated in the browser's developer tools. No test on a real phone. Why: the owner's decision, against the recommendation: the simulation is enough. It shows neither a phone's speed nor Safari. Source: https://developer.chrome.com/docs/devtools/device-mode.
- `npm audit` is not part of the gate. Why: a new advisory would turn the gate red, and so stop a deploy, without a change of ours.

## Release

- Production is the only environment. Every push to main deploys goering.foo, except one that touches only `docs/`, `STATE.md`, `README.md`, `CLAUDE.md`, `.claude/` or `.githooks/`: it is checked, `deploy` ends after its decision and `live` is skipped. `scripts/decide-deploy.sh` decides it. Why: the owner's decisions, the single environment against the recommendation of a DEV; none of these paths can change the site.
- The job `deploy` needs the green `check` of the same run and deploys the build which that job checked, handed over as an artifact. Why: what goes live is what was tested.
- `deploy` never puts an older commit over a newer one: when the site has changed on main since its commit, it deploys nothing, says so in its log, and `live` is skipped. Why: a rerun of an old run would deploy its old commit. Source: https://docs.github.com/en/actions/how-tos/manage-workflow-runs/re-run-workflows-and-jobs.
- Runs for main wait for each other as a whole, up to 100 of them. Why: no deploy may replace the site while another run compares it, and by default GitHub drops a waiting run for a newer one. Source: https://docs.github.com/en/actions/how-tos/write-workflows/choose-when-workflows-run/control-workflow-concurrency.
- After a deploy the job `live`, without secrets, compares https://goering.foo with the same build: status and content of every file, the headers of `public/_headers`, and the 404 page. In `robots.txt` Cloudflare's own block may stand before ours. Why: zone settings of Cloudflare can change a page, and that shows only on the real address. Source: https://developers.cloudflare.com/bots/additional-configurations/managed-robots-txt/.
- `live` asks again for up to two minutes before it turns red. Why: a new version takes up to a few seconds to reach every location. Source: https://developers.cloudflare.com/workers/versions-and-deployments/version-skew/.
- Hosting is a Cloudflare Worker of static files without code, `goering-foo`: no suffix, because production is the only environment. Its `workers.dev` address, its preview addresses and its logs are off. Why: requests to static files are free and unlimited, and the page has one address. Source: https://developers.cloudflare.com/workers/static-assets/billing-and-limitations/ and https://developers.cloudflare.com/workers/wrangler/configuration/.
- Wrangler deploys, not Cloudflare's newer `cf`. Why: `cf build` 1.4.0 produces no output for a static Astro site without an adapter, and a local check with the real headers needs an experimental option (measured). Cloudflare recommends `cf` since 2026-12-08; `cf migrate` converts the configuration later. Source: https://developers.cloudflare.com/changelog/post/2026-12-08-general-availability/ and https://developers.cloudflare.com/cf/wrangler/.
- The deploy token has the role `Editor` on this one Worker. The owner creates the Worker and enters the domain in the Cloudflare dashboard; `wrangler.jsonc` names no route. Why: a deploy can touch nothing else, and a token for one Worker can neither create it nor change its domain. The first deploys showed that such a token is enough (b242245, fa3dea3, c289170). Source: https://developers.cloudflare.com/workers/authorization/workers/.
- The token and the account id are secrets of the GitHub environment `production`, which only main may use, and only the deploy step gets them. Why: no other branch and no pull request can read them. On the Free plan this needs a public repository. Source: https://docs.github.com/en/actions/reference/workflows-and-actions/deployments-and-environments.
- The repository has been public since 2026-12-26, before the first deploy. Why: the footer's link worked from the first day.
- main is protected against force pushes and deletion, and against nothing else. Why: the owner's direct edits and the docs commits keep working, and a red commit does not go live. Source: https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets.
- To undo a release, the owner rolls back in the Cloudflare dashboard at once and then reverts the commit. Why: the next deploy replaces a rollback; the last 100 versions are kept. Source: https://developers.cloudflare.com/workers/versions-and-deployments/rollbacks/.
- `www.goering.foo` redirects to `goering.foo` through one DNS record and one redirect rule in the dashboard. Why: without them it leads nowhere, and `_redirects` cannot do it. It answers 301 and keeps the path (checked 2026-12-27). Source: https://developers.cloudflare.com/rules/url-forwarding/ and https://developers.cloudflare.com/workers/static-assets/redirects/.

## Updates

- Dependabot opens each month one pull request with all minor and patch updates of the npm packages, one for each major version of an npm package and one with all updates of the GitHub Actions, and a pull request for a security fix as soon as it is known; TypeScript 7 is ignored. The owner merges when the checks are green, a pull request for npm packages after one look at the pages on their machine, and the merge deploys. Why: no test sees a page that an update has broken; Wrangler had 51 releases in the last three months, Astro 22. Source: https://docs.github.com/en/code-security/reference/supply-chain-security/dependabot-options-reference.
- The runbook covers the monthly pull request, a new major of Astro (`npx @astrojs/upgrade`) and Node. Why: Dependabot does not update Node. Source: https://docs.astro.build/en/upgrade-astro/.
- `package.json` overrides two dependencies of svgo, `css-select` and `css-what`, until svgo asks for the fixed versions itself. Why: `npm audit` reports the versions that svgo asks for; Astro installs svgo, but this site never loads it, and npm's own fix would put Astro back to 5.15.9 (measured 2026-12-26). Source: https://github.com/svg/svgo/pull/2357.

## Order of the work

All six are merged: 1 and 2 with 32e65a0, 3 with #1, 4 with #2, 5 with #3, 6 with #4.

1. Astro setup with the gate, and the start page.
2. Imprint, Privacy and Not found.
3. The deploy workflow and the check after it. goering.foo went live here, on 2026-12-26.
4. Snow. With it the privacy text also names the stopped effect that the browser remembers.
5. Fireworks.
6. The descriptions and the link previews (Search engines and link previews).

## Setup by the owner

All of this is in place; the four steps were done before the first merge of the deploy workflow on 2026-12-26. The list stays as the record for a new setup.

- GitHub: the two rules for main, the dependency graph, Dependabot alerts and security updates, push protection, and approval of workflow runs for all outside contributors. Source: https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/enabling-features-for-your-repository/managing-security-and-analysis-settings-for-your-repository.
- Before the first merge of the deploy workflow, in this order:
  1. Cloudflare: under Workers & Pages create the Worker `goering-foo` with "Start with Hello World!". Source: https://developers.cloudflare.com/kv/get-started/.
  2. Cloudflare: in the Worker's settings, under Domains & Routes, add the custom domain `goering.foo`. Source: https://developers.cloudflare.com/workers/configuration/routing/custom-domains/.
  3. Cloudflare: under Account API tokens create a token with the scope "Specified Workers", only `goering-foo`, and the level "Editor". Source: https://developers.cloudflare.com/fundamentals/api/get-started/account-owned-tokens/.
  4. GitHub: create the environment `production`, limit it to the branch main, and add the secrets `CLOUDFLARE_API_TOKEN` and `CLOUDFLARE_ACCOUNT_ID`. Why before the merge: a run creates a missing environment by itself, without the limit. Source: https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/manage-environments.
- Cloudflare, before going live: AI training on "Disallow AI Training", never on "Block". Why: "Block" also stops Googlebot and Bingbot. Source: https://blog.cloudflare.com/accountable-mixed-use-ai-crawlers/.
- Cloudflare, before going live: Bot Fight Mode and Web Analytics off. Why: both put a script into the pages, and Bot Fight Mode sets a cookie. Source: https://developers.cloudflare.com/bots/get-started/bot-fight-mode/ and https://developers.cloudflare.com/web-analytics/faq/.
- Network Error Logging stays on, and the privacy text names it. The browser reports a failed page load to Cloudflare. Source: https://developers.cloudflare.com/network-error-logging/reference/.

## Proposed by Claude, not decided

None.

## Open questions and risks

- The first edit of a content file on github.com has not been made yet; the two rules for main forbid only deletion and force pushes, and a direct push to main passed (ebf077f).
- Can "Re-run failed jobs" download the build of the earlier attempt? Not tried: no run on main has failed yet. If it cannot, "Re-run all jobs" is the way.
- How the snow runs on a real phone: seen on the live page only; `off` is the way back.
- Are builds on macOS and in CI the same, byte for byte? Not tested, and not needed: the check after a deploy compares with the build of the same run.
- The owner's part for search engines: the TXT record of Search Console is in the DNS zone (checked 2026-12-27). The link on goering.io and the repository's website field are not set yet (checked 2026-12-27), and whether a crawler follows that field is not verified. The import into Bing Webmaster Tools is not checked: it leaves no trace on the site.
- What X needs for a card is not verified: its documentation of cards is offline. How Signal and Telegram build a preview is not verified either.
