# Switch the effects

The effect behind the start page comes from [`src/content/effects.yaml`](../../src/content/effects.yaml).

1. Open the file on github.com, on the branch main, and press the pencil.
2. Change the word after `effect:` to one of the values below.
3. Press "Commit changes" and commit directly to main.
4. Look at the mark beside the commit. Green: goering.foo shows it. Red: open it, then the red job. `check`: near the end of its log stand the file and what is wrong. Correct the file the same way. `deploy` or `live`: see [Off the main path](../commands.md#off-the-main-path).

The whole setting is this one line, here with the value `auto`:

```yaml
effect: auto
```

| Value | What the start page shows |
|---|---|
| `off` | No effect and no button for it. |
| `snow` | Falling snow, and a button at the top that stops and restarts it. |
| `fireworks` | Fireworks, and the same button for them. |
| `auto` | By the date: snow from 1 December to 6 January, but fireworks on 31 December and 1 January. On all other days no effect and no button. |

One value is needed, and there are no others. With `auto` nothing has to be switched through the season. If an effect makes trouble, `off` is the way back.

- `auto` goes by the date on the visitor's own clock, at the moment the page loads. A page left open over midnight changes with the next reload.
- One stop holds for both effects: whoever stopped the snow or the fireworks in their browser sees neither until they press the button again.
- A device that is set to reduced motion shows neither an effect nor the button.
