// Compares the site at an address with the build in dist/: status, bytes and headers of every
// file, and the answer to an unknown address.
// Usage: node scripts/check-live.ts <address> [seconds to ask again while something differs]
import { readdirSync, readFileSync } from "node:fs";
import { join, relative } from "node:path";
import { setTimeout } from "node:timers/promises";

const site = new URL(process.argv[2]);
const deadline = Date.now() + Number(process.argv[3] ?? 0) * 1000;

const rules = readFileSync("dist/_headers", "utf8")
  .split("\n")
  .filter((line) => line.trim() && !line.startsWith("#"));
const expected = readdirSync("dist", { recursive: true, withFileTypes: true })
  .filter((entry) => entry.isFile() && entry.name !== "_headers")
  .map((entry) => relative("dist", join(entry.parentPath, entry.name)))
  .map((file) => ({
    path: `/${file}`.replace(/(?<=\/)index\.html$|\.html$/, ""),
    file,
    status: 200,
  }));
expected.push({ path: "/no/such/page", file: "404.html", status: 404 });

function headersFor(path: string) {
  const headers = new Headers();
  let applies = false;
  for (const line of rules) {
    if (/^\S/.test(line)) {
      applies = new URLPattern({ pathname: line }).test({ pathname: path });
    } else if (applies) {
      const colon = line.indexOf(":");
      headers.append(line.slice(0, colon).trim(), line.slice(colon + 1));
    }
  }
  return headers;
}

// Cloudflare may put it before the site's own robots.txt, with the comments above it.
const cloudflaresBlock =
  /^(?:#.*\n|\n)*# BEGIN Cloudflare Managed content\n[^]*?\n# END Cloudflare Managed Content\n+/i;

async function differences({ path, file, status }: (typeof expected)[number]) {
  let response: Response;
  let body: string;
  try {
    response = await fetch(new URL(path, site), {
      redirect: "manual",
      signal: AbortSignal.timeout(10_000),
    });
    body = Buffer.from(await response.arrayBuffer()).toString("latin1");
  } catch (error) {
    return [`no answer: ${(error as Error).cause ?? error}`];
  }
  if (path === "/robots.txt") body = body.replace(cloudflaresBlock, "");

  const found: string[] = [];
  if (response.status !== status)
    found.push(`status ${response.status} instead of ${status}`);
  if (body !== readFileSync(join("dist", file), "latin1"))
    found.push(`content differs from dist/${file}`);
  for (const [name, value] of headersFor(path)) {
    const live = response.headers.get(name) ?? "(missing)";
    if (live !== value)
      found.push(`header ${name}: ${live} instead of ${value}`);
  }
  return found;
}

async function compare() {
  const problems = await Promise.all(
    expected.map(async (one) =>
      (await differences(one)).map(
        (difference) => `${new URL(one.path, site)}: ${difference}`,
      ),
    ),
  );
  return problems.flat();
}

let problems = await compare();
while (problems.length > 0 && Date.now() < deadline) {
  await setTimeout(2000);
  problems = await compare();
}
for (const problem of problems) console.error(`check-live: ${problem}`);
if (problems.length === 0)
  console.log(
    `check-live: ${site} serves the build (${expected.length} addresses)`,
  );
process.exitCode = problems.length === 0 ? 0 : 1;
