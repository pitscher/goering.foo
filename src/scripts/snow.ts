// The control of the snow: stops and restarts it, and has the browser remember a stop. The
// styles read the class `snowing`.
const { classList } = document.documentElement;
const control = document.querySelector<HTMLButtonElement>(".effect-switch")!;

function run(snowing: boolean) {
  classList.toggle("snowing", snowing);
  control.ariaLabel = control.title = snowing ? "Stop snow" : "Start snow";
}

control.addEventListener("click", () => {
  const snowing = !classList.contains("snowing");
  run(snowing);
  if (snowing) localStorage.removeItem("stopped-effect");
  else localStorage.setItem("stopped-effect", "snow");
});
// Reading may throw where the browser blocks storage: then the page stays without snow.
run(localStorage.getItem("stopped-effect") !== "snow");
control.hidden = false;
