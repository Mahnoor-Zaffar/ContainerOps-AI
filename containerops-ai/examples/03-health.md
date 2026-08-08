# Example: Health Status Checks

## Scenario

Verify all services are healthy and responding.

## Manual Checks

```bash
# Overall status
make health

# API health endpoint
curl http://localhost:8000/health

# PostgreSQL health
docker exec containerops-postgres pg_isready -U containerops

# Container health status
docker inspect --format='{{.State.Health.Status}}' containerops-api
docker inspect --format='{{.State.Health.Status}}' containerops-postgres
```

## AI Workflow

```
Developer: "Check the health of the application stack."

OpenCode:
1. docker compose ps (checks container status)
2. curl http://localhost:8000/health (API health)
3. docker exec containerops-postgres pg_isready (DB health)
4. Reports:
   API:        healthy
   PostgreSQL: healthy
   Database:   connected
```

## Health Check Details

### API Health Check

```yaml
healthcheck:
  test: ["CMD", "python", "-c", "import httpx; httpx.get('http://localhost:8000/health').raise_for_status()"]
  interval: 30s
  timeout: 5s
  retries: 3
  start_period: 10s
```

### PostgreSQL Health Check

```yaml
healthcheck:
  test: ["CMD-SHELL", "pg_isready -U containerops -d containerops"]
  interval: 10s
  timeout: 5s
  retries: 5
  start_period: 30s
```

## Understanding Health States

| State | Meaning |
|-------|---------|
| `starting` | Health check not yet passed |
| `healthy` | Health check passing |
| `unhealthy` | Health check failing |

## Troubleshooting Unhealthy Services

1. **Check logs:** `docker compose logs api`
2. **Check dependencies:** Is PostgreSQL healthy first?
3. **Check resources:** `docker stats`
4. **Check configuration:** `docker inspect`
