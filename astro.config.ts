// Astro's configuration: a static site of plain files that a strict Content Security Policy allows.
import { defineConfig } from "astro/config";

export default defineConfig({
  site: "https://goering.foo",
  // Cloudflare would redirect /imprint to /imprint/ if each page were a folder.
  build: { format: "file" },
  // The default drops the space between words and a link on separate lines.
  compressHTML: true,
  // The default turns quotes, dashes and dots into others: a text must stay as it is written.
  // Astro's newer place for this setting needs a package of its own.
  markdown: { smartypants: false },
  // The default puts small scripts and styles into the HTML, where the policy blocks them.
  vite: { build: { assetsInlineLimit: 0 } },
});
