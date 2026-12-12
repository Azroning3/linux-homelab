#!/usr/bin/env bash
# Read-only checks. Output contains no addresses, accounts, keys or hostnames.
set -uo pipefail
failures=0
check() {
  local label=$1
  shift
  if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$label"
  else printf 'FAIL  %s\n' "$label"; failures=$((failures + 1)); fi
}
check 'Linux kernel' test "$(uname -s)" = Linux
check 'OpenSSH service active' systemctl is-active ssh.service
check 'Tailscale service active' systemctl is-active tailscaled.service
check 'Tailnet client connected' bash -o pipefail -c 'tailscale status --json | python3 -c "import json,sys; sys.exit(json.load(sys.stdin).get(\"BackendState\") != \"Running\")"'
check 'Docker Compose CLI available' docker compose version
if [[ $EUID == 0 ]]; then
  check 'UFW active' bash -o pipefail -c 'LC_ALL=C ufw status | grep -q "^Status: active"'
  check 'OpenSSH configuration valid' /usr/sbin/sshd -t
else
  printf 'SKIP  UFW state and OpenSSH config validation require administrator access\n'
fi
exit "$((failures > 0))"
