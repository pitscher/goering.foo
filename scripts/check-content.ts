// Refuses what the build lets through in the content files: a text that YAML cuts off, as " #"
// starts a comment unless the text stands in quotes, and a Markdown file without words.
import { globSync, readFileSync } from "node:fs";

const quoted = /"(?:[^"\\]|\\.)*"|'(?:[^']|'')*'/;
const start = new RegExp(`^\\s*(?:- +)*(?:[\\w-]+:\\s+)?(?:${quoted.source})?`);

function refuse(place: string, problem: string) {
  console.error(`${place}: ${problem}`);
  process.exitCode = 1;
}

for (const file of globSync("src/content/*.{yaml,md}")) {
  let lines = readFileSync(file, "utf8").split("\n");
  if (file.endsWith(".md")) {
    // It holds YAML up to its second line "---" and the words of the page below that line.
    const end = lines.findIndex(
      (line, index) => index > 0 && line.trimEnd() === "---",
    );
    const words = lines.slice(end + 1).join("");
    if (!words.trim())
      refuse(file, 'There are no words under the second line "---".');
    lines = lines.slice(0, end);
  }
  for (const [index, line] of lines.entries()) {
    if (/^\s*#/.test(line) || !/\s#/.test(line.replace(start, ""))) continue;
    refuse(
      `${file}:${index + 1}`,
      'YAML ends a text at " #". Put the text in double quotes; a comment gets a line of its own.',
    );
  }
}
