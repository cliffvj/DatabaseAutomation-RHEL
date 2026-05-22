#!/bin/bash
umask 0077

DB_NAME="your_production_db"
BACKUP_DIR="/var/backups/db"
RETENTION_DAYS=7
DATE=$(date +%Y%m%d_%H%M%S)
LOG_FILE="${BACKUP_DIR}/backup.log"
FILENAME="${BACKUP_DIR}/${DB_NAME}_${DATE}.sql.gz"

echo "[$(date)] Starting MySQL backup for ${DB_NAME}..." >> "${LOG_FILE}"

if mysqldump --single-transaction --quick --routines --triggers "${DB_NAME}" | gzip > "${FILENAME}" 2>> "${LOG_FILE}"; then
    echo "[$(date)] Success: Backup saved to ${FILENAME}" >> "${LOG_FILE}"
    find "${BACKUP_DIR}" -name "${DB_NAME}_*.sql.gz" -mtime +"${RETENTION_DAYS}" -exec rm -f {} \;
else
    echo "[$(date)] ERROR: Backup failed!" >> "${LOG_FILE}"
    exit 1
fi
