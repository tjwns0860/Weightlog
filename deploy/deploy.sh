#!/bin/bash
# deploy/ 폴더의 compose.yaml로 이미지를 갱신하고 상태를 확인한다.
# 사용: bash deploy/deploy.sh  (어느 위치에서 실행해도 됨)
set -eu

cd "$(dirname "$0")"

docker compose pull
docker compose down --remove-orphans
docker compose up -d --wait --wait-timeout 120
docker compose ps

# EC2 안에서 Nginx → /api → FastAPI 경로까지 응답하는지 확인
for i in $(seq 1 10); do
  if curl -fsS http://localhost:8080/api/ >/dev/null; then
    echo "deploy ok: http://localhost:8080"
    exit 0
  fi
  sleep 3
done

echo "health check failed: http://localhost:8080/api/" >&2
docker compose logs --tail 50 >&2
exit 1
