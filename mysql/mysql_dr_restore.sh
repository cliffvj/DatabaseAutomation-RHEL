#!/bin/bash
# Enterprise MySQL Disaster Recovery Script
# Handles Custom Names and Compressed On-The-Fly Restoration

set -e

LOG_FILE="/var/backups/db/restore.log"
DEFAULT_DB="your_production_db"

BACKUP_FILE=$1
if [ -z "$BACKUP_FILE" ] || [ ! -f "$BACKUP_FILE" ]; then
    echo "[-] ERROR: Valid archive file path required."
    echo "Usage: $0 /path/to/backup_file.sql.gz"
    exit 1
fi

echo "============================================================"
echo "          MYSQL ENTERPRISE DR RESTORE ENGINE                "
echo "============================================================"

# OPTION 1: Target Database Name Selector
read -p "[?] Target DB Name [Press Enter for default '${DEFAULT_DB}']: " TARGET_DB
TARGET_DB=${TARGET_DB:-$DEFAULT_DB}

echo "[+] Target Database set to: ${TARGET_DB}"

# Safety Confirmation
echo "------------------------------------------------------------"
echo "CRITICAL WARNING: You are preparing to write to '${TARGET_DB}'."
read -p "[?] Are you absolutely sure you want to proceed? (Type 'YES'): " CONFIRM
if [ "$CONFIRM" != "YES" ]; then
    echo "[-] Execution aborted by administrator."
    exit 0
fi

echo "[$(date)] Starting MySQL DR Restore operation for ${TARGET_DB}" >> "${LOG_FILE}"

# Step 1: Recreate database to ensure a clean slate
# Note: Relies on ~/.my.cnf for secure credentials to avoid entering them on CLI
mysql -e "DROP DATABASE IF EXISTS ${TARGET_DB}; CREATE DATABASE ${TARGET_DB};" 2>> "${LOG_FILE}"

# Step 2: Decompress and pipe the raw SQL stream directly into the engine
echo "[+] Injecting database payload stream. Please wait..."
if zcat "${BACKUP_FILE}" | mysql "${TARGET_DB}" 2>> "${LOG_FILE}"; then
    echo "[$(date)] SUCCESS: MySQL DR Restore finalized for ${TARGET_DB}." >> "${LOG_FILE}"
    echo "============================================================"
    echo " SUCCESS: System successfully restored."
    echo " Review logs at: ${LOG_FILE}"
    echo "============================================================"
else
    echo "[$(date)] CRITICAL ERROR: MySQL payload injection failed." >> "${LOG_FILE}"
    echo "[-] RESTORATION FAILED. Investigate ${LOG_FILE} immediately."
    exit 1
fi
