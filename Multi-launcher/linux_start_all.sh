#!/bin/bash
set -euo pipefail

BASE_DIR=$(cd "$(dirname "$0")/.." && pwd)
NODE_RED_SCRIPT="$BASE_DIR/node_modules/node-red/red.js"
SETTINGS_DIR="$BASE_DIR/Multi-launcher/settings"

if [ ! -f "$NODE_RED_SCRIPT" ]; then
  echo "Node-RED is not installed in this project yet."
  echo "Run npm install from the project root and try again."
  exit 1
fi

if [ ! -f "$SETTINGS_DIR/settings_0.js" ]; then
  echo "Instance settings not found. Generating them now..."
  node "$BASE_DIR/Multi-launcher/generate-instances.js"
elif ! grep -q "__dirname" "$SETTINGS_DIR/settings_0.js"; then
  # Settings from an older version hold a fixed path to the computer they
  # were generated on. Regenerate them so this copy uses its own userDir.
  echo "Instance settings point to an old location. Regenerating them now..."
  node "$BASE_DIR/Multi-launcher/generate-instances.js"
fi

i=0

while [ -f "$SETTINGS_DIR/settings_${i}.js" ]; do
  INSTANCE_DIR="$BASE_DIR/userDir/instance_$i"
  LOG_FILE="$INSTANCE_DIR/node-red.log"

  echo "Starting Node-RED instance $i on port $((1990 + i))"
  nohup node "$NODE_RED_SCRIPT" -s "$SETTINGS_DIR/settings_${i}.js" > "$LOG_FILE" 2>&1 &
  i=$((i + 1))
done

if [ "$i" -eq 0 ]; then
  echo "No generated instance settings were found in $SETTINGS_DIR."
  exit 1
fi

echo "Launched $i Node-RED instance(s) in the background."
echo "Each instance writes logs to userDir/instance_<n>/node-red.log"
