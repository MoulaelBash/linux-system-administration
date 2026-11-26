# Enterprise RHEL 10 Linux Systems Administration Portfolio

Hands-on, multi-node Red Hat Enterprise Linux (RHEL) 10 infrastructure lab demonstrating production system hardening, resilient LVM/XFS storage engineering, NFSv4 file sharing, centralized TCP syslog aggregation, and `systemd`/`cron` automation.

## Lab Architecture (`192.168.x.x/24`)

| Node | Role | Key Services & Security Controls |
| :--- | :--- | :--- |
| **`rhel-app`** | Hardened Bastion & Web Server | SSH (`2222/tcp`, key-only, `opsadmin`), Apache `httpd` (`8080/tcp`), `firewalld`, SELinux (`enforcing`), `systemd` health-check timer, `rsyslog` TCP forwarder |
| **`rhel-storage`** | Enterprise LVM & NFSv4 Storage Server | Multi-disk LVM volume group (`vg_storage`), online-expanded 12 GB XFS filesystem (`/srv/nfs_share`), NFSv4 (`root_squash`), `rsyslog` TCP forwarder |
| **`rhel-client`** | Central Collector & Backup Orchestrator | `autofs` on-demand NFSv4 mount (`/mnt/shared`), central `rsyslog` collector (`514/tcp`, `syslogd_port_t`), `logrotate`, nightly `cron` backups to NFS |

## Portfolio Projects

### 1. [Project 01: Hardened RHEL 10 Bastion & Web Server](./project-01-hardened-bastion-web/)
- Hardened OpenSSH on non-standard port `2222` (`PermitRootLogin no`, `PasswordAuthentication no`, `AllowUsers opsadmin`) and labeled `2222/tcp` as `ssh_port_t` in SELinux.
- Deployed Apache `httpd` on port `8080` (`http_port_t`) with strict `firewalld` allowlisting.

### 2. [Project 02: Resilient LVM Storage & Secure NFSv4 File Sharing](./project-02-lvm-nfs-storage/)
- Pooled multiple virtual block devices into an LVM volume group (`vg_storage`) formatted with XFS and performed a zero-downtime online expansion to 12 GB (`lvextend -r`).
- Exported `/srv/nfs_share` via NFSv4 (`root_squash`, `sync`) and configured `autofs` dynamic mounting (`/mnt/shared`) on `rhel-client` and `rhel-app`.

### 3. [Project 03: Systemd Timers, Cron Automation & Central Log Management](./project-03-automation-central-logging/)
- Configured `rsyslog` (`imtcp` on `514/tcp`, `syslogd_port_t`) on `rhel-client` to aggregate logs from `rhel-app` and `rhel-storage` into `/var/log/remote/%HOSTNAME%/%PROGRAMNAME%.log` with `LinkedList` disk-assisted client queues and 7-day `logrotate` retention.
- Automated 5-minute HTTP/NFS health probes on `rhel-app` using paired `systemd` `.service` and `.timer` units, plus nightly compressed NFS backups via `/etc/cron.d`.

## Skills Demonstrated
- **OS & Access Hardening:** RHEL 10, SELinux (`semanage`, `restorecon`), `firewalld`, OpenSSH hardening, `sudoers` least privilege
- **Storage & Networking:** LVM2 (`pvcreate`, `vgcreate`, `lvextend -r`), XFS, NFSv4 exports, `autofs`
- **Observability & Automation:** `rsyslog` (TCP `omfwd`/`imtcp` + `LinkedList` queues), `logrotate`, `systemd` timers, `cron`, Bash scripting
