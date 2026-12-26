// Searches the built pages (dist/, or the folder given) for inline scripts, inline styles and
// style attributes: the Content Security Policy blocks all three.
import { globSync, readFileSync } from "node:fs";
import { join } from "node:path";

const dir = process.argv[2] ?? "dist";
const pages = globSync("**/*.html", { cwd: dir });
const tags = /<[a-z](?:"[^"]*"|'[^']*'|[^>"'])*>/gi;

const problems = pages.flatMap((page) =>
  (readFileSync(join(dir, page), "utf8").match(tags) ?? []).flatMap((tag) => {
    const bare = tag.replace(/"[^"]*"|'[^']*'/g, '""');
    if (/^<script\b/i.test(bare) && !/\ssrc=/i.test(bare))
      return `${page}: inline script ${tag}`;
    if (/^<style\b/i.test(bare)) return `${page}: inline style ${tag}`;
    if (/\sstyle\s*=/i.test(bare)) return `${page}: style attribute in ${tag}`;
    return [];
  }),
);
if (pages.length === 0) problems.push(`no page found in ${dir}`);

for (const problem of problems) console.error(`check-inline: ${problem}`);
process.exitCode = problems.length === 0 ? 0 : 1;
