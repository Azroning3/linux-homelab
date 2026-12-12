# Linux host monitoring and recovery

[Verified output](../evidence/monitoring.txt) · [Result screenshot](../../docs/images/monitoring.png)

Node Exporter exposes Linux host metrics. VictoriaMetrics scrapes them every five seconds. Grafana provisions a dashboard with exporter availability, available memory and busy CPU. The drill stops only its own exporter, observes the failed scrape through Grafana's datasource, and checks recovery.

```mermaid
flowchart LR
    Host["Linux host metrics"] --> Exporter["Node Exporter"]
    VM["VictoriaMetrics"] -->|scrapes| Exporter
    Grafana -->|PromQL over HTTP| VM
    Operator -->|loopback| Grafana
```

## Run the drill

On a trusted Linux host with Docker, Compose and Python 3, run `python3 labs/monitoring/verify.py` from the repository root. It uses a unique project name, random local ports and a generated password. At exit it removes only that project's containers and volumes. The exporter uses a read-only host root mount. The Docker engine must accept Linux bind propagation.

## Open the dashboard

```bash
export LAB_GRAFANA_PASSWORD="$(openssl rand -hex 24)"
docker compose -p linux-monitor -f labs/monitoring/compose.yaml up -d
docker compose -p linux-monitor -f labs/monitoring/compose.yaml port grafana 3000
```

Open the reported loopback address, sign in as `admin` with the generated password, and select **Dashboards → Lab → Linux host health**. On a remote lab host, forward its reported port over SSH. The dashboard's CPU rate needs at least two scrapes. For a persistent demo, keep the generated password in a password manager. To stop the demo and retain data, run `docker compose -p linux-monitor -f labs/monitoring/compose.yaml down`.
