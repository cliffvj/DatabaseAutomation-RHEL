
# PostgreSQL Subsystem Automation

Production-grade automation suite for logical backups, interactive disaster recovery, and headless `systemd` restoration pipelines on Red Hat Enterprise Linux (RHEL).

## Directory Blueprint
```text
postgresql/
├── pg_backup.sh            # Cron-driven automated daily backup tool
├── pg_dr_restore.sh        # Interactive manual disaster recovery prompt
├── pg_systemd_restore.sh   # Headless restoration script triggered by systemd
├── db-restore.service      # Systemd initialization unit descriptor file
└── restore.env             # Configuration file containing headless run parameters
```

---

## 1. Script Placement & Directories
To prevent unprivileged operating system users from extracting raw text schemas from running pipelines, establish a hardened storage footprint:

```bash
# Create target storage pathways
sudo mkdir -p /var/backups/db/
sudo mkdir -p /opt/db-automation/postgresql/

# Copy repository scripts to the execution directory
sudo cp pg_backup.sh pg_dr_restore.sh pg_systemd_restore.sh restore.env /opt/db-automation/postgresql/
```

---

## 2. Hardening Security (Ownership & Permissions)
All PostgreSQL routines must execute exclusively under the context of the native system service account (`postgres`).

```bash
# Assign ownership of infrastructure directories to the postgres daemon
sudo chown -R postgres:postgres /var/backups/db/
sudo chown -R postgres:postgres /opt/db-automation/postgresql/

# Restrict global access masks (Only postgres can read/write/execute)
sudo chmod 700 /var/backups/db/
sudo chmod 700 /opt/db-automation/postgresql/

# Mark execution flags on shell binaries
sudo chmod +x /opt/db-automation/postgresql/*.sh
```

---

## 3. Running Operations

### Automated Backups (Cron)
To run database backups automatically every day at 2:00 AM, register the backup engine under the `postgres` user's internal scheduler:
```bash
sudo crontab -u postgres -e
```
*Inject the following line entry:*
```text
0 2 * * * /opt/db-automation/postgresql/pg_backup.sh > /dev/null 2>&1
```

### Manual Disaster Recovery (Interactive Prompt)
Use this option when manually rebuilding or cloning a cluster to an alternate testing database schema name with `PostGIS` or `TimescaleDB` profiles.
```bash
sudo -i -u postgres /opt/db-automation/postgresql/pg_dr_restore.sh /var/backups/db/your_production_db_latest.dump
```

---

## 4. Systemd Headless Execution & Monitoring

### Registration & Unit Deployment
```bash
# 1. Link configuration metadata variables to the active tracking directory
sudo cp /opt/db-automation/postgresql/restore.env /var/backups/db/restore.env
sudo chown postgres:postgres /var/backups/db/restore.env
sudo chmod 600 /var/backups/db/restore.env

# 2. Deploy unit control configuration file
sudo cp db-restore.service /etc/systemd/system/db-restore.service
sudo chown root:root /etc/systemd/system/db-restore.service
sudo chmod 644 /etc/systemd/system/db-restore.service

# 3. Reload engine registry
sudo systemctl daemon-reload
```

### Executing the Headless Service
To change targets, open `/var/backups/db/restore.env` and update the parameters. Then run:
```bash
sudo systemctl start db-restore.service
```
*(Note: Because this service is `Type=oneshot`, it runs the restore pipeline and immediately exits to an `inactive (dead)` state, consuming zero residual background resources).*

### Telemetry & Live Monitoring
To view execution progress, inspect log streams, or verify if the pipeline crashed:
```bash
# View active real-time console progress
journalctl -u db-restore.service -f

# Read flat structural files
cat /var/backups/db/systemd_restore.log
```
