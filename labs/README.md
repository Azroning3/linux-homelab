# DevOps labs

[Verification results and screenshots](evidence/) · [Portfolio page](https://azroning3.github.io/linux-homelab/)

| Lab | Reproduce | What the check measures |
| --- | --- | --- |
| [Ubuntu access](linux) | Bash on Ubuntu | Live SSH and Tailscale services, tailnet connectivity and Compose availability |
| [Container delivery](delivery) | GitLab pipeline or a Linux shell runner | HTTP routing, a checksum-verified image, Trivy scan and ephemeral deployment |
| [Kubernetes deployment](kubernetes) | Helm and kind | Ready replicas, service traffic, upgrade and rollback |
| [Host monitoring](monitoring) | Docker Compose | A Linux memory series and an exporter outage followed by recovery |

The Ubuntu check runs on the home server. The other labs use disposable Linux runners. [Workflow runs](https://github.com/Azroning3/linux-homelab/actions/workflows/devops-labs.yml).
