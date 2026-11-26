# Project 01: Hardened RHEL 10 Bastion & Web Server

## Overview & Goals
Build and validate a hardened Red Hat Enterprise Linux (RHEL) 10 application server (`rhel-app`) managed from an administrative jump host (`rhel-client`). The goal was to apply defense-in-depth security controls—restricting remote access, enforcing least-privilege administration, and serving web content on a non-standard port under enforcing SELinux—while proving every setting survives a cold reboot.

## Lab Topology
| Hostname | Role | Network / Ports |
| :--- | :--- | :--- |
| `rhel-client` | Administrative Jump Host | SSH client (`root` keypair authorized on `rhel-app`) |
| `rhel-app` | Hardened Bastion & Apache Web Server | TCP `2222` (SSH), TCP `8080` (HTTP) |

## What Was Implemented

1. **OpenSSH Bastion Hardening (`configs/00-hardening.conf`)**
   - Moved SSH from default port `22` to `2222` using a modular drop-in file (`00-hardening.conf`) to override vendor defaults cleanly.
   - Disabled direct `root` logins (`PermitRootLogin no`) and password authentication (`PasswordAuthentication no`), enforcing SSH key authentication.
   - Restricted SSH access exclusively to members of the `webadmins` group (`AllowGroups webadmins`) with idle session timeouts (`ClientAliveInterval 300`).

2. **Role-Based Access Control (`configs/webadmins.sudoers`)**
   - Configured scoped `sudo` privileges for `opsadmin` (member of `webadmins`), permitting service reloads/status checks for `httpd` while denying unrelated root commands (such as restarting `sshd` or copying root-owned files).

3. **Modular Apache Web Server (`configs/webapp.conf`)**
   - Configured `httpd` to listen on port `8080` instead of `80` and serve content from `/srv/webapp`.
   - Enabled the `setgid` bit (`chmod 2775`) on `/srv/webapp` so newly created files automatically inherit `webadmins` group ownership, and disabled directory indexing (`Options -Indexes`).

4. **SELinux Enforcement & Host Firewall (`firewalld`)**
   - Kept SELinux in `Enforcing` mode and applied persistent policies using `semanage port` (labeling TCP `2222` as `ssh_port_t`) and `semanage fcontext` + `restorecon` (labeling `/srv/webapp` as `httpd_sys_content_t`).
   - Configured `firewalld` to allow only `2222/tcp` and `8080/tcp`, removing default port `22`.

5. **Automated Reboot Compliance Audit (`scripts/audit-bastion.sh`)**
   - Built a Bash verification script to check NTP time sync, SELinux mode, `firewalld` rules, active `sshd -T` settings, web root SELinux contexts, and `httpd` service health across a cold reboot.

## Repository Structure
```text
project-01-hardened-bastion-web/
├── README.md
├── configs/
│   ├── 00-hardening.conf      # Modular SSH hardening rules
│   ├── webapp.conf            # Apache virtual host on port 8080
│   └── webadmins.sudoers      # Scoped sudoers RBAC policy
├── scripts/
│   └── audit-bastion.sh       # Post-reboot compliance audit script
└── verification/
    └── audit-output.log       # Captured post-reboot verification output
