#!/bin/bash
set -e
LOG_FILE="/var/backups/db/systemd_restore.log"

echo "[$(date)] Systemd service invoked MySQL restoration..." >> "${LOG_FILE}"

# Recreate target shell database schema
mysql -e "DROP DATABASE IF EXISTS ${TARGET_DB}; CREATE DATABASE ${TARGET_DB};"

# Stream decompression direct to engine
zcat "${BACKUP_FILE}" | mysql "${TARGET_DB}"

echo "[$(date)] Systemd MySQL task finished cleanly." >> "${LOG_FILE}"