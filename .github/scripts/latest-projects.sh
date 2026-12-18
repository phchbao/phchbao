#!/usr/bin/env bash
# Rewrites the block between LATEST-PROJECTS markers in README.md with cards
# for the most recently pushed public repos (forks, archived and profile repos excluded).
set -euo pipefail
user="${GITHUB_REPOSITORY_OWNER}"
cards=$(gh api "users/${user}/repos?per_page=100&sort=pushed&type=owner" --jq "
  [.[] | select(.fork|not) | select(.archived|not)
       | select(.name != \"${user}\" and (.name|startswith(\"${user}.github\")|not))][:4][]
  | \"<a href=\\\"\(.html_url)\\\"><img width=\\\"49%\\\" src=\\\"https://github-readme-stats.vercel.app/api/pin/?username=${user}&repo=\(.name)&hide_border=true&description_lines_count=2\\\" alt=\\\"\(.name)\\\"></a>\"")
block=$(printf '<!-- LATEST-PROJECTS:START -->\n%s\n<!-- LATEST-PROJECTS:END -->' "$cards")
python3 - "$block" <<'PY'
import re, sys
p = "README.md"; s = open(p, encoding="utf-8").read()
s = re.sub(r"<!-- LATEST-PROJECTS:START -->.*?<!-- LATEST-PROJECTS:END -->", lambda m: sys.argv[1], s, flags=re.S)
open(p, "w", encoding="utf-8", newline="\n").write(s)
PY
