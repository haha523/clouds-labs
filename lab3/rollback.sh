#!/usr/bin/env bash
set -euo pipefail
good=$IMAGE
export IMAGE=wishlist:broken-${GITHUB_SHA:-local}
printf 'FROM %s\nCMD ["/bin/false"]\n' "$good" | docker build -t "$IMAGE" -
{
  docker compose up -d --no-deps backend
  sleep 2
  docker compose ps -a
  test "$(docker inspect -f '{{.State.ExitCode}}' "$(docker compose ps -aq backend)")" = 1
  if curl -fsS --max-time 3 http://127.0.0.1:18083/api/items; then exit 1; fi
  start=$(date +%s%3N)
  export IMAGE=$good
  docker compose up -d --wait --wait-timeout 90 backend
  curl -fsS --max-time 5 -w ' HTTP %{http_code}\n' http://127.0.0.1:18083/api/items
  echo "Rollback: $(( $(date +%s%3N) - start )) ms"
}
