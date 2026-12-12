# Verification results

The Ubuntu check ran on the home server on 12 December 2026. The other three labs were exercised on fresh GitHub Actions Linux runners. The [workflow run](https://github.com/Azroning3/linux-homelab/actions/runs/48907266544) records the tested revision, job logs and downloadable artifacts. The GitLab pipeline ran with gitlab-ci-local and isolated shell jobs.

| Lab | Observed result | Output |
| --- | --- | --- |
| Ubuntu access | OpenSSH and Tailscale were active, the tailnet client was connected, and Docker Compose was available. The script ran without administrator access. | [Text](linux.txt) · [Capture](../../docs/images/linux.png) |
| Container delivery | Four route tests passed. Trivy reported zero high or critical vulnerabilities in the packaged binary. Staging served the health endpoint and returned 404 for an unknown path. | [Text](delivery.txt) · [Capture](../../docs/images/delivery.png) |
| Kubernetes deployment | Two Nginx replicas served the expected content at each step. The upgrade changed the page. Rolling back to revision 1 restored the original response. | [Text](kubernetes.txt) · [Capture](../../docs/images/kubernetes.png) |
| Host monitoring | Grafana received a real Linux memory sample. The exporter’s availability changed from 1 to 0 when the container stopped and returned to 1 after the restart. | [Text](monitoring.txt) · [Capture](../../docs/images/monitoring.png) |

The captures show selected lines from the recorded output. The text files preserve the timestamps from the CI logs. Ubuntu privileged checks are marked SKIP because the check ran as an ordinary user.
