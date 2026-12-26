// Tests of scripts/check-live.ts against the build (dist/, so build first) behind Wrangler. A
// server in front of it alters the answers, as Cloudflare or a wrong deploy would.
import assert from "node:assert/strict";
import { spawn } from "node:child_process";
import { once } from "node:events";
import { createServer } from "node:http";
import type { AddressInfo } from "node:net";
import { text } from "node:stream/consumers";
import { after, before, test } from "node:test";
import { createTestHarness } from "wrangler";

type Answer = { status: number; headers: Headers; body: Buffer };

const wrangler = createTestHarness({
  workers: [{ configPath: "./wrangler.jsonc" }],
});
let alter: (path: string, answer: Answer) => void;
const front = createServer(async ({ url = "" }, response) => {
  const { url: site } = await wrangler.listen();
  const built = await fetch(new URL(url, site), { redirect: "manual" });
  const { status, headers } = built;
  const body = Buffer.from(await built.arrayBuffer());
  const answer = { status, headers: new Headers(headers), body };
  // They describe the compressed body, which fetch has unpacked.
  for (const name of ["content-encoding", "transfer-encoding"])
    answer.headers.delete(name);
  alter(url, answer);
  response.writeHead(answer.status, Object.fromEntries(answer.headers));
  response.end(answer.body);
});

before(async () => {
  await wrangler.listen();
  await once(front.listen(0, "localhost"), "listening");
});
after(async () => {
  front.close();
  await wrangler.close();
});

async function check(alteration: typeof alter, ...seconds: string[]) {
  alter = alteration;
  const { port } = front.address() as AddressInfo;
  const args = [
    "scripts/check-live.ts",
    `http://localhost:${port}`,
    ...seconds,
  ];
  const run = spawn("node", args);
  const [stderr, [status]] = await Promise.all([
    text(run.stderr),
    once(run, "close"),
    text(run.stdout),
  ]);
  return { status, stderr: stderr.replaceAll(`http://localhost:${port}`, "") };
}

test("is green on the untouched build", async () => {
  assert.deepEqual(await check(() => {}), { status: 0, stderr: "" });
});

const cloudflares = `# content signals of Cloudflare

# BEGIN Cloudflare Managed content

User-agent: GPTBot
Disallow: /

# END Cloudflare Managed Content

`;
test("is green with what Cloudflare adds", async () => {
  const result = await check((path, answer) => {
    answer.headers.set("server", "cloudflare");
    answer.headers.set("etag", `W/${answer.headers.get("etag")}`);
    if (path === "/robots.txt")
      answer.body = Buffer.from(cloudflares + answer.body);
  });
  assert.deepEqual(result, { status: 0, stderr: "" });
});

const append = (addition: string) => (answer: Answer) => {
  answer.body = Buffer.from(answer.body + addition);
};
const wrong: Record<string, [string, (answer: Answer) => void, RegExp]> = {
  "a changed page": ["/imprint", append("<script></script>"), /content/],
  "a changed file": ["/fonts/OFL.txt", append(" "), /content/],
  "a wrong status": ["/", (answer) => (answer.status = 500), /status 500/],
  "a missing header": [
    "/privacy",
    ({ headers }) => headers.delete("content-security-policy"),
    /content-security-policy/,
  ],
  "a header with another value": [
    "/icon.svg",
    ({ headers }) => headers.set("referrer-policy", "origin"),
    /referrer-policy: origin/,
  ],
  "a changed own part of robots.txt": [
    "/robots.txt",
    (answer) => {
      const own = `${answer.body}`.replace("Allow: /", "Disallow: /");
      answer.body = Buffer.from(cloudflares + own);
    },
    /content/,
  ],
  "a robots.txt with a block that is not Cloudflare's": [
    "/robots.txt",
    (answer) => {
      answer.body = Buffer.from(`User-agent: *\nDisallow: /\n${answer.body}`);
    },
    /content/,
  ],
  "a wrong 404 page": [
    "/no/such/page",
    (answer) => (answer.body = Buffer.from("Not found")),
    /content/,
  ],
  "an unknown address that answers 200": [
    "/no/such/page",
    (answer) => (answer.status = 200),
    /status 200/,
  ],
};
for (const [name, [address, change, difference]] of Object.entries(wrong)) {
  test(`is red for ${name} and names the address`, async () => {
    const { status, stderr } = await check((path, answer) => {
      if (path === address) change(answer);
    });
    assert.equal(status, 1);
    const lines = stderr.trim().split("\n");
    assert.equal(lines.length, 1, stderr);
    assert.ok(lines[0].startsWith(`check-live: ${address}: `), stderr);
    assert.match(lines[0], difference);
  });
}

test("asks again for the time given while the new version spreads", async () => {
  let old = 1;
  const spreading = (path: string, answer: Answer) => {
    if (path === "/" && old-- > 0) append("old")(answer);
  };
  assert.deepEqual(await check(spreading, "30"), { status: 0, stderr: "" });
});
