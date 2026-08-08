# Disaster Recovery

## Overview

This document defines the backup and recovery procedures for ContainerOps AI.

## Definitions

| Term | Definition |
|------|------------|
| **RPO** (Recovery Point Objective) | Maximum acceptable data loss = time since last backup |
| **RTO** (Recovery Time Objective) | Maximum acceptable downtime = time to restore service |

**Scope:** This is a development/demo system, not production HA. RPO and RTO are defined for demonstration purposes.

## Backup Strategy

### What is Backed Up

- PostgreSQL database (schema + data)
- Timestamped for point-in-time recovery

### What is NOT Backed Up

- Docker volumes (raw)
- Container configurations (stored in Git)
- Application code (stored in Git)

### Backup Location

```
backups/
├── database-20240101-120000.sql
├── database-20240102-120000.sql
└── database-20240103-120000.sql
```

## Backup Procedure

### Manual Backup

```bash
make backup
```

### Automated Backup

For production, add to cron:

```bash
0 2 * * * cd /path/to/containerops-ai && make backup
```

### Backup Verification

```bash
# Check backup file
ls -la backups/

# Verify SQL is valid
head -20 backups/database-*.sql
```

## Recovery Procedures

### Scenario 1: Database Corruption

**Symptoms:**
- API returns database errors
- PostgreSQL logs show corruption
- Data inconsistency

**Recovery:**

```bash
# 1. Stop the stack
make down

# 2. Remove corrupted volume
docker volume rm dockers_postgres_data

# 3. Start fresh PostgreSQL
make up

# 4. Restore from backup
make restore FILE=backups/database-YYYYMMDD-HHMMSS.sql

# 5. Verify
make health
curl http://localhost:8000/users/
```

### Scenario 2: Accidental Data Deletion

**Symptoms:**
- Data missing from database
- No application errors

**Recovery:**

```bash
# 1. Identify last good backup
ls -lt backups/

# 2. Stop API (keep PostgreSQL running)
docker compose stop api

# 3. Restore specific backup
docker exec -i containerops-postgres psql -U containerops -d containerops \
  < backups/database-YYYYMMDD-HHMMSS.sql

# 4. Start API
docker compose start api

# 5. Verify
curl http://localhost:8000/users/
```

### Scenario 3: Complete System Failure

**Symptoms:**
- All containers lost
- Volume data lost
- Only backups remain

**Recovery:**

```bash
# 1. Rebuild images
make setup

# 2. Start stack
make up

# 3. Restore backup
make restore FILE=backups/database-YYYYMMDD-HHMMSS.sql

# 4. Verify
make health
curl http://localhost:8000/users/
```

### Scenario 4: Container Removal

**Symptoms:**
- Container removed but volume intact

**Recovery:**

```bash
# 1. Start stack (volume reattaches)
make up

# 2. Verify data
curl http://localhost:8000/users/
```

No restore needed — volume persisted.

## Recovery Steps Reference

```
1. Stop services
      ↓
2. Assess damage
      ↓
3. Remove corrupted resources
      ↓
4. Rebuild if needed
      ↓
5. Start fresh services
      ↓
6. Restore from backup
      ↓
7. Verify data integrity
      ↓
8. Resume operations
```

## Failure Assumptions

| Failure Type | Data Loss | Recovery Time |
|--------------|-----------|---------------|
| Container removal | None (volume persists) | Seconds |
| Volume removal | Full (from last backup) | Minutes |
| Disk failure | Full (from last backup) | Minutes |
| Accidental deletion | Partial (from backup) | Minutes |

## Limitations

This system does NOT provide:
- High availability
- Automatic failover
- Real-time replication
- Point-in-time recovery (only backup-time recovery)
- Cross-region backup

For production HA, consider:
- PostgreSQL streaming replication
- Kubernetes with persistent volumes
- Managed database services (RDS, Cloud SQL)

## Testing Recovery

Run the full recovery workflow periodically:

```bash
# 1. Create test data
curl -X POST http://localhost:8000/users/ \
  -H "Content-Type: application/json" \
  -d '{"name": "Test", "email": "test@example.com"}'

# 2. Backup
make backup

# 3. Destroy
docker compose down -v

# 4. Recreate
make up

# 5. Restore
make restore FILE=backups/database-YYYYMMDD-HHMMSS.sql

# 6. Verify
curl http://localhost:8000/users/
```

See `examples/08-recovery.md` for a detailed walkthrough.
