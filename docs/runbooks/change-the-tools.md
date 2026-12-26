# Change the tools

The list on the start page comes from [`src/content/tools.yaml`](../../src/content/tools.yaml).

1. Open the file on github.com, on the branch main, and press the pencil.
2. Change it. The page shows the tools in the order of the file, and the first open tool is selected when the page opens.
3. Press "Commit changes" and commit directly to main.
4. Look at the mark beside the commit. Green: goering.foo shows it. Red: open it, then the red job. `check`: near the end of its log stand the file and what is wrong. Correct the file the same way. `deploy` or `live`: see [Off the main path](../commands.md#off-the-main-path).

A new tool is a copy of these lines, two spaces in front of the dash:

```yaml
  - id: pasta
    name: Pasta
    description: Move text between devices.
    address: https://pasta.goering.foo
    state: open
```

| Value | What it is |
|---|---|
| `id` | A short name of its own that no other tool has. The page does not show it. |
| `name` | The name on the page. Typing in the field searches it. |
| `description` | One short sentence. |
| `address` | The whole address, with `https://`. The page shows it without. |
| `state` | `open`: a link that people can open. `planned` or `private`: text without a link. |

All five are needed, and there are no others. The list needs at least one tool. A text with ` #` or `: ` in it needs double quotes around it: `"Tools: the #1 list"`.
