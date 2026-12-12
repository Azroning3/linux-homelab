#!/usr/bin/env bash
set -euo pipefail
revision=${1:?Supply an image tag}
mkdir -p lab-out
(cd labs/delivery && CGO_ENABLED=0 GOOS=linux go build -trimpath -buildvcs=false -o health-service .)
docker build --tag "lab-health:$revision" labs/delivery
docker save --output lab-out/health.tar "lab-health:$revision"
(cd lab-out && sha256sum health.tar > health.sha256)
