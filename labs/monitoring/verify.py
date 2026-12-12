"""Exercise a disposable Compose project and query its live Grafana datasource."""
import base64
import json
import os
import secrets
import subprocess
import time
from urllib.error import URLError
from urllib.parse import urlencode
from urllib.request import Request, urlopen

project = "labmon-" + secrets.token_hex(5)
env = dict(os.environ, LAB_GRAFANA_PASSWORD=secrets.token_urlsafe(28))

def compose(*args):
    return subprocess.check_output(
        ["docker", "compose", "-p", project, "-f", "labs/monitoring/compose.yaml", *args],
        env=env, text=True
    ).strip()

def wait_for(label, predicate):
    deadline = time.monotonic() + 110
    while time.monotonic() < deadline:
        try:
            if predicate():
                print("PASS ", label, flush=True)
                return
        except (URLError, OSError, KeyError, ValueError, IndexError):
            pass
        time.sleep(2)
    raise TimeoutError(label)

def get(url, auth):
    request = Request(url, headers={"Authorization": "Basic " + auth})
    with urlopen(request, timeout=4) as response:
        return json.load(response)

def verify():
    compose("up", "-d")
    address = compose("port", "grafana", "3000")
    base = "http://" + address
    auth = base64.b64encode(("admin:" + env["LAB_GRAFANA_PASSWORD"]).encode()).decode()
    def sample(expression):
        params = urlencode({"query": expression})
        result = get(base + "/api/datasources/proxy/uid/vm-lab/api/v1/query?" + params, auth)
        return float(result["data"]["result"][0]["value"][1])
    wait_for("Grafana provisioned Linux host health", lambda:
             get(base + "/api/dashboards/uid/linux-lab", auth)["dashboard"]["title"] == "Linux host health")
    wait_for("Live Linux memory sample through Grafana and VictoriaMetrics",
             lambda: sample('node_memory_MemAvailable_bytes{job="linux"}') > 0)
    def reachable():
        return sample('up{job="linux"}')
    wait_for("Exporter healthy (up = 1)", lambda: reachable() == 1)
    compose("stop", "exporter")
    wait_for("Stopped exporter detected (up = 0)", lambda: reachable() == 0)
    compose("start", "exporter")
    wait_for("Exporter recovered (up = 1)", lambda: reachable() == 1)

if __name__ == "__main__":
    try:
        verify()
    finally:
        compose("down", "-v", "--remove-orphans")
