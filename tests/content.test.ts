// Tests of the content files: what the gate refuses in them beyond what YAML and Astro refuse
// anyway, and how the list, a text and the effect reach the pages. No test counts on the owner's
// words, tools or effect.
import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { cpSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import { test } from "node:test";
import { stripVTControlCharacters } from "node:util";

/** A copy of the site. It lies inside the repository, so that it finds node_modules. */
const site = "test-results/site";
rmSync(site, { recursive: true, force: true });
for (const path of [
  "src",
  "public",
  "scripts",
  "package.json",
  "astro.config.ts",
])
  cpSync(path, join(site, path), { recursive: true });

/** Runs a script of package.json in the copy, whose content is the owner's but for these files.
 * A file without a text is missing. */
function run(script: string, files: Record<string, string | undefined>) {
  const content = join(site, "src/content");
  cpSync("src/content", content, { recursive: true });
  for (const [file, text] of Object.entries(files))
    if (text === undefined) rmSync(join(content, file));
    else writeFileSync(join(content, file), text);
  const { status, stdout, stderr } = spawnSync("npm", ["run", "-s", script], {
    cwd: site,
    encoding: "utf8",
  });
  // In CI the tools colour their output, which puts escape codes inside the messages.
  return { status, output: stripVTControlCharacters(stdout + stderr) };
}
const page = (name: string) =>
  readFileSync(join(site, `dist/${name}.html`), "utf8");

test("the list and a text reach the page as they are written", () => {
  const words = `"Plain" 'words' -- and it's --- all... said.`;
  const { status, output } = run("build", {
    "tools.yaml": `tools:
  - { id: gist, name: Gist, description: A, address: https://gist.example, state: private }
  - { id: beacon, name: Beacon, description: B, address: https://beacon.example, state: open }
  - { id: atlas, name: Atlas, description: C, address: https://atlas.example, state: planned }
  - { id: crate, name: Crate, description: D, address: https://crate.example, state: open }
`,
    "imprint.md":
      "---\ntitle: A\nheadline: B\ndescription: It's one.\n---\n\nC\n",
    "privacy.md": `---\ntitle: D\nheadline: E\ndescription: It's two.\n---\n\n${words}\n`,
  });
  assert.equal(status, 0, output);
  const rows = page("index").match(/<li>.*?<\/li>/gs)!;
  assert.deepEqual(
    rows.map((row) => [
      row.match(/Gist|Beacon|Atlas|Crate/)?.[0],
      row.match(/href="(.*?)"/)?.[1],
    ]),
    [
      ["Gist", undefined],
      ["Beacon", "https://beacon.example"],
      ["Atlas", undefined],
      ["Crate", "https://crate.example"],
    ],
  );
  const text = page("privacy").replace(/&quot;|&#34;/g, '"');
  assert.ok(text.replace(/&#39;/g, "'").includes(words), text);
  for (const [name, title, headline, description] of [
    ["imprint", "A", "B", "It's one."],
    ["privacy", "D", "E", "It's two."],
  ])
    for (const part of [
      `<title>${title}</title>`,
      `"og:title" content="${headline}"`,
      `"description" content="${description}"`,
      `"og:description" content="${description}"`,
    ])
      assert.ok(page(name).includes(part), `${name}: ${part}`);
});

test("each effect puts its layer and one control on the start page only", () => {
  const scripts = () =>
    [...page("index").matchAll(/<script\b.*?\ssrc="(.*?)"/g)].map(
      ([, src]) => src,
    );
  /** Which parts of the effects each page holds. */
  const parts = () =>
    ["index", "imprint", "privacy", "404"].map((name) =>
      page(name).match(/(?<=class=")(?:snow|fireworks|effect-switch)\b/g),
    );
  const build = (effect: string) => {
    const { status, output } = run("build", {
      "effects.yaml": `effect: ${effect}\n`,
    });
    assert.equal(status, 0, output);
    return { parts: parts(), scripts: scripts() };
  };
  const off = build("off");
  assert.deepEqual(off.parts, [null, null, null, null]);

  for (const [effect, layers] of [
    ["snow", ["snow"]],
    ["fireworks", ["fireworks"]],
    ["auto", ["snow", "fireworks"]],
  ] as const) {
    const on = build(effect);
    assert.deepEqual(
      on.parts,
      [[...layers, "effect-switch"], null, null, null],
      effect,
    );
    assert.ok(on.scripts.length > off.scripts.length, effect);
    assert.deepEqual(
      on.scripts.filter((script) => off.scripts.includes(script)),
      off.scripts,
      effect,
    );
  }
});

test("the build refuses a wrong value, a text of spaces and an id used twice", () => {
  const { status, output } = run("build", {
    "tools.yaml": `tools:
  - { id: a, name: A, description: A, address: https://a.example, state: open, color: mint }
  - { id: b, name: B, description: B, address: http://b.example, state: open }
  - { id: b, name: C, description: " ", address: https://c.example, state: open }
`,
  });
  assert.notEqual(status, 0);
  for (const problem of [
    'tools.0: Unrecognized key: "color"',
    'tools.1.address: Invalid string: must start with "https://"',
    "tools.2.description: Too small",
    "tools: Two tools have the same id.",
  ])
    assert.ok(output.includes(problem), `${problem}\n${output}`);
});

test("the build refuses an empty list", () => {
  const { status, output } = run("build", { "tools.yaml": "tools: []\n" });
  assert.notEqual(status, 0);
  assert.match(output, /tools: Too small/);
});

test("the build refuses a missing effects file and an unknown effect, and names the file", () => {
  for (const text of [undefined, "effect: rain\n"]) {
    const { status, output } = run("build", { "effects.yaml": text });
    assert.notEqual(status, 0, output);
    assert.match(output, /src\/content\/effects\.yaml/);
  }
});

test("check:content refuses a text cut off at a # and a file without words", () => {
  const { status, output } = run("check:content", {
    "tools.yaml": '# Comment #1.\na: "Rule #1"\nb: C# and a#b\n',
    "start.yaml": "a: Our #1 rule\nb: All of them\n  are #1 here.\n",
    "imprint.md": "---\ntitle: A\n---\n\n# Headline\n\nWords #1.\n",
    "privacy.md": "---\ntitle: Our #1 rule\n---\n\n",
  });
  assert.equal(status, 1);
  const places = output.matchAll(/^src\/content\/(\S+): /gm);
  assert.deepEqual([...places].map(([, place]) => place).sort(), [
    "privacy.md",
    "privacy.md:2",
    "start.yaml:1",
    "start.yaml:3",
  ]);
});
