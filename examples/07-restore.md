# Example: Database Restore

## Scenario

Restore the database from a backup after data loss or corruption.

## Manual Restore

```bash
# List available backups
ls -la backups/

# Restore specific backup
make restore FILE=backups/database-20240101-120000.sql
```

## AI Workflow

```
Developer: "Restore the database from the latest backup."

OpenCode:
1. ls -lt backups/ (find latest backup)
2. bash scripts/restore.sh backups/database-YYYYMMDD-HHMMSS.sql
3. docker exec containerops-postgres pg_isready (verify connectivity)
4. curl http://localhost:8000/users/ (verify data)
5. Reports: "Database restored. Users available."
```

## Restore Process

1. **Stop API** (optional, prevents errors during restore)
2. **Run restore script** (psql imports SQL)
3. **Verify database** (pg_isready)
4. **Start API** (if stopped)
5. **Verify data** (query users)

## Safety Confirmation

The restore script requires confirmation:

```
Restoring containerops on containerops-postgres from backups/database-20240101-120000.sql...
WARNING: This will overwrite all existing data in containerops.
Are you sure? (yes/no):
```

## Post-Restore Verification

```bash
# Check database connectivity
make health

# Check data
curl http://localhost:8000/users/

# Check specific user
curl http://localhost:8000/users/<uuid>
```

## Partial Restore

For selective data recovery, extract specific tables:

```bash
# Extract specific table from backup
grep -A 1000 "COPY.*users" backups/database-*.sql | head -100 > users_only.sql

# Restore specific table
docker exec -i containerops-postgres psql -U containerops -d containerops < users_only.sql
```
