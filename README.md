# Production RHEL Database Automation Framework

An enterprise-ready repository for automated backup, interactive disaster recovery, and systemd service management on Red Hat Enterprise Linux (RHEL).

## Repository Architecture
```text
database_automation/
├── README.md               # Main Roadmap & Abstraction Matrix
├── postgresql/             # PostgreSQL Management Engine
│   ├── README.md
│   ├── pg_backup.sh
│   ├── pg_dr_restore.sh
│   ├── pg_systemd_restore.sh
│   ├── db-restore.service
│   └── restore.env
└── mysql/                  # MySQL Management Engine
    ├── README.md
    ├── mysql_backup.sh
    ├── mysql_dr_restore.sh
    ├── mysql_systemd_restore.sh
    ├── mysql-restore.service
    └── restore.env
```

## Supported Platforms
- **PostgreSQL**: Version 13+ (Tested on RHEL 8/9)
- **MySQL / Percona**: Version 8.0+ (Tested on RHEL 8/9)

---

## Technical Extension Matrix (Roadmap Placeholder)

This framework is built modularly. Future expansions can easily be added by dropping new vendor directories into the root folder.

### 1. Microsoft SQL Server (MS-SQL) for Linux
- **Target OS:** RHEL 8/9
- **Native Tools:** `mssql-server-agent`, `sqlcmd`
- **Methodology:** Call internal T-SQL commands (`BACKUP DATABASE` / `RESTORE DATABASE`) wrapped under bash pipelines or systemd tasks.

### 2. Oracle Database Enterprise Edition
- **Target OS:** Oracle Linux / RHEL
- **Native Tools:** Oracle Recovery Manager (`rman`), `expdp`/`impdp`
- **Methodology:** Systemd targets interacting with Oracle listeners and custom encrypted RMAN runtime profiles (`.rcv`).

---

## Global Permissions & Safety Rules
1. Never run these scripts as the root Linux account. Always use the native database service accounts (`postgres` or `mysql`).
2. Secure data directories strictly to prevent cross-user leakage:
   ```bash
   sudo mkdir -p /var/backups/db/
   sudo chmod 700 /var/backups/db/
   ```
