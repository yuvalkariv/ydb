#!/usr/bin/env bash
set -e

USE_BLAME=false

# Parse flags
while getopts "b" opt; do
  case $opt in
    b) USE_BLAME=true ;;
    *) ;;
  esac
done
shift $((OPTIND - 1))

if [ -z "$1" ]; then
  echo "Usage: gh_show_file.sh [-b] <path-relative-to-git-root>"
  exit 1
fi

# Get git root
GIT_ROOT=$(git rev-parse --show-toplevel)

# Strip git root if user passed an absolute or prefixed path
INPUT_PATH="$1"
INPUT_PATH="${INPUT_PATH#"$GIT_ROOT"/}"

# Normalize path (portable: macOS + Linux)
REL_PATH=$(cd "$GIT_ROOT" && python3 - <<EOF
import os
print(os.path.normpath("$INPUT_PATH"))
EOF
)

REPO_BASE="https://github.com/gen-bc/gen"
BRANCH="main"

if [ "$USE_BLAME" = true ]; then
  URL="$REPO_BASE/blame/$BRANCH/$REL_PATH"
else
  URL="$REPO_BASE/blob/$BRANCH/$REL_PATH"
fi

# Open browser
if command -v open >/dev/null; then
  open "$URL"
elif command -v xdg-open >/dev/null; then
  xdg-open "$URL"
else
  echo "$URL"
fi

