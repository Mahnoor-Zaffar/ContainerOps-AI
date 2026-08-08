# Architecture

## System Overview

ContainerOps AI is a two-service containerized application demonstrating production infrastructure patterns.

```
┌─────────────────────────────────────────────────────────┐
│                    Docker Engine                         │
│                                                         │
│  ┌─────────────────────────────────────────────────┐   │
│  │              app_network (bridge)                │   │
│  │                                                  │   │
│  │  ┌──────────────┐       ┌──────────────┐        │   │
│  │  │   api:8000   │──────▶│ postgres:5432│        │   │
│  │  │  (FastAPI)   │       │  (PostgreSQL) │        │   │
│  │  └──────────────┘       └──────────────┘        │   │
│  │         │                      │                │   │
│  │         └──────────┬───────────┘                │   │
│  │                    │                            │   │
│  └────────────────────┼────────────────────────────┘   │
│                       │                                 │
│              ┌────────┴────────┐                        │
│              │  postgres_data  │                        │
│              │    (volume)     │                        │
│              └─────────────────┘                        │
└─────────────────────────────────────────────────────────┘
                          │
                          │ :8000
                          ▼
                    Host Machine
```

## Services

### API Service (FastAPI)

| Property | Value |
|----------|-------|
| Image | `python:3.12-slim` |
| Port | 8000 (exposed to host) |
| User | `appuser` (non-root) |
| Health | `GET /health` |
| Dependencies | PostgreSQL |

**Endpoints:**
- `GET /health` — Service health with DB connectivity
- `GET /users` — List all users
- `POST /users` — Create user
- `GET /users/{id}` — Get user by ID

### PostgreSQL Service

| Property | Value |
|----------|-------|
| Image | `postgres:16-alpine` |
| Port | 5432 (internal only) |
| User | `containerops` |
| Health | `pg_isready` |
| Volume | `postgres_data` |

**Configuration:**
- Database: `containerops`
- Initialization: `docker/postgres/init/001_schema.sql`
- Persistent storage: Named Docker volume

## Networking

### Isolation Model

```
Internet
    │
    ▼
Host :8000
    │
    ▼
┌─────────────────────────────┐
│      app_network            │
│                             │
│  api ───────▶ postgres      │
│  (8000)       (5432)        │
│                             │
└─────────────────────────────┘
```

**Key decisions:**
- PostgreSQL is NOT exposed to host — only reachable within `app_network`
- API port 8000 is the only externally accessible port
- Services communicate via Docker DNS (`postgres` hostname)

### Network Configuration

```yaml
networks:
  app_network:
    driver: bridge
```

## Storage

### Container Filesystem vs Docker Volume

| Location | Persistence | Purpose |
|----------|-------------|---------|
| Container filesystem | Ephemeral | Application code, OS |
| `postgres_data` volume | Persistent | Database files |

### Volume Configuration

```yaml
volumes:
  postgres_data:
    driver: local
```

**Behavior:**
- `docker compose down` — Volume persists
- `docker compose down -v` — Volume deleted (data loss)
- `docker compose up` — Volume reattached

## Lifecycle

### Service States

```
create → start → healthy → stop → remove
                ↓
            unhealthy → restart → healthy
```

### Health Check Timing

| Service | Interval | Timeout | Start Period | Retries |
|---------|----------|---------|--------------|---------|
| API | 30s | 5s | 10s | 3 |
| PostgreSQL | 10s | 5s | 30s | 5 |

### Startup Order

```
PostgreSQL starts
    ↓
Health check passes (pg_isready)
    ↓
API starts (depends_on: service_healthy)
    ↓
API health check passes
    ↓
System ready
```

## Resource Limits

| Service | CPU Limit | Memory Limit | CPU Reserve | Memory Reserve |
|---------|-----------|--------------|-------------|----------------|
| API | 0.50 | 512M | 0.25 | 256M |
| PostgreSQL | 1.00 | 1G | 0.50 | 512M |

## Configuration

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `POSTGRES_DB` | `containerops` | Database name |
| `POSTGRES_USER` | `containerops` | Database user |
| `POSTGRES_PASSWORD` | `changeme` | Database password |
| `DATABASE_URL` | (computed) | Full connection URL |

### Secret Management

- Never commit `.env` files
- Use `.env.example` as template
- Docker MCP secret management for AI workflows

## Disaster Recovery

```
Normal Operation
       │
       ▼
Backup (pg_dump)
       │
       ▼
Failure occurs
       │
       ▼
Recreate container
       │
       ▼
Restore (psql)
       │
       ▼
Verify data
```

See [docs/disaster-recovery.md](docs/disaster-recovery.md) for detailed procedures.
