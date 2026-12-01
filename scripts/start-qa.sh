#!/usr/bin/env bash
# Oracle Linux 9.8+ / any Linux with Docker Compose v2
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ACTION="${1:-Start}"
PORT="${QA_HTTP_PORT:-18081}"
export QA_HTTP_PORT="$PORT"
STATE="$ROOT/.local-qa-state"
ENV_FILE="$STATE/qa.env"
COMPOSE=(docker compose --env-file "$ENV_FILE" -f "$ROOT/compose.yaml")

if [[ "$ACTION" == "Stop" ]]; then
  [[ -f "$ENV_FILE" ]] || { echo "qa.env missing"; exit 1; }
  "${COMPOSE[@]}" stop
  exit 0
fi
if [[ "$ACTION" == "Status" ]]; then
  [[ -f "$ENV_FILE" ]] || { echo "qa.env missing"; exit 1; }
  "${COMPOSE[@]}" ps
  exit 0
fi

mkdir -p "$STATE"
if [[ ! -f "$ENV_FILE" ]]; then
  cp "$ROOT/qa.env.example" "$ENV_FILE"
  echo "Edit $ENV_FILE — set POSG_APP_IMAGE and save generated passwords if needed."
fi
# shellcheck source=/dev/null
set -a; source "$ENV_FILE"; set +a
[[ -n "${POSG_APP_IMAGE:-}" ]] || { echo "POSG_APP_IMAGE required in qa.env"; exit 1; }

"${COMPOSE[@]}" config --quiet
"${COMPOSE[@]}" up -d --wait db

DUMP="$ROOT/database/snapshot.dump"
FLAG="$STATE/restored.flag"
if [[ ! -f "$FLAG" ]]; then
  [[ -f "$DUMP" ]] || { echo "Missing $DUMP — see database/README.md"; exit 1; }
  "${COMPOSE[@]}" cp "$DUMP" "db:/tmp/PoSg-demo.dump"
  "${COMPOSE[@]}" exec -T db pg_restore --exit-on-error --no-owner --no-privileges -U postgres -d "$QA_DATABASE" /tmp/PoSg-demo.dump
  "${COMPOSE[@]}" exec -T db psql -v ON_ERROR_STOP=1 -U postgres -d "$QA_DATABASE" -c \
    "CREATE ROLE posg_app LOGIN PASSWORD '${QA_DB_APP_PASSWORD}'; GRANT CONNECT ON DATABASE ${QA_DATABASE} TO posg_app; GRANT USAGE ON SCHEMA public TO posg_app; GRANT SELECT,INSERT,UPDATE,DELETE ON ALL TABLES IN SCHEMA public TO posg_app; GRANT USAGE,SELECT,UPDATE ON ALL SEQUENCES IN SCHEMA public TO posg_app;"
  sha256sum "$DUMP" | awk '{print $1}' > "$FLAG"
fi

"${COMPOSE[@]}" pull app 2>/dev/null || true
"${COMPOSE[@]}" up -d --pull never app

QA_URL="http://127.0.0.1:${PORT}"
for i in $(seq 1 60); do
  if curl -sf "$QA_URL/health/ready" >/dev/null; then
    echo "PoSg QA ready: $QA_URL"
    echo "Credentials: $ENV_FILE"
    exit 0
  fi
  sleep 2
done
echo "App not ready — docker compose logs app"
exit 1