# Change a text

| Words of | File |
|---|---|
| the start page | [`src/content/start.yaml`](../../src/content/start.yaml); a comment above each group says where they stand |
| Imprint | [`src/content/imprint.md`](../../src/content/imprint.md) |
| Privacy | [`src/content/privacy.md`](../../src/content/privacy.md) |
| the tools | [Change the tools](change-the-tools.md) |

1. Open the file on github.com, on the branch main, and press the pencil.
2. Change the words. Where a name and a colon stand before them, leave both as they are.
3. Press "Commit changes" and commit directly to main.
4. Look at the mark beside the commit. Green: goering.foo shows it. Red: open it, then the red job. `check`: near the end of its log stand the file and what is wrong. Correct the file the same way. `deploy` or `live`: see [Off the main path](../commands.md#off-the-main-path).

In `start.yaml`, and between the two lines `---` of a Markdown file:

- Every text is needed; none may be empty, and no new ones can be added here.
- A text with ` #` or `: ` in it needs double quotes around it: `"goering.foo: tools"`.
- `headline` is also the title of a link preview. `lead` in `start.yaml` and `description` in a Markdown file are the words that search engines and link previews show under the title.
- In `key_hint`, square brackets draw a key: `[Enter]`.
- In `matches`, `{count}` becomes the number of tools.

Under the second `---` of a Markdown file stands the text of the page:

- An empty line starts a new paragraph, and `## ` at the start of a line makes a headline.
- Quotes, dashes and dots reach the page as you type them.

The words of the top bar, the footer and the page Not found, and the words that describe the picture of a link preview, are part of the code: ask for a change with `/work`.
