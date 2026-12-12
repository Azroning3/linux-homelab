#!/usr/bin/env bash
set -euo pipefail
revision=${1:?Supply the build tag}
(cd lab-out && sha256sum -c health.sha256)
docker load --input lab-out/health.tar
cid=$(docker run -d --read-only --cap-drop ALL --security-opt no-new-privileges -p 127.0.0.1::8080 "lab-health:$revision")
trap 'docker rm -f "$cid" >/dev/null' EXIT
addr=$(docker port "$cid" 8080/tcp)
reply=$(curl --noproxy '*' -fsS --retry 8 --retry-connrefused "http://$addr/healthz")
test "$reply" = '{"status":"ok"}'
printf 'PASS  Staging HTTP 200, GET /healthz -> %s\n' "$reply"
test "$(curl --noproxy '*' -so /dev/null -w '%{http_code}' "http://$addr/missing")" = 404
echo 'PASS  Unknown route returns HTTP 404'
