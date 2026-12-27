// The content files that the owner edits, and what the build accepts in them.
import { defineCollection } from "astro:content";
import { glob } from "astro/loaders";
import { z } from "astro/zod";

// One entry per file, so a list keeps the order of its file: a collection does not.
const file = (name: string) =>
  glob({
    base: "src/content",
    pattern: `${name}.yaml`,
    generateId: () => name,
  });

const text = z.string().trim().min(1);

const tool = z.strictObject({
  id: text,
  name: text,
  description: text,
  address: z.url().startsWith("https://"),
  state: z.enum(["open", "planned", "private"]),
});

const tools = defineCollection({
  loader: file("tools"),
  schema: z.strictObject({
    tools: z
      .array(tool)
      .min(1)
      .refine(
        (list) => new Set(list.map(({ id }) => id)).size === list.length,
        {
          error: "Two tools have the same id.",
        },
      ),
  }),
});

const start = defineCollection({
  loader: file("start"),
  schema: z.strictObject({
    title: text,
    description: text,
    headline: text,
    lead: text,
    label: text,
    placeholder: text,
    key_hint: text,
    no_match: text,
    one_match: text,
    matches: text,
  }),
});

const effects = defineCollection({
  loader: file("effects"),
  schema: z.strictObject({
    effect: z.enum(["off", "snow", "fireworks", "auto"]),
  }),
});

// The words under the headline are the Markdown below these values.
const texts = defineCollection({
  loader: glob({ base: "src/content", pattern: "*.md" }),
  schema: z.strictObject({ title: text, headline: text }),
});

export const collections = { tools, start, effects, texts };
