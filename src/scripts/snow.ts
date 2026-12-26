// The control of the snow: stops and restarts it. The styles read the class `snowing`.
const { classList } = document.documentElement;
const control = document.querySelector<HTMLButtonElement>(".effect-switch")!;

function run(snowing: boolean) {
  classList.toggle("snowing", snowing);
  control.ariaLabel = control.title = snowing ? "Stop snow" : "Start snow";
}

control.addEventListener("click", () => run(!classList.contains("snowing")));
run(true);
control.hidden = false;
