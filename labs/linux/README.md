# Ubuntu access checks

[Verified output](../evidence/linux.txt) · [Result screenshot](../../docs/images/linux.png)

A small, read-only health check for an Ubuntu Server administered over Tailscale. It returns a nonzero status if a required service fails and prints only named checks. The earlier [incident reports](../../README.md) explain how SSH over the LAN and the tailnet behaved under load.

```mermaid
flowchart LR
    Laptop -->|SSH over Tailscale| Ubuntu
    Ubuntu --> Checks["systemd / tailscale / Compose"]
    Ubuntu --> Root["optional privileged sshd and UFW checks"]
```

## Run on an existing lab

Requirements are Ubuntu, OpenSSH Server, a connected Tailscale client, Python 3 and Docker Compose. From the repository root run `bash labs/linux/check.sh` on the host. An administrator can run `sudo bash labs/linux/check.sh` to add UFW status and OpenSSH syntax checks. The script does not change firewall rules or restart services.

## Set up a disposable host

Install OpenSSH Server and Docker with the Compose plugin on an Ubuntu VM. Install Tailscale using its Ubuntu package instructions and run `sudo tailscale up` to join your own network. Add your public SSH key through the VM console, connect from a second terminal and verify the connection. If enabling UFW on a fresh VM, first allow the intended SSH path, for example `sudo ufw allow in on tailscale0 to any port 22 proto tcp`. Retain console access while testing. The firewall check tests activation, not the scope of every rule or the tailnet ACLs.

[Ubuntu OpenSSH](https://documentation.ubuntu.com/server/how-to/security/openssh-server/) · [Tailscale Linux](https://tailscale.com/download/linux) · [Docker on Ubuntu](https://docs.docker.com/engine/install/ubuntu/)
