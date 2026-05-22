#!/bin/bash
# Enterprise PostgreSQL Interactive Disaster Recovery Script
# Handles Custom Names, PostGIS/TimescaleDB Checks, and Permission Elevation

# Exit immediately if a command exits with a non-zero status
set -e

LOG_FILE="/var/backups/db/restore.log"
DEFAULT_DB="your_production_db"
DB_USER="postgres"

# Input Validation
BACKUP_FILE=$1
if [ -z "$BACKUP_FILE" ] || [ ! -f "$BACKUP_FILE" ]; then
    echo "[-] ERROR: Valid backup file path required."
    echo "Usage: $0 /path/to/backup.dump"
    exit 1
fi

echo "============================================================"
echo "          POSTGRESQL ENTERPRISE DR RESTORE ENGINE           "
echo "============================================================"

# OPTION 1: Target Database Name Selector
read -p "[?] Target DB Name [Press Enter for default '${DEFAULT_DB}']: " TARGET_DB
TARGET_DB=${TARGET_DB:-$DEFAULT_DB}
echo "[+] Target Database set to: ${TARGET_DB}"

# OPTION 2: Extension Selection
echo "Select required enterprise extensions:"
echo "1) None / Standard PostgreSQL"
echo "2) PostGIS (Requires superuser/spatial initialization)"
echo "3) TimescaleDB (Requires shared_preload_libraries and config)"
read -p "[?] Choice (1-3): " EXT_CHOICE

# Safety Confirmation
echo "------------------------------------------------------------"
echo "CRITICAL WARNING: You are preparing to write to '${TARGET_DB}'."
read -p "[?] Are you absolutely sure you want to proceed? (Type 'YES'): " CONFIRM
if [ "$CONFIRM" != "YES" ]; then
    echo "[-] Execution aborted by administrator."
    exit 0
fi

echo "[$(date)] Starting DR Restore operation for ${TARGET_DB}" >> "${LOG_FILE}"

# Step 1: Clean and Prepare Target Shell Database
echo "[+] Dropping and Recreating target shell database: ${TARGET_DB}..."
dropdb -U "${DB_USER}" --if-exists "${TARGET_DB}" 2>> "${LOG_FILE}"
createdb -U "${DB_USER}" "${TARGET_DB}" 2>> "${LOG_FILE}"

# Step 2: Handle Superuser/Extension Dependencies
case $EXT_CHOICE in
    2)
        echo "[+] Provisioning PostGIS Spatial Extensions..."
        # PostGIS requires initial C-bindings to be compiled/linked into the database by a superuser
        psql -U "${DB_USER}" -d "${TARGET_DB}" -c "CREATE EXTENSION IF NOT EXISTS postgis;" 2>> "${LOG_FILE}"
        psql -U "${DB_USER}" -d "${TARGET_DB}" -c "CREATE EXTENSION IF NOT EXISTS postgis_topology;" 2>> "${LOG_FILE}"
        ;;
    3)
        echo "[+] Provisioning TimescaleDB Hypertable Extensions..."
        # TimescaleDB requires loading tracking APIs. Note: timescaledb must be in your postgresql.conf shared_preload_libraries
        psql -U "${DB_USER}" -d "${TARGET_DB}" -c "CREATE EXTENSION IF NOT EXISTS timescaledb;"
        ;;
esac

# Step 3: High-Performance Binary Restore
# Using --no-owner avoids error crashes if the original user role schema doesn't exist on this machine
echo "[+] Injecting binary raw payload. Please wait..."
if pg_restore -U "${DB_USER}" -d "${TARGET_DB}" --no-owner "${BACKUP_FILE}" 2>> "${LOG_FILE}"; then
    echo "[$(date)] SUCCESS: DR Restore finalized for ${TARGET_DB}." >> "${LOG_FILE}"
    echo "============================================================"
    echo " SUCCESS: System successfully restored to state."
    echo " Review logs at: ${LOG_FILE}"
    echo "============================================================"
else
    echo "[$(date)] CRITICAL ERROR: Binary payload injection failed." >> "${LOG_FILE}"
    echo "[-] RESTORATION FAILED. Investigate ${LOG_FILE} immediately."
    exit 1
fi