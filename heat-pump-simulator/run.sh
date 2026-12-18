#!/bin/sh
set -e

# Home Assistant writes the app options to /data/options.json; /data persists across restarts and updates.
OPTIONS=/data/options.json
option() {
    node -e 'const o = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8")); const v = o[process.argv[2]]; if (v !== undefined && v !== null) process.stdout.write(String(v));' "$OPTIONS" "$1" 2>/dev/null || true
}

MATTER_PORT="$(option matter_port)"
MATTER_LOG_LEVEL="$(option log_level)"

# config.yaml sets ingress_port: 0, so the Supervisor assigns the web UI port; ask it which one.
ingress_port() {
    node -e 'fetch("http://supervisor/addons/self/info", { headers: { Authorization: "Bearer " + process.env.SUPERVISOR_TOKEN } }).then((r) => r.json()).then((j) => { const p = j && j.data && j.data.ingress_port; if (p) process.stdout.write(String(p)); }).catch(() => {});' 2>/dev/null || true
}
WEB_PORT="$(ingress_port)"
if [ -z "$WEB_PORT" ]; then
    echo "Could not read the ingress port from the Supervisor" >&2
    exit 1
fi
export WEB_PORT
export MATTER_PORT="${MATTER_PORT:-5541}"
export MATTER_LOG_LEVEL="${MATTER_LOG_LEVEL:-info}"
export MATTER_STORAGE_PATH=/data/matter-storage

echo "Starting heat pump simulator (web port ${WEB_PORT}, Matter port ${MATTER_PORT}, log level ${MATTER_LOG_LEVEL})"
exec node /app/dist/main.js
