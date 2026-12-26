#!/bin/bash
# Comment check for the file types in the `case` below. Fails when a file does not open with a
# comment of at least five words and at most 3 lines, `LONG:` or not, or a later comment block
# has over 3 lines and no `LONG: <reason>`. Whether a comment is needed and true is for review.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

# check <file> <hash>: hash is 1 where # starts a comment, 0 where //, /*, {/* and <!-- do.
check() {
  LC_ALL=C awk -v file="$1" -v hash="$2" '
    function directive(s) {
      return s ~ /^[ \t]*(#|\/\/|\/\*|<!--)[ \t]*(@ts-|shellcheck [a-z-]+=)/
    }
    function complain(line, what) { print file ":" line ": " what; bad = 1 }
    function comment_line() {
      if (!n++) {
        start = NR
        words = 0
        long = $0 ~ /^[ \t]*(#+|\/\/+|[{]?\/\*+|<!--)[ \t]*LONG:[ \t]*[A-Za-z0-9]/
      }
      words += gsub(/[A-Za-z]+/, "&")
    }
    function close_block() {
      if (!n) return
      if (!past_header) {
        if (words < 5) complain(start, "the header comment has fewer than five words")
        if (n > 3) complain(start, "the header comment has " n " lines")
      } else if (n > 3 && !long) complain(start, "the comment has " n " lines")
      n = 0
      past_header = 1
    }
    # A line with code behind the end mark holds more than a comment: no run goes through it.
    function code_behind(s,   at) {
      at = index(s, stop)
      return at && substr(s, at + length(stop)) ~ /[^ \t\r]/
    }
    function comment_ends(s) {
      if (code_behind(s)) close_block()
      if (index(s, stop)) stop = ""
    }
    NR == 1 && (/^#!/ || (!hash && /^---[ \t\r]*$/)) { next }
    stop { comment_line(); comment_ends($0); next }
    !past_header && !n && ($0 ~ /^[ \t\r]*$/ || tolower($0) ~ /^<!doctype/ || directive($0)) { next }
    !directive($0) && (hash ? $0 ~ /^[ \t]*#/ : $0 ~ /^[ \t]*\/\//) { comment_line(); next }
    !directive($0) && !hash && match($0, /^[ \t]*([{]?\/\*|<!--)/) {
      stop = $0 ~ /^[ \t]*</ ? "-->" : $0 ~ /^[ \t]*[{]/ ? "*/}" : "*/"
      rest = substr($0, RLENGTH + 1)
      if (!code_behind(rest)) { comment_line(); comment_ends(rest); next }
      stop = ""
    }
    {
      close_block()
      if (!past_header) complain(NR, "the file does not open with a comment")
      past_header = 1
    }
    END {
      close_block()
      if (!past_header) complain(1, "the file does not open with a comment")
      exit bad + 0
    }
  ' "$1" >&2
}

shebang='^#!.*[/ ](ba|da|k|z)?sh([[:space:]]|$)'
failed=0
while IFS= read -r -d '' file; do
  [[ -f $file ]] || continue
  hash=0
  case ${file##*/} in
    # An artboard file is a byte copy from the design canvas, not code written here.
    *.dc.html) continue ;;
    *.sh | *.bash | *.yml | *.yaml | *.toml) hash=1 ;;
    *.js | *.mjs | *.cjs | *.ts | *.tsx | *.jsx | *.css | *.html | *.astro | *.jsonc) ;;
    *.*) continue ;;
    *)
      first=""
      IFS= read -r first <"$file" || true
      [[ $first =~ $shebang ]] || continue
      hash=1
      ;;
  esac
  check "$file" "$hash" || failed=1
done < <(git ls-files -z --cached --others --exclude-standard)

if [[ $failed -ne 0 ]]; then
  echo "check-comments: a file opens (after the shebang, doctype, frontmatter mark or tool directive) with a comment of at least five words and at most 3 lines that says what the file is for. Any other comment has at most 3 lines, unless its first line starts with LONG: and a reason. Comment lines that follow each other are one comment." >&2
  exit 1
fi
