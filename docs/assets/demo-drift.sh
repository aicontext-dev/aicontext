#!/usr/bin/env bash
# Records the terminal session shown at the top of README.md and the website: generate two instruction files, change
# one rule, let the check catch the drift, regenerate. The commands are typed by this script and run in a real terminal
# with the released CLI; their output is not edited.
#
# Regenerate the GIF when a release changes this output (Linux, from the repository root):
#
#   asciinema rec --overwrite --headless --window-size 90x26 --idle-time-limit 2 \
#     --command "bash docs/assets/demo-drift.sh <aicontext>" /tmp/demo-drift.cast
#   agg --theme github-dark --last-frame-duration 6 /tmp/demo-drift.cast docs/assets/demo-drift.gif
#
# <aicontext> is the standalone binary from aicontext-linux-x64.tar.gz of the release. Needs asciinema 3, agg and git.
# The session works on a copy of demos/01-basics/project in /tmp/aicontext-demo.
set -uo pipefail

bin="$(cd "$(dirname "${1:?usage: demo-drift.sh <aicontext>}")" && pwd)/$(basename "$1")"
repo="$(cd "$(dirname "$0")/../.." && pwd)"
demo=/tmp/aicontext-demo
tools=/tmp/aicontext-demo-bin

# Not shown: the sources of demo 01 in a fresh git repository, and the CLI on the PATH.
rm -rf "$demo" "$tools"
mkdir -p "$demo" "$tools"
cp "$bin" "$tools/aicontext"
cp -R "$repo/demos/01-basics/project/." "$demo/"
cd "$demo" || exit 1
find . -type f -exec sed -i 's/\r$//' {} +
git -c init.defaultBranch=main init -q
git config user.name "AIContext demo"
git config user.email "demo@example.invalid"
git add -A && git commit -qm "Add instruction sources"
export PATH="$tools:$PATH" GIT_PAGER=cat
clear

prompt=$'\e[1;34maicontext-demo\e[0m $ '
# Types a command (a line starting with # is a shell comment), runs it, then waits.
run() {
  local delay=0.045 i
  [ "${1:0:1}" = "#" ] && delay=0.02
  printf '%s' "$prompt"
  for ((i = 0; i < ${#1}; i++)); do printf '%s' "${1:i:1}"; sleep "$delay"; done
  sleep 0.4
  printf '\n'
  eval "$1"
  sleep "${2:-1.5}"
}

run '# Generate both instruction files from .aicontext/' 0.2
run 'aicontext export --target all'
run 'git add -A && git commit -qm "Generate instructions"' 0.8
run '# Change one rule in the source' 0.2
run "echo '- Show exit codes in examples.' >> .aicontext/constraints.md" 0.8
run '# In CI: the generated files are now stale' 0.2
run 'aicontext export --target all --check; echo "exit code: $?"' 2.5
run '# Regenerate them and review the change' 0.2
run 'aicontext export --target all'
run 'git diff --stat' 3
printf '%s' "$prompt"
sleep 1