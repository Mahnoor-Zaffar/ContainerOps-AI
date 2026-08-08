# Example: Database Backup

## Scenario

Create a backup of the PostgreSQL database.

## Manual Backup

```bash
make backup
```

Output:
```
Backing up containerops from containerops-postgres...
Backup created: backups/database-20240101-120000.sql
Size: 12345 bytes
```

## AI Workflow

```
Developer: "Create a backup of the database."

OpenCode:
1. bash scripts/backup.sh
2. ls -la backups/
3. Reports: "Backup created at backups/database-YYYYMMDD-HHMMSS.sql"
```

## Backup Details

The backup script:
1. Creates `backups/` directory if needed
2. Runs `pg_dump` inside the PostgreSQL container
3. Outputs timestamped SQL file
4. Verifies file was created

## Backup File Contents

```sql
-- PostgreSQL database dump
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE TABLE users (
    id UUID PRIMARY KEY,
    name VARCHAR(255),
    email VARCHAR(255) UNIQUE,
    created_at TIMESTAMP WITH TIME ZONE,
    updated_at TIMESTAMP WITH TIME ZONE
);
-- ... data inserts ...
```

## Backup Schedule

For development: manual backups before major changes.

For production: automated daily backups.

```bash
# Add to crontab
0 2 * * * cd /path/to/containerops-ai && make backup
```

## Verification

```bash
# Check backup exists
ls -la backups/

# Check backup size (should be > 0 bytes)
wc -c backups/database-*.sql

# Preview backup content
head -20 backups/database-*.sql
```
