# Example: Service Restart

## Scenario

Restart a service to resolve an issue or apply configuration changes.

## Manual Restart

```bash
# Restart all services
make restart

# Restart specific service
docker compose restart api
docker compose restart postgres

# Force recreation
docker compose up -d --force-recreate api
```

## AI Workflow

```
Developer: "The API service seems slow. Restart it and verify it comes back healthy."

OpenCode:
1. docker compose restart api
2. docker compose ps (wait for healthy)
3. curl http://localhost:8000/health
4. Reports: "API restarted. Health check passing."
```

## Restart vs Recreate

| Action | Command | Effect |
|--------|---------|--------|
| Restart | `docker compose restart` | Stop and start container |
| Recreate | `docker compose up -d --force-recreate` | Build new container |
| Rebuild | `docker compose build && docker compose up -d` | Rebuild image |

## When to Use Each

- **Restart:** Process hung, temporary issue
- **Recreate:** Configuration changed, environment updated
- **Rebuild:** Code changed, dependencies updated

## Safety Considerations

- API restart causes brief downtime (seconds)
- PostgreSQL restart may affect connections
- Always verify health after restart
- Check logs for errors post-restart
