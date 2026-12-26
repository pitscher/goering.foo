# Switch the effects

The effect behind the start page comes from [`src/content/effects.yaml`](../../src/content/effects.yaml).

1. Open the file on github.com, on the branch main, and press the pencil.
2. Change the word after `effect:` to one of the values below.
3. Press "Commit changes" and commit directly to main.
4. Look at the mark beside the commit. Green: goering.foo shows it. Red: open it, then the red job. `check`: near the end of its log stand the file and what is wrong. Correct the file the same way. `deploy` or `live`: see [Off the main path](../commands.md#off-the-main-path).

The whole setting is this line:

```yaml
effect: snow
```

| Value | What the start page shows |
|---|---|
| `off` | No effect and no button for it. |
| `snow` | Falling snow, and a button at the top that stops and restarts it. |

One value is needed, and there are no others. Whoever stopped the snow in their browser does not see it until they press the button again. A device that is set to reduced motion shows neither the snow nor the button.
