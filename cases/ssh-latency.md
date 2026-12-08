# Intermittent SSH freezes

[Back to the homelab](../README.md)

## Symptom

Typing into the server's SSH terminal sometimes froze and then caught up. The laptop used Wi-Fi, and the server was reachable by both its home LAN address and its Tailscale address.

## Investigation

| Check | Observation |
| --- | --- |
| Server load, memory, disk activity | The server was largely idle, with about 28 GiB of available RAM. |
| Interactive Bash startup | A separate server-side test completed in about 0.13 s. |
| LAN latency | Usually 3–6 ms in one run, with intermittent spikes up to 316 ms. |
| Existing Tailscale SSH session | TCP retransmissions and a long retransmission timeout appeared during a stall. |
| Laptop Wi-Fi | Signal was around −75 to −79 dBm, and Wi-Fi power saving was enabled. |

A fast new SSH login did not rule out problems inside an existing session. The network observations were more consistent with the symptom than the server resource measurements.

## Change and verification

Wi-Fi power saving was disabled on the laptop's home-network profile, and the laptop reconnected. The next test sent 35 short messages through an allocated SSH terminal on each route and timed the remote echoes.

| Route | Replies | Median | Maximum | Timeouts |
| --- | ---: | ---: | ---: | ---: |
| Home LAN | 35/35 | 15.9 ms | 46.8 ms | 0 |
| Tailscale | 35/35 | 10.8 ms | 34.9 ms | 0 |

A later Wi-Fi reassociation briefly removed the laptop's IP address. An SSH attempt reported `Network is unreachable` during that gap. After the DHCP lease returned, a fresh LAN connection completed in 0.23 s.

The test established that the freezes did not recur in the measured sessions after the change. It did not isolate the effect of power saving from the effect of reconnecting.

## Checks to repeat

Run the first commands on the client. Substitute the addresses for the target lab. On the server, compare the results with load and pressure at the time of the stall.

```bash
ip route get LAN_ADDRESS
ping -c 20 LAN_ADDRESS
ping -c 20 TAILSCALE_ADDRESS
ss -tin '( dport = :22 )'
```

```bash
uptime
free -h
vmstat 1 5
```
