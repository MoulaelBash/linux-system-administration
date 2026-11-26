#!/usr/bin/env bash
set -euo pipefail

TAG="webapp-healthcheck"

if systemctl is-active --quiet httpd && curl -fsS http://127.0.0.1:8080 >/dev/null; then
    logger -p local0.info -t "$TAG" "OK: httpd active and HTTP 8080 responding on $(hostname)"
else
    logger -p local0.err -t "$TAG" "ALERT: httpd or port 8080 check failed on $(hostname)"
    exit 1
fi

if mountpoint -q /mnt/shared || ls /mnt/shared >/dev/null 2>&1; then
    logger -p local0.info -t "$TAG" "OK: /mnt/shared NFS automount reachable"
else
    logger -p local0.err -t "$TAG" "ALERT: /mnt/shared unreachable"
    exit 1
fi
