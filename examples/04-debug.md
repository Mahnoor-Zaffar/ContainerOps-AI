# Example: AI-Assisted Debugging

## Scenario

A service is unhealthy. Use AI to diagnose the root cause without making changes.

## Setup: Intentional Failure

```bash
# Stop PostgreSQL to simulate failure
docker compose stop postgres
```

Now the API will be unhealthy because it can't connect to the database.

## AI Diagnostic Workflow

```
Developer: "The API service is unhealthy. Diagnose the issue. Do not modify anything."

OpenCode:
1. docker compose ps
   → Sees: postgres stopped, api unhealthy

2. docker inspect containerops-api
   → Checks: health check config, dependencies, environment

3. docker compose logs api
   → Sees: connection refused errors to postgres:5432

4. docker inspect containerops-postgres
   → Sees: container is stopped

5. Diagnosis:
   "PostgreSQL container is stopped. API health check fails because
    it cannot connect to the database. The root cause is that the
    postgres service was stopped."

6. Root cause analysis:
   - postgres container state: exited
   - API dependency: postgres (service_healthy)
   - API health check: attempting connection to postgres:5432
   - Error: connection refused
```

## Diagnostic Steps

| Step | Command | Purpose |
|------|---------|---------|
| 1 | `docker compose ps` | Identify which service is affected |
| 2 | `docker inspect` | Check container configuration |
| 3 | `docker compose logs` | Find error messages |
| 4 | `docker network inspect` | Verify network connectivity |
| 5 | `docker stats` | Check resource usage |

## What NOT to Do

Don't immediately fix things. First understand:

1. **What** is failing?
2. **Why** is it failing?
3. **When** did it start failing?
4. **What** are the symptoms?

## Proposed Remediation

After diagnosis, AI proposes (but doesn't execute):

```
Proposed action:
1. Start PostgreSQL: docker compose start postgres
2. Wait for health check: docker compose ps
3. Verify API health: curl http://localhost:8000/health

Requesting approval before proceeding.
```

This follows the **Observe → Reason → Propose → Approve → Act** pattern.
