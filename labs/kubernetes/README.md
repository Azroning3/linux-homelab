# Nginx delivery with Helm

[Verified output](../evidence/kubernetes.txt) · [Result screenshot](../../docs/images/kubernetes.png)

The chart serves a page from a ConfigMap through a ClusterIP service. Its two non-root Nginx replicas use readiness probes, a read-only root filesystem and a writable temporary volume. Changing the page changes a pod annotation, which triggers a rolling update.

```mermaid
flowchart LR
    Helm --> ConfigMap
    Helm --> Deployment
    ConfigMap --> Pods["2 Nginx pods on 8080"]
    Deployment --> Pods
    Service["ClusterIP on 80"] --> Pods
```

## Run on a disposable cluster

Use Docker, kind, kubectl and Helm. Run from the repository root:

```bash
kind create cluster --name web-lab
bash labs/kubernetes/verify.sh
kind delete cluster --name web-lab
```

The drill creates its own namespace, installs the chart, checks the page through the service, upgrades the message, verifies the new page, and rolls back to revision 1. It checks the original response again and cleans up the namespace. An individual install is also possible with `helm install web labs/kubernetes -n web-lab --create-namespace`.
