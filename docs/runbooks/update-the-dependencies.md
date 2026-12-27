# Update the dependencies

## Every month

Dependabot opens the pull requests by itself: one with all small updates of the npm packages, one for each new major version, and one for the GitHub Actions. A security fix comes at once in one of its own.

1. Open the pull request and wait for its checks. Red: `gh pr checkout <number>`, then `/work fix the red check`.
2. Green, and it is for the GitHub Actions: merge with "Squash and merge". Done.
3. Green, and it is for npm packages: look at the pages once, as no test sees a page that an update has broken. In a terminal opened in the repository's folder:

   ```sh
   gh pr checkout <number>
   npm ci
   npm start
   ```

4. Open <http://localhost:8787> and try:
   - The start page: type a part of a tool's name, and the list narrows. Empty the field: the up and down keys move the mark from one open tool to the next, if there is more than one, and Enter opens the marked one. Go back, press Dark and then Light at the top: the colours change, and a reload keeps them. Press System to end.
   - The effect, if your device is not set to reduced motion and `src/content/effects.yaml` has one for today (its values: [Switch the effects](switch-the-effects.md)): snow or fireworks behind the start page. The button at the top with the snowflake or the rocket stops it, a reload keeps it stopped, and the next press starts it again.
   - Imprint and Privacy, in the footer: headline, text and footer look as before.
   - <http://localhost:8787/nowhere>: "There is no page at this address.", and the word "page" has fallen out of the line.
5. Stop the server with Ctrl+C. All fine: merge with "Squash and merge". Something is off: `/work <what you saw>`, typed on this branch.
6. After the merge, go back to main: `git switch main && git pull --ff-only && npm ci`.

TypeScript 7 does not come, on purpose: the type check of Astro does not accept it yet (`docs/tech-brief.md`, Toolchain).

## A new major version of Astro

Close Dependabot's pull request for it: Astro's own tool updates the packages that belong together. Then `/work upgrade Astro with npx @astrojs/upgrade`.

## The overrides for svgo

`package.json` lifts two dependencies of svgo by hand (why: [tech brief](../tech-brief.md#updates), Updates). With the monthly pull request, see whether that is still needed:

```sh
npm view svgo dependencies.css-select dependencies.css-what
```

Once it shows `^7` or later for `css-select` and `^8.1` or later for `css-what`: `/work remove the overrides for svgo and run npm update svgo; keep them if npm audit then reports anything`. Without the update npm keeps the svgo it has, and the old versions come back. Until then there is nothing to do.

## Node

Dependabot does not update Node. [`.node-version`](../../.node-version) names the major version for CI and for version managers such as fnm. For a new one: `/work move to Node <number>`, and install it on your machine too.
