// The control of the snow: stops and restarts it. The styles read the class `snowing`.
const root = document.documentElement;
const control = document.querySelector<HTMLButtonElement>(".effect-switch")!;

function run(snowing: boolean) {
  root.classList.toggle("snowing", snowing);
  control.ariaLabel = control.title = snowing ? "Stop snow" : "Start snow";
}

control.addEventListener("click", () =>
  run(!root.classList.contains("snowing")),
);
run(true);
control.hidden = false;
