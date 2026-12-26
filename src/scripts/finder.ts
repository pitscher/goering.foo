// The field and the list of the start page: typing narrows the list, the keys move the
// selection and open the selected tool.
const field = document.querySelector<HTMLInputElement>("#tool-name")!;
const list = document.querySelector<HTMLUListElement>("#tool-list")!;
const statusLine = document.querySelector<HTMLElement>(
  ".results [role=status]",
)!;
const { none, one, many } = statusLine.dataset as Record<string, string>;

let selected: HTMLAnchorElement | undefined;

function openMatches() {
  return [...list.querySelectorAll<HTMLAnchorElement>("li:not(.unmatched) a")];
}

function select(link: HTMLAnchorElement | undefined) {
  selected?.removeAttribute("aria-current");
  link?.setAttribute("aria-current", "true");
  selected = link;
}

function narrow() {
  const typed = field.value.trim().toLowerCase();
  let count = 0;
  for (const tool of list.children) {
    const name = tool.querySelector(".name")!.textContent.toLowerCase();
    const matches = name.includes(typed);
    tool.classList.toggle("unmatched", !matches);
    if (matches) count++;
  }
  select(openMatches()[0]);
  statusLine.classList.toggle("no-match", count === 0);
  statusLine.textContent =
    count === 0
      ? none
      : count === 1
        ? one
        : many.replace("{count}", String(count));
}

/** Moves the selection, and the focus with it if the selected tool has it. */
function move(step: 1 | -1) {
  const links = openMatches();
  const next = selected && links[links.indexOf(selected) + step];
  if (!next) return false;
  if (document.activeElement === selected) next.focus();
  select(next);
  next.scrollIntoView({ block: "nearest" });
  return true;
}

function onKey(event: KeyboardEvent) {
  if (event.isComposing || event.ctrlKey || event.metaKey || event.altKey)
    return;
  const typing = document.activeElement === field;
  switch (event.key) {
    case "/":
      if (typing) return;
      field.focus();
      break;
    case "ArrowDown":
    case "ArrowUp":
      // Where the selection cannot move, the key scrolls the page as usual.
      if (!move(event.key === "ArrowDown" ? 1 : -1) && !typing) return;
      break;
    case "Enter":
      if ((event.target as Element).closest("a, button")) return;
      selected?.click();
      break;
    case "Escape":
      if (field.value) {
        field.value = "";
        narrow();
      } else field.blur();
      return;
    default:
      return;
  }
  event.preventDefault();
}

field.addEventListener("input", narrow);
list.addEventListener("focusin", (event) =>
  select((event.target as Element).closest("a")!),
);
document.addEventListener("keydown", onKey);

select(openMatches()[0]);
// A browser may bring back what was typed before a reload.
if (field.value) narrow();
// Where the hint is hidden, a screen reader would still read it out as the field's description.
if (matchMedia("(hover: hover) and (pointer: fine)").matches)
  field.setAttribute("aria-describedby", "tool-keys");
