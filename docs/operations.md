# Operations

## Quick Reference

| Action | Command |
|--------|---------|
| Start | `make up` |
| Stop | `make down` |
| Restart | `make restart` |
| Status | `make status` |
| Logs | `make logs` |
| Health | `make health` |
| Test | `make test` |
| Lint | `make lint` |
| Backup | `make backup` |
| Restore | `make restore FILE=...` |
| Clean | `make clean` |

## Starting the Stack

```bash
# First time
make setup

# Subsequent
make up
```

## Checking Status

```bash
# Container status
make status

# Health check
make health

# Detailed logs
make logs
```

## Debugging

### Container Not Starting

```bash
# Check logs
docker compose logs api
docker compose logs postgres

# Check status
docker compose ps -a

# Inspect container
docker inspect containerops-api
```

### Database Connection Issues

```bash
# Test PostgreSQL connectivity
docker exec containerops-postgres pg_isready -U containerops

# Check database
docker exec -it containerops-postgres psql -U containerops -d containerops
```

### API Not Responding

```bash
# Check API logs
docker compose logs api

# Test health endpoint
curl http://localhost:8000/health

# Check if port is in use
lsof -i :8000
```

## Backup Operations

### Create Backup

```bash
make backup
```

Backups are stored in `backups/` with timestamp filenames.

### List Backups

```bash
ls -la backups/
```

### Restore Backup

```bash
make restore FILE=backups/database-20240101-120000.sql
```

## Log Management

### View Logs

```bash
# All services
make logs

# Specific service
make logs-api
make logs-postgres

# Since last 10 minutes
docker compose logs --since 10m

# With timestamps
docker compose logs -t
```

### Log Files

Docker logs are managed by the Docker daemon. For persistent logging, consider adding a logging driver.

## Cleanup

### Remove Stopped Containers

```bash
docker compose rm
```

### Remove Volumes

```bash
docker compose down -v
```

### Full Cleanup

```bash
make clean
```

### Remove Everything

```bash
make destroy
```

## Resource Monitoring

```bash
# Container resource usage
docker stats

# Specific container
docker stats containerops-api containerops-postgres

# Disk usage
docker system df
```

## Common Issues

| Symptom | Cause | Solution |
|---------|-------|----------|
| API won't start | PostgreSQL unhealthy | Wait for PG health check |
| Connection refused | Wrong host/port | Check `POSTGRES_HOST` |
| Permission denied | Running as root | Use non-root user |
| Port in use | Another process | `lsof -i :8000` |
| Volume not persisting | Used `-v` flag | Don't use `down -v` |
