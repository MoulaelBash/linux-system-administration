#!/usr/bin/env bash
set -euo pipefail

echo "=== Host & Time Sync ==="
hostnamectl --static
chronyc tracking | grep -E '^(Reference ID|Leap status)'

echo "=== SELinux Mode ==="
getenforce

echo "=== Active Firewall Rules ==="
firewall-cmd --list-all | grep -E '^(public|  services:|  ports:)'

echo "=== Effective SSH Hardening ==="
sshd -T | grep -E '^(port|permitrootlogin|passwordauthentication|allowgroups) '

echo "=== Web Root SELinux Context & Permissions ==="
ls -ldZ /srv/webapp
ls -lZ /srv/webapp/index.html

echo "=== HTTPD Service Status ==="
systemctl is-active httpd
