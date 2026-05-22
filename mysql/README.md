# MySQL / Percona Subsystem Automation

Online `single-transaction` logical database stream exports, on-the-fly streaming decompression systems, and standalone `systemd` pipeline management on Red Hat Enterprise Linux (RHEL).

## Directory Blueprint
```text
mysql/
├── mysql_backup.sh          # Online transactional automated daily backup tool
├── mysql_dr_restore.sh      # Interactive manual disaster recovery prompt
├── mysql_systemd_restore.sh # Headless stream restoration script triggered by systemd
├── mysql-restore.service    # Systemd initialization unit descriptor file
└── restore.env              # Configuration file containing headless run parameters
```

---

## 1. Script Placement & Directories
Isolate raw dump sequences and utility engine code from unauthorized processes:

```bash
# Create target storage pathways
sudo mkdir -p /var/backups/db/
sudo mkdir -p /opt/db-automation/mysql/

# Copy repository scripts to the execution directory
sudo cp mysql_backup.sh mysql_dr_restore.sh mysql_systemd_restore.sh restore.env /opt/db-automation/mysql/
```

### Critical Credential Management Requirement
To prevent plain-text passwords from leaking via process lists (`ps aux`), create an authentication file for the `mysql` user:
```bash
sudo nano /var/lib/mysql/.my.cnf
```
*Inject your service account secrets securely:*
```ini
[mysqldump]
user=root
password=your_secure_production_password

[mysql]
user=root
password=your_secure_production_password
```
*Lock down the password file securely:*
```bash
sudo chown mysql:mysql /var/lib/mysql/.my.cnf
sudo chmod 600 /var/lib/mysql/.my.cnf
```

---

## 2. Hardening Security (Ownership & Permissions)
All operations must execute under the local system account context of the `mysql` daemon.

```bash
# Assign folder management contexts to the mysql engine daemon
sudo chown -R mysql:mysql /var/backups/db/
sudo chown -R mysql:mysql /opt/db-automation/mysql/

# Restrict directory access masks globally
sudo chmod 700 /var/backups/db/
sudo chmod 700 /opt/db-automation/mysql/

# Mark execution flags on shell binaries
sudo chmod +x /opt/db-automation/mysql/*.sh
```

---

## 3. Running Operations

### Automated Backups (Cron)
To configure non-blocking, daily backups (using InnoDB online transaction snapshot captures) running at 2:00 AM:
```bash
sudo crontab -u mysql -e
```
*Inject the following line entry:*
```text
0 2 * * * /opt/db-automation/mysql/mysql_backup.sh > /dev/null 2>&1
```

### Manual Disaster Recovery (Interactive Prompt)
Use this option when manually processing a restore or changing target schema placements through an interactive shell:
```bash
sudo -i -u mysql /opt/db-automation/mysql/mysql_dr_restore.sh /var/backups/db/your_production_db_latest.sql.gz
```

---

## 4. Systemd Headless Execution & Monitoring

### Registration & Unit Deployment
```bash
# 1. Link configuration metadata variables to the active tracking directory
sudo cp /opt/db-automation/mysql/restore.env /var/backups/db/restore.env
sudo chown mysql:mysql /var/backups/db/restore.env
sudo chmod 600 /var/backups/db/restore.env

# 2. Deploy unit control configuration file
sudo cp mysql-restore.service /etc/systemd/system/mysql-restore.service
sudo chown root:root /etc/systemd/system/mysql-restore.service
sudo chmod 644 /etc/systemd/system/mysql-restore.service

# 3. Reload engine registry
sudo systemctl daemon-reload
```

### Executing the Headless Service
To alter target specifications dynamically, open `/var/backups/db/restore.env` and update the parameters. Then run:
```bash
sudo systemctl start mysql-restore.service
```
*(Note: Because this service is `Type=oneshot`, it runs the restore pipeline and immediately exits to an `inactive (dead)` state, consuming zero residual background resources).*

### Telemetry & Live Monitoring
```bash
# View active real-time console progress
journalctl -u mysql-restore.service -f

# Read flat structural files
cat /var/backups/db/systemd_restore.log
```