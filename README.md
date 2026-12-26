# goering.foo

goering.foo is the domain for the dev and IT tools that its owner builds and hosts for personal
use; depending on the tool, others may use it too. Every tool runs on its own subdomain.
The first is Pasta, a pastebin, at [pasta.goering.foo](https://pasta.goering.foo).

This repository holds the landing page of goering.foo: the entry door to bookmark, from which
you jump to the tools. [docs/product-brief.md](docs/product-brief.md) holds what is decided
about it.

## Status

The start page, Imprint, Privacy and Not found are live at [goering.foo](https://goering.foo),
built after [docs/design-brief.md](docs/design-brief.md) and
[docs/tech-brief.md](docs/tech-brief.md). A change of the site on main goes live by itself.
[STATE.md](STATE.md) says where the work stands.

## Working on it

The page is built with Astro and needs Node 26. After `npm ci`, `npm start` builds it and serves
it at <http://localhost:8787>. [docs/runbooks/](docs/runbooks/) holds short instructions: change
the tools, switch the effects, change a text, update the dependencies.

goering.foo is developed with Claude Code. [docs/commands.md](docs/commands.md) explains the
commands, the workflow and what is enforced.

## Licence

GPL-3.0, see [LICENSE](LICENSE).
