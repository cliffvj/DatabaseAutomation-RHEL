#!/bin/bash
# Enterprise Automated PostgreSQL Backup Engine
# Enforces umask safety parameters and retention policies
umask 0077

# Configuration Definitions
DB_NAME="your_production_db"
DB_USER="postgres"
BACKUP_DIR="/var/backups/db"
RETENTION_DAYS=7
DATE=$(date +%Y%m%d_%H%M%S)
LOG_FILE="${BACKUP_DIR}/backup.log"
FILENAME="${BACKUP_DIR}/${DB_NAME}_${DATE}.dump"

echo "[$(date)] Starting PostgreSQL backup for ${DB_NAME}..." >> "${LOG_FILE}"

# Execute logical snapshot capture utilizing binary custom format optimization
if pg_dump -U "${DB_USER}" -Fc "${DB_NAME}" -f "${FILENAME}" 2>> "${LOG_FILE}"; then
    echo "[$(date)] Success: Backup saved to ${FILENAME}" >> "${LOG_FILE}"
    
    # Enforce retention policy by removing old backups
    echo "[$(date)] Enforcing retention policy: Removing backups older than ${RETENTION_DAYS} days..." >> "${LOG_FILE}"
    find "${BACKUP_DIR}" -name "${DB_NAME}_*.dump" -mtime +"${RETENTION_DAYS}" -exec rm -f {} \;
    echo "[$(date)] Retention policy enforcement complete." >> "${LOG_FILE}"
else
    echo "[$(date)] CRITICAL ERROR: Backup failed!" >> "${LOG_FILE}"
    exit 1
fi