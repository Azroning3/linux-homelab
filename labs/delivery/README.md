# Tested container delivery

[Verified output](../evidence/delivery.txt) · [Result screenshot](../../docs/images/delivery.png)

A four-stage GitLab pipeline tests a Go HTTP service, builds a non-root image, scans the saved image with Trivy, and deploys that exact artifact into an ephemeral staging container. Both the scanner and staging check verify the checksum. Staging uses a random loopback port and removes the container after checking the healthy and missing routes.

```mermaid
flowchart LR
    Test["Go route tests"] --> Build["Static binary / scratch image"]
    Build --> Archive["Image tar + SHA-256"]
    Archive --> Scan["Trivy high/critical gate"]
    Scan --> Stage["Load same image and check real HTTP responses"]
```

## Run

Use a dedicated x86-64 Linux lab runner with Bash, Go 1.25 or later, Docker, curl and Trivy. For GitLab, register a shell runner tagged `linux-docker` for trusted revisions of your own project. Push the repository with the root [.gitlab-ci.yml](../../.gitlab-ci.yml). GitLab transfers the image archive as a job artifact.

For a local run from the repo root, use the same stage commands:

```bash
(cd labs/delivery && go test -v ./...)
bash labs/delivery/build.sh local
(cd lab-out && sha256sum -c health.sha256)
trivy image --scanners vuln --severity HIGH,CRITICAL --exit-code 1 --input lab-out/health.tar
bash labs/delivery/stage.sh local
```

A failed scan prevents the staging job. The GitHub verification uses the GitLab YAML with the gitlab-ci-local shell executor. It does not contact a hosted GitLab instance. The staging deployment is disposable and does not publish an image.
