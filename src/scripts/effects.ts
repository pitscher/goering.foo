// The control of the effects: stops and restarts the one that runs, and has the browser remember
// a stop, which holds for both. The styles read which one runs from the attribute data-effect.
const { dataset } = document.documentElement;
const control = document.querySelector<HTMLButtonElement>(".effect-switch")!;
const effect = control.dataset.setting!;

function run(running: boolean) {
  if (running) dataset.effect = effect;
  else delete dataset.effect;
  control.ariaLabel = control.title = `${running ? "Stop" : "Start"} ${effect}`;
}

control.addEventListener("click", () => {
  const running = !dataset.effect;
  run(running);
  if (running) localStorage.removeItem("stopped-effect");
  else localStorage.setItem("stopped-effect", effect);
});
// Reading may throw where the browser blocks storage: then the page stays without an effect.
run(localStorage.getItem("stopped-effect") === null);
control.hidden = false;
