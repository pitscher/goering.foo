// Tests of scripts/check-inline.ts: which built pages the search for inline code refuses.
import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { test } from "node:test";

function search(html?: string) {
  const dir = mkdtempSync(join(tmpdir(), "check-inline-"));
  try {
    if (html !== undefined) writeFileSync(join(dir, "page.html"), html);
    return spawnSync("node", ["scripts/check-inline.ts", dir], {
      encoding: "utf8",
    });
  } finally {
    rmSync(dir, { recursive: true });
  }
}

const refused = {
  "an inline script": `<head><script>let x</script></head>`,
  "an inline module": `<script type="module">let x</script>`,
  "a script whose src is only in another attribute": `<script data-note=" src=x">let x</script>`,
  "an inline style": `<head><style>p { color: red }</style></head>`,
  "a style attribute": `<p class="a" style="color: red">x</p>`,
  "a style attribute on a line of its own": `<p\n  title="a > b"\n  style="color: red"\n>x</p>`,
};
for (const [name, html] of Object.entries(refused)) {
  test(`refuses ${name}`, () => {
    const { status, stderr } = search(html);
    assert.equal(status, 1);
    assert.match(stderr, /page\.html/);
  });
}

test("accepts files of their own and the word style in a text", () => {
  const { status, stderr } = search(
    `<link rel="stylesheet" href="/a.css"><script src="/a.js"></script><script type="module" src="/b.js"></script><p title="a style=b">No style="x" here.</p>`,
  );
  assert.equal(stderr, "");
  assert.equal(status, 0);
});

test("refuses a folder without a page", () => {
  assert.equal(search().status, 1);
});
