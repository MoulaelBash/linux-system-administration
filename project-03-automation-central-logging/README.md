# Project 03: Systemd Timers, Cron Automation & Central Log Management

## Overview & Goals
Implement centralized TCP syslog aggregation (`rsyslog`) across a multi-node Red Hat Enterprise Linux (RHEL) 10 environment, pair modern `systemd` timers with traditional `cron` scheduling for automated service health monitoring and off-host NFS backups, and enforce log retention and SELinux port policies.

## Lab Topology
| Hostname | Role | Automation & Logging Function |
| :--- | :--- | :--- |
| `rhel-client` | Central Log Collector & Backup Orchestrator | `rsyslog` TCP collector (`514/tcp`), `logrotate`, daily `cron` backup to `/mnt/shared/backups` |
| `rhel-app` | Monitored Web/Bastion Server | `systemd` timer (`webapp-healthcheck.timer`) every 5 min + `rsyslog` TCP forwarding |
| `rhel-storage` | Monitored LVM/NFS Storage Server | `rsyslog` TCP forwarding with disk-assisted `LinkedList` queue |

## What Was Implemented

1. **Centralized TCP Syslog Collector & SELinux Policy (`configs/10-central-collector.conf`)**
   - Configured `rsyslog` (`imtcp`) on `rhel-client` to receive remote logs on `514/tcp` and dynamically sort incoming events into `/var/log/remote/%HOSTNAME%/%PROGRAMNAME%.log`.
   - Registered `514/tcp` under SELinux type `syslogd_port_t` (`semanage port -a -t syslogd_port_t -p tcp 514`) and permitted `514/tcp` in `firewalld`.
   - Added a daily `logrotate` policy (`configs/logrotate-remote-hosts`) keeping 7 compressed days of rotated logs and signaling `rsyslog` via `HUP`.

2. **Resilient Remote Log Forwarding (`configs/90-forward-central.conf`)**
   - Configured `rhel-app` and `rhel-storage` to forward all syslog traffic over TCP (`omfwd`) with a disk-assisted `LinkedList` queue and infinite retry (`action.resumeRetryCount="-1"`) so events buffer safely if the collector reboots.

3. **Automated Service Health Checks via `systemd` Timers (`systemd/`, `scripts/webapp-healthcheck.sh`)**
   - Built `/usr/local/bin/webapp-healthcheck.sh` on `rhel-app` to verify `httpd` service health, HTTP port `8080` responsiveness, and `/mnt/shared` NFS mount reachability—emitting structured `local0` syslog events via `logger`.
   - Scheduled execution every 5 minutes using paired `webapp-healthcheck.service` (`Type=oneshot`) and `webapp-healthcheck.timer` (`Persistent=true`) units.

4. **Automated Nightly NFS Backups via `cron` (`configs/cron-central-nfs-backup`, `scripts/central-nfs-backup.sh`)**
   - Scheduled a daily `02:30` `cron` job on `rhel-client` to compress `/var/log/remote`, `/etc/rsyslog.d`, and `/etc/logrotate.d` onto `/mnt/shared/backups` (backed by the 12 GB LVM/NFS storage pool from Project 2) and automatically prune archives older than 7 days.

## Repository Structure
```text
project-03-automation-central-logging/
├── README.md
├── configs/
│   ├── 10-central-collector.conf    # rhel-client TCP 514 collector & dynamic paths
│   ├── 90-forward-central.conf      # Client TCP forwarding with LinkedList queue
│   ├── logrotate-remote-hosts       # Daily rotation & 7-day retention rule
│   └── cron-central-nfs-backup      # /etc/cron.d daily 02:30 backup schedule
├── scripts/
│   ├── webapp-healthcheck.sh        # HTTP 8080 & NFS health probe using logger
│   └── central-nfs-backup.sh        # Compressed tar archive + 7-day pruning script
├── systemd/
│   ├── webapp-healthcheck.service   # Oneshot systemd service unit
│   └── webapp-healthcheck.timer     # 5-minute persistent systemd timer unit
└── verification/
    └── logging-automation-audit.log # Captured ss, semanage, log tree, timer & backup proof
