// The theme picker: shows which theme is picked, applies another one and has the browser
// remember it. public/theme.js brings it back when a page opens.
const root = document.documentElement;
const buttons = document.querySelectorAll<HTMLButtonElement>(".theme button");

function showPicked() {
  for (const button of buttons)
    button.ariaPressed = String(
      button.value === (root.dataset.theme || "system"),
    );
}

function pick(theme: string) {
  root.dataset.theme = theme === "system" ? "" : theme;
  showPicked();
  if (theme === "system") localStorage.removeItem("theme");
  else localStorage.setItem("theme", theme);
}

for (const button of buttons)
  button.addEventListener("click", () => pick(button.value));
showPicked();
