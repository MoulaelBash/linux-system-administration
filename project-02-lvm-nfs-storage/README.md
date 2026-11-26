# Project 02: Enterprise LVM Storage Pool & NFSv4 File Server

## Overview & Goals
Build a dedicated Red Hat Enterprise Linux (RHEL) 10 storage server (`rhel-storage`) backed by Logical Volume Manager (LVM) and XFS, export shared storage securely over NFSv4 to application and jump hosts (`rhel-app`, `rhel-client`), and demonstrate **zero-downtime online storage expansion** while clients remain actively mounted and reading/writing data.

## Lab Topology
| Hostname | Role | Network / Mount |
| :--- | :--- | :--- |
| `rhel-storage` | Dedicated LVM & NFSv4 Storage Server | `192.168.x.a` — Exports `/srv/nfs/shared` (XFS on LVM) |
| `rhel-app` | Application Server (NFS Client) | `192.168.x.b` — Auto-mounts `/mnt/shared` via `systemd` |
| `rhel-client` | Admin Jump Host (NFS Client) | `192.168.x.c` — Auto-mounts `/mnt/shared` via `systemd` |

## What Was Implemented

1. **Flexible LVM & XFS Storage Pool (`configs/storage.fstab`)**
   - Initialized a 10 GB virtual block device (`/dev/sdb`) as an LVM Physical Volume (`pvcreate`), pooled it into Volume Group `vg_storage`, and provisioned a 6 GB Logical Volume (`lv_shared`).
   - Formatted `lv_shared` with **XFS** (`mkfs.xfs`) for high-throughput enterprise workloads and native online resizing, and configured persistent boot mounting at `/srv/nfs/shared` via `/etc/fstab`.

2. **Hardened NFSv4 Server & Firewall Policy (`configs/exports`)**
   - Exported `/srv/nfs/shared` strictly to the lab subnet (`192.168.x.0/24`) with `rw,sync,root_squash,no_subtree_check`—preventing remote `root` users from escalating privileges on the storage server by mapping remote root writes to `nobody`.
   - Opened only the required NFSv4 firewall services (`nfs`, `rpc-bind`, `mountd`) in `firewalld`.

3. **Resilient `systemd` Client Automounts (`configs/client.fstab`)**
   - Configured `/mnt/shared` on both `rhel-client` and `rhel-app` using `_netdev,x-systemd.automount,x-systemd.idle-timeout=300` so mounts wait for network readiness at boot and connect on demand without causing boot delays.

4. **Live Online Volume & Filesystem Expansion**
   - Attached a second 5 GB physical disk (`/dev/sdc`), initialized it with `pvcreate`, and pooled it into `vg_storage` (`vgextend`) to expand total pool capacity from 10 GB to 15 GB.
   - Extended `lv_shared` and grew the live XFS filesystem simultaneously (`lvextend -r -L 12G /dev/vg_storage/lv_shared`) while `/srv/nfs/shared` remained mounted and exported—propagating the 12 GB capacity immediately to both NFS clients with zero downtime or data loss.

## Repository Structure
```text
project-02-lvm-nfs-storage/
├── README.md
├── configs/
│   ├── exports                # NFSv4 subnet export & root_squash policy
│   ├── storage.fstab          # Persistent XFS/LVM mount on rhel-storage
│   └── client.fstab           # Client systemd automount rule
└── verification/
    └── storage-audit.log      # Captured lsblk, LVM, df, and exportfs proof
