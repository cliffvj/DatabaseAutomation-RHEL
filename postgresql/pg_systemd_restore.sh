#!/bin/bash
set -e
LOG_FILE="/var/backups/db/systemd_restore.log"

echo "[$(date)] Systemd service invoked restoration..." >> "${LOG_FILE}"

# Recreate shell
dropdb -U postgres --if-exists "${TARGET_DB}"
createdb -U postgres "${TARGET_DB}"

# Inject Extension via systemd configuration variables
if [ "$EXT_CHOICE" -eq 2 ]; then
    psql -U postgres -d "${TARGET_DB}" -c "CREATE EXTENSION IF NOT EXISTS postgis;"
elif [ "$EXT_CHOICE" -eq 3 ]; then
    psql -U postgres -d "${TARGET_DB}" -c "CREATE EXTENSION IF NOT EXISTS timescaledb;"
fi

# Execute Restore
pg_restore -U postgres -d "${TARGET_DB}" --no-owner "${BACKUP_FILE}"
echo "[$(date)] Systemd task finished cleanly." >> "${LOG_FILE}"