// Loaded in the head before the styles: marks that scripts run and sets the picked theme, so
// that the first paint already has both.
document.documentElement.classList.add("js");
// Reading may throw where the browser blocks storage; nothing after this line needs it.
document.documentElement.dataset.theme = localStorage.getItem("theme") ?? "";
