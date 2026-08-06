#!/bin/bash
set -euo pipefail

# Build a distributable zip of the lgbk Claude Code plugin.
# Output: lgbk-<version>.zip in the plugin root directory.
# Usage: ./scripts/build-zip.sh [--output /path/to/output.zip]

PLUGIN_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
MANIFEST="$PLUGIN_ROOT/.claude-plugin/plugin.json"

# Read name and version from plugin.json
PLUGIN_NAME=$(python3 -c "import json,sys; d=json.load(open('$MANIFEST')); print(d['name'])")
PLUGIN_VERSION=$(python3 -c "import json,sys; d=json.load(open('$MANIFEST')); print(d.get('version','0.1.0'))")

# Allow --output override
OUTPUT_PATH="$PLUGIN_ROOT/${PLUGIN_NAME}-${PLUGIN_VERSION}.zip"
if [[ "${1:-}" == "--output" && -n "${2:-}" ]]; then
  OUTPUT_PATH="$2"
fi

# Remove any existing zip at the target path
rm -f "$OUTPUT_PATH"

# Files and directories to include
INCLUDES=(
  ".claude-plugin"
  "skills"
  "hooks"
  ".mcp.json"
  "README.md"
  "LICENSE"
)

# Build the zip from the plugin root, using the plugin name as the top-level
# directory inside the zip (e.g. lgbk/.claude-plugin/plugin.json)
TMPDIR_PATH=$(mktemp -d)
trap 'rm -rf "$TMPDIR_PATH"' EXIT

STAGING="$TMPDIR_PATH/$PLUGIN_NAME"
mkdir "$STAGING"

for item in "${INCLUDES[@]}"; do
  src="$PLUGIN_ROOT/$item"
  if [[ -e "$src" ]]; then
    cp -r "$src" "$STAGING/"
  fi
done

(cd "$TMPDIR_PATH" && zip -r "$OUTPUT_PATH" "$PLUGIN_NAME" \
  --exclude "*.DS_Store" \
  --exclude "*/__pycache__/*" \
  --exclude "*.pyc" \
  --exclude "*.log")

echo "Built: $OUTPUT_PATH"
echo "Contents:"
unzip -l "$OUTPUT_PATH" | awk 'NR>3 && /lgbk\// {print "  " $NF}'
