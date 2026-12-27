// The control of the effects: stops and restarts the one that runs, and has the browser remember
// a stop, which holds for both. The styles read which one runs from the attribute data-effect.
import { effectOn } from "./season";

const { dataset } = document.documentElement;
const control = document.querySelector<HTMLButtonElement>(".effect-switch")!;
const { setting } = control.dataset;
const effect = setting === "auto" ? effectOn(new Date()) : setting;

function run(running: boolean) {
  if (running) dataset.effect = effect;
  else delete dataset.effect;
  control.ariaLabel = control.title = `${running ? "Stop" : "Start"} ${effect}`;
}

if (effect) {
  // Under `auto` the control comes with the glyphs of both effects.
  control.querySelector(`span:not([data-glyphs="${effect}"])`)?.remove();
  control.addEventListener("click", () => {
    const running = !dataset.effect;
    run(running);
    if (running) localStorage.removeItem("stopped-effect");
    else localStorage.setItem("stopped-effect", effect);
  });
  // Reading may throw where the browser blocks storage: then the page stays without an effect.
  run(localStorage.getItem("stopped-effect") === null);
  control.hidden = false;
}
