#!/bin/bash
# Tests for scripts/check-comments.sh. A case writes one file into an empty temporary git
# repository and compares the check's exit code and the line numbers it names.
set -u
check=$(cd "$(dirname "$0")" && pwd)/check-comments.sh
tmp=$(mktemp -d) && trap 'rm -rf "$tmp"' EXIT
# Nothing here may reach the real repository or the user's git configuration.
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
cd "$tmp" && git init -q . || exit 1
expect() { if [ "$1" = "$2" ]; then pass=$((pass + 1)); else fail=$((fail + 1)); echo "FAIL (want $1, got $2): $3"; fi; }
cases() { # reads lines of "<exit code>:<line numbers named> <file name> <content for printf %b>"
  local want name body out code
  while read -r want name body; do
    printf '%b' "$body" >"$name"
    out=$("$check" 2>&1); code=$?
    # A pass must print nothing, so there the whole output stands in for the line numbers.
    [ "$code" -eq 0 ] || out=$(printf '%s\n' "$out" | sed -n 's/^[^:]*:\([0-9][0-9]*\): .*/\1/p' | paste -sd, -)
    expect "$want" "$code:$out" "$name: $body"
    rm -f "$name"
  done
}
pass=0 fail=0 h='#!/bin/bash\n# Prints a greeting for tests.\n' c='/* The styles of the comment test. */\n'

# The header: after a shebang, doctype or directive, at least five words, at most 3 lines.
cases <<EOF
1:2 a.sh #!/bin/bash\necho hi\n
1:1 a.sh #!/bin/bash\n
1:1 a.sh
0: a.sh ${h}echo hi\n
1:2 a.sh #!/bin/bash\n# Prints a short greeting.\necho hi\n
0: a.sh #!/bin/bash\n\n# shellcheck shell=bash\n# Prints a greeting,\n# for the\n# test.\necho hi\n
1:2 a.sh #!/bin/bash\n# Prints a greeting,\n# for\n# the\n# test.\necho hi\n
1:1 a.sh # LONG: a header takes no exception.\n# Two.\n# Three.\n# Four.\necho hi\n
1:3 a.sh #!/bin/bash\n# shellcheck disable=SC2034\nx=1\n
0: a.html <!doctype html>\n<!-- The page of the comment test. -->\n<p>x</p>\n
1:2 a.html <!DOCTYPE html>\n<p>x</p>\n
1:1 a.js /** @type {HTMLTextAreaElement | null} */ const box = null\n
0: a.ts // @ts-nocheck\n// The types of the comment test.\nexport {}\n
1:2 a.ts // @ts-nocheck\nexport {}\n
EOF

# Any other block: at most 3 lines, unless its first line starts with LONG: and a reason. A
# blank line, code or a directive ends a block; a comment behind code is none.
cases <<EOF
1:4 a.sh $h\n  # One.\n  # Two.\n\t# Three.\n  # Four.\necho hi\n
0: a.sh $h\n# One.\n# Two.\n# Three.\necho hi\n
0: a.sh $h\n# LONG: the table below needs a legend.\n# Two.\n# Three.\n# Four.\necho hi\n
1:4 a.sh $h\n# LONG:\n# Two.\n# Three.\n# Four.\necho hi\n
1:4,9,14 a.sh $h\n# LONG: .\n# Two.\n# Three.\n# Four.\n\n# LONG the colon is missing.\n# Two.\n# Three.\n# Four.\n\n# long: in lower case.\n# Two.\n# Three.\n# Four.\necho hi\n
1:4 a.sh $h\n# One.\n# LONG: the reason comes too late.\n# Three.\n# Four.\necho hi\n
1:4 a.sh $h\n# See LONG: not at the start.\n# Two.\n# Three.\n# Four.\necho hi\n
0: a.sh $h\n# One.\n# Two.\n# Three.\n\n# Four.\n# Five.\necho hi\n
0: a.sh ${h}a=1 # One.\nb=2 # Two.\nc=3 # Three.\nd=4 # Four.\n
0: a.sh $h\n# One.\n# Two.\n# Three.\n# shellcheck disable=SC2034\n# Four.\n# Five.\nx=1\n
1:2,5 a.sh #!/bin/bash\n# Too short.\n\necho hi\n# One.\n# Two.\n# Three.\n# Four.\n
EOF

# The other marks: a # is no mark there, and comment lines that follow each other are one
# block whatever their marks. No run goes through a line with code behind the end mark.
cases <<EOF
1:3 a.css $c\n/* One.\n   Two.\n   Three.\n   Four. */\np { color: red }\n
0: a.css $c\n/* One.\n   Two.\n   Three. */\n#a,\n#b,\n#c,\n#d { color: red }\n
1:1 a.css /*\n  The styles of the\n  comment test.\n*/\n
1:1 a.js /* The script of the comment test. */\n/* One. */\n/* Two. */\n/* Three. */\nlet x\n
0: a.js /* The script of the comment test. */\n\n// One.\n// Two.\n// Three.\n/* Four. */ let a\n/* Five.\n   Six.\n   Seven. */ let b\n// Eight.\n// Nine.\n
1:3 a.html <!-- The page of the comment test. -->\n<p>x</p>\n<!--\nOne.\nTwo.\n-->\n
0: a.html <!-- The page of the comment test. -->\n<p>x</p>\n<!-- One.\nTwo.\nThree. -->\n
1:3 a.html <!-- The page of the comment test. -->\n<p>x</p>\n  <!-- One. -->\n  <!-- Two. -->\n\t<!-- Three. -->\n  <!-- Four. -->\n
1:3 a.ts // The types of the comment test.\n\n  // One.\n  // Two.\n\t// Three.\n  // Four.\nexport {}\n
1:3 a.ts // The types of the comment test.\n\n// One.\n/* Two.\n   Three. */\n// Four.\nexport {}\n
0: a.ts // The types of the comment test.\n\n// LONG: the protocol needs its table.\n// Two.\n// Three.\n// Four.\nexport {}\n
0: a.html <!-- The page of the comment test. -->\n<p>x</p>\n<!-- LONG: the table needs a legend.\nTwo.\nThree.\nFour. -->\n<style>\n/** LONG: the table needs a legend.\n   Two.\n   Three.\n   Four. */\n</style>\n
EOF

# The further covered types, a file without an extension, and what is not covered.
cases <<EOF
1:1 a.yml name: ci\n
0: a.yml # The workflow of the comment test.\nname: ci\n
1:1 a.yaml key: value\n
0: a.yaml # The data of the comment test.\nkey: value\n
1:1 a.toml title = "x"\n
0: a.toml # The settings of the comment test.\ntitle = "x"\n
1:1 a.jsonc { "a": 1 }\n
0: a.jsonc // The settings of the comment test.\n{ "a": 1 }\n
1:1 a.bash echo hi\n
1:1 a.js let x\n
1:1 a.mjs let x\n
1:1 a.cjs let x\n
1:1 a.tsx let x\n
1:1 a.jsx let x\n
1:1 a.astro <p>x</p>\n
1:2 a.astro ---\nconst x = 1\n---\n
0: a.astro ---\n// The page of the comment test.\nconst x = 1\n---\n\n<p>x</p>\n{/* One.\nTwo.\nThree. */}\n
1:5 a.astro ---\n// The page of the comment test.\n---\n\n{/* One.\nTwo.\nThree.\nFour. */}\n<p>x</p>\n
1:2 hook #!/bin/sh\necho hi\n
1:2 hook #!/bin/bash\necho hi\n
0: hook #!/bin/sh\n# The hook of the comment test.\necho hi\n
0: notes Text without a comment.\n
0: a.json { "a": 1 }\n
0: a.md Text without a comment.\n
0: a.dc.html <p>artboard</p>\n
EOF

# The output of a failure: one "file:line: what" line per violation, then the rule.
printf '#!/bin/bash\necho hi\n' >a.sh; out=$("$check" 2>&1)
[[ $out == "a.sh:2: "*$'\n'"check-comments: "* && $(wc -l <<<"$out") -eq 2 ]]; expect 0 $? "output of a failure: $out"
git add a.sh; "$check" >/dev/null 2>&1; expect 1 $? "a tracked file is checked too"
echo "test-checks: $pass passed, $fail failed"; [ "$fail" -eq 0 ]
