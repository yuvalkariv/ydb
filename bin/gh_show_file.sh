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
  echo "Usage: gh_show_file.sh [-b] <file-or-path>"
  echo "  Can be run from any subdirectory of the git repo."
  echo "  Accepts a filename, relative path, or path from git root."
  exit 1
fi

INPUT_PATH="$1"

# Resolve to absolute path and derive git root from the file's location
if [[ "$INPUT_PATH" = /* ]]; then
  # Absolute path — derive git root from the file's directory
  GIT_ROOT=$(cd "$(dirname "$INPUT_PATH")" && git rev-parse --show-toplevel)
else
  GIT_ROOT=$(git rev-parse --show-toplevel)
  if [ -e "$PWD/$INPUT_PATH" ]; then
    # Exists relative to CWD — resolve to absolute
    INPUT_PATH="$PWD/$INPUT_PATH"
  elif [ -e "$GIT_ROOT/$INPUT_PATH" ]; then
    # Exists relative to git root — resolve to absolute
    INPUT_PATH="$GIT_ROOT/$INPUT_PATH"
  fi
fi

# Strip git root prefix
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

