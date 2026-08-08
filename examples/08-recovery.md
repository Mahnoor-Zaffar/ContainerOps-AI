# Example: Full Disaster Recovery

## Scenario

Complete system failure. Rebuild from scratch using backups.

## Prerequisites

- At least one backup exists in `backups/`
- Docker and Docker Compose installed
- Repository cloned

## Recovery Steps

### Step 1: Assess Damage

```bash
# Check what exists
docker compose ps -a
docker volume ls | grep containerops
ls -la backups/
```

### Step 2: Clean Slate

```bash
# Remove everything
docker compose down -v --remove-orphans --rmi local
docker volume prune -f
```

### Step 3: Rebuild

```bash
# Rebuild images
make build

# Start fresh stack
make up
```

### Step 4: Restore Data

```bash
# Find latest backup
ls -lt backups/

# Restore
make restore FILE=backups/database-YYYYMMDD-HHMMSS.sql
```

### Step 5: Verify

```bash
# Check health
make health

# Check data
curl http://localhost:8000/users/

# Check specific endpoints
curl http://localhost:8000/health
```

## AI Recovery Workflow

```
Developer: "Perform a full disaster recovery. Rebuild the stack and restore from backup."

OpenCode:
1. docker compose down -v
2. docker volume prune -f
3. make build
4. make up
5. ls -lt backups/
6. bash scripts/restore.sh backups/database-YYYYMMDD-HHMMSS.sql
7. curl http://localhost:8000/health
8. curl http://localhost:8000/users/
9. Reports: "Recovery complete. All services healthy. Data restored."
```

## Recovery Checklist

- [ ] Old containers removed
- [ ] Old volumes removed
- [ ] Images rebuilt
- [ ] Fresh stack started
- [ ] PostgreSQL healthy
- [ ] API healthy
- [ ] Database connection working
- [ ] Data restored from backup
- [ ] Data verified

## Time Estimate

| Step | Time |
|------|------|
| Cleanup | 30s |
| Rebuild | 60s |
| Start | 30s |
| Restore | 30s |
| Verify | 10s |
| **Total** | **~3 minutes** |

## Data Loss Window

Data loss = time between last backup and failure.

If backup was created at 2:00 AM and failure at 10:00 AM:
- RPO = 8 hours
- Lost data = changes between 2:00 AM and 10:00 AM

## Lessons Learned

After recovery:
1. Document what caused the failure
2. Verify backup frequency is adequate
3. Consider automated backups
4. Test recovery procedure regularly
