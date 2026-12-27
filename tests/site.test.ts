// Tests of the built site (dist/, so build first) behind Wrangler, which applies the real
// headers. No test counts on the owner's words or tools.
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { after, before, test } from "node:test";
import { createTestHarness } from "wrangler";

const pages = ["/", "/imprint", "/privacy"];
const unknown = "/no/such/page";
const live = "https://goering.foo";
const server = createTestHarness({
  workers: [{ configPath: "./wrangler.jsonc" }],
});
/** The answers at the addresses above and at every address of the site that they name
 * in href, src or url(). */
const answers = new Map<
  string,
  { status: number; headers: Headers; text: string }
>();

before(async () => {
  const { url: site } = await server.listen();
  const paths = [...pages, unknown, "/robots.txt"];
  // The loop also takes the paths that it adds.
  for (const path of paths) {
    if (answers.has(path)) continue;
    // A redirect is an answer of its own: a page must name the final address.
    const response = await fetch(new URL(path, site), { redirect: "manual" });
    const { status, headers } = response;
    const text = await response.text();
    answers.set(path, { status, headers, text });
    const type = headers.get("content-type") ?? "";
    if (!/html|css/.test(type)) continue;
    const named = type.includes("html")
      ? /\s(?:href|src)="(.*?)"/g
      : /url\("?(.*?)"?\)/g;
    for (const [, address] of text.matchAll(named)) {
      const { origin, pathname } = new URL(address, response.url);
      if ([site.origin, live].includes(origin)) paths.push(pathname);
    }
  }
});
after(() => server.close());

const signs: Record<string, string> = {
  "&amp;": "&",
  "&#38;": "&",
  "&quot;": '"',
  "&#34;": '"',
  "&#39;": "'",
  "&lt;": "<",
  "&gt;": ">",
};
/** The words of a piece of HTML: Astro escapes a text and an attribute differently. */
const plain = (html = "") => html.replace(/&#?\w+;/g, (sign) => signs[sign]);

/** What each <meta> with this name says on a page. */
const meta = (path: string, name: string) =>
  [...answers.get(path)!.text.matchAll(/<meta (.*?)="(.*?)" content="(.*?)">/g)]
    .filter(([, , key]) => key === name)
    .map(([, , , content]) => plain(content));

test("every address that the site names is there, without a redirect", () => {
  for (const [path, { status }] of answers)
    assert.equal(status, path === unknown ? 404 : 200, path);
});

test("an unknown address gets the page Not found", () => {
  const { text } = answers.get(unknown)!;
  assert.equal(text, readFileSync("dist/404.html", "utf8"));
});

test("search engines may read everything and find one address per page", () => {
  const robots = answers.get("/robots.txt")!.text.replace(/^#.*\n/gm, "");
  assert.equal(robots.trim(), "User-agent: *\nAllow: /");
  const canonical = (path: string) =>
    answers.get(path)!.text.match(/<link rel="canonical" href="(.*?)">/)?.[1];
  for (const path of pages) assert.equal(canonical(path), live + path);
  assert.equal(canonical(unknown), undefined);
});

test("every answer has the policy, names no referrer and forbids guessing the type", () => {
  for (const [path, { headers }] of answers) {
    assert.equal(
      headers.get("content-security-policy"),
      "default-src 'self'; base-uri 'self'; form-action 'self'; frame-ancestors 'self'",
      path,
    );
    assert.equal(headers.get("referrer-policy"), "no-referrer", path);
    assert.equal(headers.get("x-content-type-options"), "nosniff", path);
  }
});

test("browsers keep the files with a hash in their name, and only those", () => {
  const paths = [...answers.keys()];
  const hashed = paths.filter((path) => /\.[\w-]{8}\.\w+$/.test(path));
  const kept = paths.filter(
    (path) =>
      answers.get(path)!.headers.get("cache-control") ===
      "public, max-age=31536000, immutable",
  );
  assert.deepEqual(kept, hashed);
  for (const type of ["css", "js", "woff2"])
    assert.ok(
      hashed.some((path) => path.endsWith(type)),
      type,
    );
});

test("the theme is set before the styles load, so that no page flashes", () => {
  for (const path of [...pages, unknown])
    assert.match(
      answers.get(path)!.text.split('rel="stylesheet"')[0],
      /<script src="\/theme\.js"><\/script>/,
      path,
    );
});

test("the footer keeps the space between its words and its link", () => {
  for (const path of [...pages, unknown])
    assert.match(
      answers.get(path)!.text.replace(/<.*?>/g, ""),
      /tools by\s+goering\.io/,
      path,
    );
});

test("search engines and link previews get one description per page", () => {
  for (const path of pages) {
    const [description] = meta(path, "description");
    assert.ok(description, path);
    assert.deepEqual(meta(path, "description"), [description], path);
    assert.deepEqual(meta(path, "og:description"), [description], path);
  }
  const lead = answers.get("/")!.text.match(/<\/h1>\s*<p>(.*?)<\/p>/)?.[1];
  assert.deepEqual(meta("/", "description"), [plain(lead)]);
});

test("a link preview names the page, its canonical address and the site", () => {
  for (const path of pages) {
    const headline = answers.get(path)!.text.match(/<h1>(.*?)<\/h1>/)?.[1];
    assert.ok(headline, path);
    for (const [name, content] of [
      ["og:title", plain(headline)],
      ["og:url", live + path],
      ["og:type", "website"],
      ["og:site_name", "goering.foo"],
      ["twitter:card", "summary_large_image"],
    ])
      assert.deepEqual(meta(path, name), [content], `${path} ${name}`);
  }
});

test("the pages share one preview image, whose name holds a hash", () => {
  const [image] = meta("/", "og:image");
  assert.match(
    image,
    /^https:\/\/goering\.foo\/_astro\/[\w-]+\.[\w-]{8}\.png$/,
  );
  for (const path of pages)
    for (const [name, content] of [
      ["og:image", image],
      ["og:image:width", "1200"],
      ["og:image:height", "630"],
      [
        "og:image:alt",
        "The logo of goering.foo: a dark tile with two angle brackets around a mint knot.",
      ],
    ])
      assert.deepEqual(meta(path, name), [content], `${path} ${name}`);
});

test("the preview image is the design's master, and browsers keep it", async () => {
  const [image] = meta("/", "og:image");
  const response = await server.fetch(new URL(image).pathname);
  assert.equal(response.status, 200);
  assert.equal(
    response.headers.get("cache-control"),
    "public, max-age=31536000, immutable",
  );
  const body = Buffer.from(await response.arrayBuffer());
  assert.ok(body.equals(readFileSync("docs/design/link-preview.png")));
  assert.equal(body.toString("latin1", 1, 4), "PNG");
  // A PNG names its width and height at these places.
  assert.deepEqual([body.readUInt32BE(16), body.readUInt32BE(20)], [1200, 630]);
  assert.ok(body.length < 600_000);
});

test("the head of Not found names no address and has no link preview", () => {
  const head = answers.get(unknown)!.text.split("</head>")[0];
  assert.match(head, /<title>goering\.foo: Not found<\/title>/);
  assert.deepEqual(head.match(/<(?:meta|link rel="(?!stylesheet)).*?>/g), [
    '<meta charset="utf-8">',
    '<meta name="viewport" content="width=device-width, initial-scale=1">',
    '<link rel="icon" href="/favicon.ico" sizes="32x32">',
    '<link rel="icon" href="/icon.svg" type="image/svg+xml">',
    '<link rel="apple-touch-icon" href="/apple-touch-icon.png">',
  ]);
});
