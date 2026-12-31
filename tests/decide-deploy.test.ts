// Tests of scripts/decide-deploy.sh: which push to main is deployed, in throwaway repositories.
import assert from "node:assert/strict";
import { execFileSync, spawnSync } from "node:child_process";
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join, resolve } from "node:path";
import { after, test } from "node:test";

const script = resolve("scripts/decide-deploy.sh");
const dir = mkdtempSync(join(tmpdir(), "decide-deploy-"));
after(() => rmSync(dir, { recursive: true }));

// Without the settings of the machine, which may ask for a signature or a hook.
const env = {
  ...process.env,
  GIT_CONFIG_GLOBAL: "/dev/null",
  GIT_CONFIG_SYSTEM: "/dev/null",
  GIT_AUTHOR_NAME: "test",
  GIT_AUTHOR_EMAIL: "test@example.com",
  GIT_COMMITTER_NAME: "test",
  GIT_COMMITTER_EMAIL: "test@example.com",
};
const git = (cwd: string, ...args: string[]) =>
  execFileSync("git", args, { cwd, env, encoding: "utf8" }).trim();

/** Decides for a push of the commits `pushed`; main has got the commits `since` afterwards. */
function decide(name: string, pushed: string[], since: string[] = []) {
  const github = join(dir, name, "github");
  const runner = join(dir, name, "runner");
  const commit = (file: string) => {
    mkdirSync(dirname(join(github, file)), { recursive: true });
    writeFileSync(join(github, file), `${Math.random()}`);
    git(github, "add", ".");
    git(github, "commit", "-m", `change ${file}`);
    return git(github, "rev-parse", "HEAD");
  };
  git(dir, "init", "-q", "-b", "main", github);
  const before = commit("src/page");
  const [head] = pushed.map(commit).reverse();
  git(dir, "clone", "-q", github, runner);
  since.forEach(commit);
  const { status, stdout, stderr } = spawnSync(script, [before], {
    cwd: runner,
    env,
    encoding: "utf8",
  });
  assert.equal(status, 0, stderr);
  assert.equal(git(runner, "rev-parse", "HEAD"), head);
  return { stdout, stderr };
}

test("deploys a push that changes the site", () => {
  const { stdout } = decide("site", ["src/page", "docs/brief.md"]);
  assert.equal(stdout, "deploy=true\n");
});

test("does not deploy a push that touches only docs", () => {
  const docs = ["docs/a/brief.md", "STATE.md", "README.md"];
  const { stdout, stderr } = decide("docs", docs);
  assert.equal(stdout, "deploy=false\n");
  assert.match(stderr, /only docs/);
});

const setup = ["CLAUDE.md", ".claude/hooks/guard.sh", ".githooks/pre-push"];
for (const path of setup) {
  const name = path.split("/")[0];

  test(`does not deploy a push that touches only ${name}`, () => {
    const { stdout, stderr } = decide(`${name}-only`, [path, "docs/a.md"]);
    assert.equal(stdout, "deploy=false\n");
    assert.ok(stderr.includes(name), stderr);
  });

  test(`deploys a push that touches ${name} and the site`, () => {
    const { stdout } = decide(`${name}-mix`, ["src/page", path]);
    assert.equal(stdout, "deploy=true\n");
  });
}

for (const path of [
  "src/CLAUDE.md",
  "CLAUDE.md.txt",
  ".claude-old/a.sh",
  ".githooks.sh",
])
  test(`deploys a push that touches ${path}, which only looks similar`, () => {
    const { stdout } = decide(`similar/${path}`, [path]);
    assert.equal(stdout, "deploy=true\n");
  });

test("deploys when only the setup has changed on main since", () => {
  const { stdout } = decide("setup-since", ["src/page"], setup);
  assert.equal(stdout, "deploy=true\n");
});

test("does not deploy when the site has changed since, before the setup did", () => {
  const since = ["src/page", ...setup];
  const { stdout, stderr } = decide("mix-since", ["src/page"], since);
  assert.equal(stdout, "deploy=false\n");
  assert.match(stderr, /main has moved on.*\n.*change src\/page\n$/);
});

test("deploys when only docs have changed on main since", () => {
  const since = ["docs/a/brief.md", "STATE.md", "README.md"];
  const { stdout } = decide("docs-since", ["src/page"], since);
  assert.equal(stdout, "deploy=true\n");
});

test("does not deploy when the site has changed on main since", () => {
  const since = ["src/page", "STATE.md"];
  const { stdout, stderr } = decide("site-since", ["src/page"], since);
  assert.equal(stdout, "deploy=false\n");
  assert.match(stderr, /main has moved on.*\n.*change src\/page/);
});
