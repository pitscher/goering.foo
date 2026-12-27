// The fireworks: two rockets take turns, and each new one gets a place, a kind, colours and a size
// drawn at random. The numbers are those of docs/design/pages; start.css shapes and moves the dots.

/** For a window below this width: the rocket's and the bursts' px, largest first, each burst with
 * its dots' px, and the places in percent of the window. */
const layouts = [
  {
    below: 720,
    rocket: 3,
    sizes: [
      [170, 3],
      [128, 2.5],
      [102, 2.1],
      [72, 1.8],
      [54, 1.5],
    ],
    places: [
      [39.8, 10.7],
      [64.5, 88.2],
      [37.9, 61.5],
      [14.2, 33.5],
      [82.2, 70.7],
      [91.6, 19.7],
      [12, 7.4],
      [23.8, 87.6],
      [87.5, 95.2],
      [19.7, 22.6],
      [8.3, 56.2],
      [71.1, 7.7],
      [88.1, 82.8],
      [17.5, 73.1],
      [83.4, 57.3],
      [65, 95.3],
      [61.3, 26.5],
      [34.1, 72.9],
      [34.3, 2.6],
      [79.6, 33.4],
      [61.7, 78.9],
      [8.4, 63],
    ],
  },
  {
    below: 1024,
    rocket: 4,
    sizes: [
      [259, 4],
      [194, 3.25],
      [155, 2.75],
      [110, 2.25],
      [83, 1.9],
    ],
    places: [
      [50.4, 18.8],
      [90.8, 76.2],
      [50.2, 46.8],
      [31.5, 82.4],
      [14.6, 49.8],
      [57.7, 8.1],
      [70, 68.7],
      [18.5, 22.4],
      [8.3, 93.3],
      [85.5, 50],
      [20.5, 4.2],
      [58.3, 85.8],
      [90.7, 65.3],
      [40.8, 4.9],
      [15, 63.5],
      [63.7, 56.8],
      [81.3, 17.7],
      [11.3, 78.4],
      [7.6, 7.5],
      [42.6, 62.6],
      [88.4, 89.9],
      [29.2, 95.6],
    ],
  },
  {
    below: Infinity,
    rocket: 5,
    sizes: [
      [360, 4.5],
      [270, 3.75],
      [216, 3.25],
      [153, 2.75],
      [115, 2.25],
    ],
    places: [
      [59.1, 51.8],
      [25.8, 43.5],
      [53, 13.2],
      [92.2, 57.4],
      [57.9, 84.3],
      [35.7, 20],
      [92.1, 86.3],
      [88.1, 19],
      [5.1, 73.9],
      [40.2, 57.4],
      [69.3, 21.7],
      [10.6, 41.4],
      [40.9, 85.2],
      [77.6, 93.4],
      [73.7, 39.2],
      [36.7, 6.2],
      [21.4, 77.9],
      [8.3, 12.5],
      [71.2, 9],
      [75, 66.6],
      [24, 16.8],
      [5.1, 92.8],
    ],
  },
];
/** How much smaller the rocket of each size is. */
const rocketScales = [1, 0.85, 0.75, 0.65, 0.55];
/** The kinds of burst with their least and greatest angle. */
const kinds = [
  ["peony", -54, 26],
  ["palm", -18, 5],
  ["ring", -56, 10],
  ["saturn", -23, 25],
  ["willow", -8, 9],
  ["crosses", -30, 19],
] as const;
/** The colour outside, which is also the rocket's, and the one inside; `edge` is that of a few sparks. */
const colours = [
  ["mint", "edge"],
  ["rose", "edge"],
  ["gold", "edge"],
  ["blue", "edge"],
  ["violet", "edge"],
  ["rose", "mint"],
  ["mint", "violet"],
  ["violet", "gold"],
  ["gold", "blue"],
  ["blue", "rose"],
];

const between = (least: number, greatest: number) =>
  least + Math.random() * (greatest - least);
const indexIn = (list: readonly unknown[]) =>
  Math.floor(Math.random() * list.length);
const draw = <T>(list: readonly T[]) => list[indexIn(list)];

let places: number[] = [];
let last: { kind?: string; size?: number; first?: string } = {};

function launch(shot: HTMLElement) {
  const [rocket, burst] = shot.children as HTMLCollectionOf<HTMLElement>;
  const layout = layouts.find(({ below }) => innerWidth < below)!;
  if (places.length === 0) places = [...layout.places.keys()];
  const [x, y] = layout.places[places.splice(indexIn(places), 1)[0]];
  const [kind, least, greatest] = draw(
    kinds.filter(([kind]) => kind !== last.kind),
  );
  const size = draw(
    [...layout.sizes.keys()].filter((size) => size !== last.size),
  );
  const [first, second] = draw(
    colours.filter(([first]) => first !== last.first),
  );
  last = { kind, size, first };

  burst.dataset.kind = kind;
  burst.style.rotate = `${between(least, greatest)}deg`;
  shot.style.left = `${x}%`;
  shot.style.top = `${y}%`;
  shot.style.color = `var(--${first})`;
  const [width, dot] = layout.sizes[size];
  const neutral = second === "edge";
  for (const [name, value] of Object.entries({
    // From the side of the middle, so that every rocket starts inside the window.
    "--drift": `${between(2, 8) * (x < 50 ? 1 : -1)}vw`,
    "--rocket": `${layout.rocket * rocketScales[size]}px`,
    "--size": `${width}px`,
    "--dot": `${dot}px`,
    "--second": `var(--${second})`,
    // Sparks and an inner ball do not lie on the same dots.
    "--spark": neutral ? `var(--${second})` : "currentcolor",
    "--inner": neutral ? "currentcolor" : `var(--${second})`,
  }))
    shot.style.setProperty(name, value);

  // The burst's animations start over in step with the rocket's, which never stops.
  const { delay, duration, progress } = rocket
    .getAnimations()[0]
    .effect!.getComputedTiming();
  for (const animation of burst.getAnimations({ subtree: true }))
    animation.currentTime = delay! + progress! * Number(duration);
}

const layer = document.querySelector<HTMLElement>(".fireworks")!;
// Without a frame drawn, as in a hidden tab or a stopped effect, no event comes and nothing is done.
for (const type of ["animationstart", "animationiteration"] as const)
  layer.addEventListener(type, ({ animationName, target }) => {
    if (animationName === "rise")
      launch((target as HTMLElement).parentElement!);
  });
