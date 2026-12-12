# Linux Homelab

A small Ubuntu Server lab for running self-hosted services and practising Linux troubleshooting. The notes below cover two real incidents, with the checks that narrowed them down and the measurements used to verify recovery.

**Stack** · Ubuntu Server · Docker Compose · SSH · SFTP · Tailscale · CouchDB · Obsidian LiveSync

## DevOps labs

The [four reproducible labs](labs/) cover Ubuntu access checks, GitLab container delivery, Nginx on Kubernetes with Helm, and a VictoriaMetrics and Grafana recovery drill. Each includes an architecture diagram and a runbook.

## Architecture

```mermaid
flowchart LR
    Laptop["Linux laptop"]
    Phone["Phone"]
    LAN["Home LAN"]
    Tailnet["Private Tailscale network"]

    subgraph Host["Ubuntu Server"]
        SSH["OpenSSH and SFTP"]
        Vault["Obsidian vault files"]
        Proxy["Tailscale HTTPS proxy"]
        DB["CouchDB in Docker Compose"]
    end

    Laptop -->|"SSH"| LAN --> SSH
    Laptop -->|"SSH / SFTP"| Tailnet --> SSH
    SSH --> Vault
    Laptop -->|"LiveSync"| Tailnet
    Phone -.->|"Intended LiveSync client"| Tailnet
    Tailnet -->|"HTTPS"| Proxy -->|"Loopback HTTP"| DB
```

The laptop can administer the server over the home LAN or through Tailscale. The desktop vault is accessed over SFTP. LiveSync reaches CouchDB separately through a private HTTPS proxy, while CouchDB listens on the server's loopback interface. The dashed line shows the intended phone setup.

## Incident case studies

| Incident | What the checks showed | Verified result |
| --- | --- | --- |
| [Intermittent SSH freezes](cases/ssh-latency.md) | Active sessions showed TCP retransmissions while the server was mostly idle. SSH startup and interactive Bash were fast in separate tests. | After disabling laptop Wi-Fi power saving and reconnecting, 35 of 35 interactive probes completed on each route. |
| [Obsidian LiveSync stayed paused](cases/obsidian-livesync.md) | CouchDB was reachable. Obsidian failed when moving a recovery flag to the system trash on the SFTP-mounted vault. | Recovery completed after switching to the vault's local trash. Four original notes matched the backup, and a new test note reached CouchDB. |

## What this lab demonstrates

- Checking host load and disk I/O before blaming a slow service.
- Comparing network paths, inspecting an existing TCP session, and timing round trips inside a fresh SSH session.
- Separating API reachability from application state and filesystem behaviour.
- Backing up data before recovery and verifying the result against the backup.

Network addresses, credentials, private configuration files, and personal note contents are omitted from this public write-up.
