#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
node --test lab3/test.cjs
docker info >/dev/null
mkdir -p lab3/results
export COMPOSE_FILE=lab3/compose.yaml COMPOSE_PROJECT_NAME=lab3demo$$
export DB_PASSWORD=$(openssl rand -hex 24)
for variant in full slim; do
  export IMAGE=wishlist:$(git rev-parse --short HEAD)-$variant
  lab3/dockerfile.sh "$variant" | docker build -t "$IMAGE" -f - lab2
  if lab3/scan.sh; then
    echo "$variant passed"
  else
    bash lab3/summary.sh trivy.json || {
      jq -e 'any(.Results[] | .Vulnerabilities[]?; .Severity == "CRITICAL")' trivy.json >/dev/null
      echo "$variant blocked"
    }
  fi
  mv trivy.json "lab3/results/$variant.json"
done
bash lab3/summary.sh lab3/results/slim.json
trap 'docker compose down -v' EXIT
docker compose up -d --wait --wait-timeout 120
lab3/check.sh | tee lab3/results/check.log
if [[ ${1:-} == rollback ]]; then
  good=$IMAGE
  export IMAGE=$good-broken
  printf 'FROM %s\nCMD ["/bin/false"]\n' "$good" | docker build -t "$IMAGE" -
  {
    docker compose up -d --no-deps backend
    sleep 2
    docker compose ps -a
    if curl -fsS --max-time 3 http://127.0.0.1:18083/api/items; then exit 1; fi
    start=$(date +%s%3N)
    export IMAGE=$good
    docker compose up -d --wait --wait-timeout 90 backend
    curl -fsS -w ' HTTP %{http_code}\n' http://127.0.0.1:18083/api/items
    echo "Rollback: $(( $(date +%s%3N) - start )) ms"
  } 2>&1 | tee lab3/results/rollback.log
fi
