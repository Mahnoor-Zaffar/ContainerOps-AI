# Example: Inspect the Environment

## Scenario

Examine the current state of the containerized application stack.

## Manual Commands

```bash
# Container status
docker compose ps

# Container details
docker inspect containerops-api

# Network configuration
docker network inspect dockers_app_network

# Volume information
docker volume inspect dockers_postgres_data

# Resource usage
docker stats --no-stream
```

## AI Workflow

```
Developer: "Inspect the application environment and tell me the current state."

OpenCode:
1. docker compose ps
2. docker inspect containerops-api (checks config, network, volumes)
3. docker network inspect dockers_app_network
4. docker volume inspect dockers_postgres_data
5. Reports structured summary of:
   - Container states
   - Network configuration
   - Volume mounts
   - Resource allocation
```

## What to Look For

| Check | Command | Expected |
|-------|---------|----------|
| Container running | `docker compose ps` | Both up |
| Health status | `docker compose ps` | Both healthy |
| Network exists | `docker network ls` | app_network present |
| Volume exists | `docker volume ls` | postgres_data present |
| Ports exposed | `docker compose ps` | 8000/tcp on api |

## Common Findings

- **Container restarting:** Check logs for errors
- **Unhealthy:** Health check failing, investigate cause
- **No network:** Recreate with `docker compose up`
- **No volume:** Volume was removed with `-v` flag
