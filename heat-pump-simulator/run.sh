#!/bin/sh
set -e

# Home Assistant writes the app options to /data/options.json; /data persists across restarts and updates.
OPTIONS=/data/options.json
option() {
    node -e 'const o = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8")); const v = o[process.argv[2]]; if (v !== undefined && v !== null) process.stdout.write(String(v));' "$OPTIONS" "$1" 2>/dev/null || true
}

MATTER_PORT="$(option matter_port)"
MATTER_LOG_LEVEL="$(option log_level)"

export WEB_PORT=5001  # must match ingress_port in config.yaml
export MATTER_PORT="${MATTER_PORT:-5541}"
export MATTER_LOG_LEVEL="${MATTER_LOG_LEVEL:-info}"
export MATTER_STORAGE_PATH=/data/matter-storage

echo "Starting heat pump simulator (Matter port ${MATTER_PORT}, log level ${MATTER_LOG_LEVEL})"
exec node /app/dist/main.js
