# Product brief

Drafted on 2026-12-23 from what the owner said about goering.foo and from the owner's decisions of that day. Confirmed by the owner on 2026-12-25.

## goering.foo and its users

- goering.foo is the owner's main domain for self-built, self-hosted dev and IT tools: made for the owner's own use; depending on the tool, others may use it too.
- Every tool runs on its own subdomain of goering.foo. More tools can be added at any time.
- The first tool is Pasta, the owner's own pastebin, at pasta.goering.foo. The next will probably be QRGen, a QR code generator: it customises QR codes and generates them.
- This repository holds the landing page of goering.foo: the entry door people bookmark to jump to the tools.

## The landing page

- It may list open tools, planned tools, labelled as planned, private tools, labelled as private, and a few other links: the source on GitHub and goering.io. The owner's decision of 2026-12-23.
- The maker appears only as a footer line: "goering.foo, tools by goering.io". The owner's decision of 2026-12-23.
- It has a logo: an icon plus logo text (`docs/design-brief.md`, Logo).
- It has the sub pages Imprint, Privacy and Not found (`docs/design-brief.md`, Pages). They speak for the landing page only; the tools keep their own.
- Its texts are drafted by Claude and corrected by the owner.

## Constraints

- Search engines can discover the page and index it.
- It looks right on desktop, tablet and phone.
- It is deployed with Cloudflare from GitHub Actions (`docs/tech-brief.md`, Release).
- All goering.foo tools share the branding that Pasta established; a tool may deviate. The landing page follows Pasta's design language and may differ where it needs to.
- The footer of every tool says "<the tool's own address>, a tool by goering.foo". The landing page keeps its own footer line. The owner's decision of 2026-12-26.
- The repository is public: GitHub `pitscher/goering.foo`, licence GPL-3.0.
- English only. The owner's decision of 2026-12-23.

## Easter eggs

- The page has two decorative easter eggs: falling snow and fireworks.
- The owner switches them on, off or to auto (`docs/tech-brief.md`, Effects).
- The reference implementation is the owner's own Hugo theme.

## Order of work

The owner's order, followed and finished with the first deploy on 2026-12-26:

1. Design directions on a canvas first: five page approaches and five logo directions, iterated until agreed.
2. Then the sub pages: their design and their content are discussed.
3. Only then building and publishing.

## How the work is done

- The process is a lean loop with one command, `/work`: branch, implementer subagent, check gate, one reviewer, pull request. The owner's decision of 2026-12-23; `docs/commands.md` describes the loop.
- The rules of the design plugin impeccable are applied by hand: no plugin, none of its hooks, and no `PRODUCT.md` or `DESIGN.md` at the root. The design truth lives in `docs/design-brief.md`. The owner's decision of 2026-12-23.
- The main session orchestrates and writes no page code or tests; building goes to the implementer (`CLAUDE.md`, Roles).
- Commits and pull requests carry no AI attribution line and no Claude session reference, and commit subjects and pull request titles follow Conventional Commits (`CLAUDE.md`, Git). The owner's decision of 2026-12-23.
- The main session's default model is opus (`.claude/settings.json`). The owner's decision of 2026-12-23.
- The comment-header rule and the size limits stay (`CLAUDE.md`, Coding standards; `scripts/check-sizes.sh`).

## Open questions

None.
