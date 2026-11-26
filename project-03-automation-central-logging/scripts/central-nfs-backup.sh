#!/usr/bin/env bash
set -euo pipefail

BACKUP_DIR="/mnt/shared/backups"
STAMP="$(date +%Y%m%d-%H%M%S)"
ARCHIVE="${BACKUP_DIR}/rhel-central-backup-${STAMP}.tar.gz"

mkdir -p "$BACKUP_DIR"
tar -czf "$ARCHIVE" /var/log/remote /etc/rsyslog.d /etc/logrotate.d 2>/dev/null
find "$BACKUP_DIR" -name "rhel-central-backup-*.tar.gz" -mtime +7 -delete
logger -p local0.info -t "nfs-backup" "Created backup archive ${ARCHIVE}"
