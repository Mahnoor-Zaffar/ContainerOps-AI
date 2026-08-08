# ContainerOps AI

**AI-Assisted Container Operations with OpenCode + Docker MCP**

A production-minded containerized application stack operated through OpenCode and Docker MCP, demonstrating containerization, service orchestration, networking, persistence, observability, backup/recovery, security hardening, and AI-assisted infrastructure operations.

```
                         Developer
                            │
                            ▼
                         OpenCode
                            │
                            │ MCP
                            ▼
                  ┌─────────────────────┐
                  │ Docker MCP Gateway  │
                  │  Profiles           │
                  │  Tool filtering     │
                  │  Security           │
                  └──────────┬──────────┘
                             │
                             ▼
                      Docker Engine
                             │
             ┌───────────────┼───────────────┐
             │               │               │
             ▼               ▼               ▼
         FastAPI         PostgreSQL       Backup
        Container        Container         System
             │               │
             └───────┬───────┘
                     │
                Docker Network
                     │
                     ▼
              Persistent Volume
```

## Why I Built This

Most Docker tutorials stop at `docker run hello-world`. This project demonstrates what actually matters in production: health checks that distinguish running from healthy, persistent storage that survives container lifecycle, backup and recovery that can survive data loss, security hardening with least-privilege principles, and AI-assisted operations through MCP tool governance.

The infrastructure is the project. The API is deliberately small.

## Architecture

See [ARCHITECTURE.md](ARCHITECTURE.md) for detailed system architecture, networking, storage, and lifecycle documentation.

## Tech Stack

| Component | Technology |
|-----------|------------|
| Language | Python 3.12 |
| Framework | FastAPI |
| Database | PostgreSQL 16 |
| Containerization | Docker + Docker Compose |
| AI Interface | OpenCode + Docker MCP |
| CI/CD | GitHub Actions |
| Security Scanning | Trivy |
| Testing | Pytest |
| Linting | Ruff |

## Quick Start

```bash
# Clone
git clone https://github.com/Mahnoor-Zaffar/ContainerOps-AI.git
cd ContainerOps-AI

# Setup (creates .env, builds images)
make setup

# Start
make up

# Verify
make health

# Stop
make down
```

## Features

### Container Orchestration
- Multi-container application with Docker Compose
- Service dependency management with health-aware startup
- Isolated Docker networking
- Persistent volumes for PostgreSQL
- Resource limits and restart policies

### Database
- Containerized PostgreSQL 16
- Automatic schema initialization
- Persistent data across container recreation
- Health checks using `pg_isready`

### API
- FastAPI with async SQLAlchemy
- Health endpoint with database connectivity check
- User CRUD operations
- Pydantic validation
- Structured JSON logging

### Security
- Non-root API container
- Read-only root filesystem (production)
- All capabilities dropped, only necessary ones added
- No new privileges
- `.dockerignore` to prevent secret leakage
- No secrets in Compose file (`.env` only)
- PostgreSQL not exposed to host
- Minimal base images
- Trivy security scanning in CI

### Backup & Recovery
- Automated PostgreSQL backup via `pg_dump`
- Timestamped backup files
- Restore with verification
- Full disaster recovery workflow

### AI-Assisted Operations
- Docker MCP Gateway integration
- Tool governance with permission tiers (READ/WRITE/DESTRUCTIVE)
- Natural-language operational workflows
- AI-assisted debugging and diagnosis
- Observe → Reason → Propose → Approve → Act → Verify pattern

## AI Operational Workflows

See `examples/` for detailed workflow scenarios:

| Workflow | Description |
|----------|-------------|
| `01-provision.md` | Initial stack deployment |
| `02-inspect.md` | Environment inspection |
| `03-health.md` | Health status checks |
| `04-debug.md` | AI-assisted debugging |
| `05-restart.md` | Service restart procedures |
| `06-backup.md` | Database backup |
| `07-restore.md` | Database restore |
| `08-recovery.md` | Full disaster recovery |

## Security

See [SECURITY.md](SECURITY.md) for comprehensive security documentation including MCP tool governance.

Key features:
- Read-only root filesystem (production)
- Capability dropping
- No new privileges
- Trivy security scanning
- MCP tool permission tiers
- AI agent boundaries

## Backup & Disaster Recovery

```bash
# Create backup
make backup

# Restore from backup
make restore FILE=backups/database-YYYYMMDD-HHMMSS.sql
```

See [docs/disaster-recovery.md](docs/disaster-recovery.md) for full recovery procedures.

## Production Deployment

For production, use the production compose file:

```bash
# Set secure passwords
export POSTGRES_PASSWORD=$(openssl rand -base64 32)

# Deploy with production config
docker compose -f compose.prod.yaml up -d
```

Production features:
- Read-only root filesystem
- All capabilities dropped
- No new privileges
- Localhost-only port binding
- Structured logging with rotation

## Testing

```bash
# Run unit tests (no database required)
make test

# Run integration tests (requires database)
docker compose -f compose.test.yaml run test-runner

# Run with coverage
python -m pytest tests/ -v --tb=short
```

## CI/CD

GitHub Actions pipeline runs on every PR:
- Ruff linting
- Pytest test suite
- Docker build validation
- Compose configuration validation
- Trivy security scanning (CRITICAL/HIGH fail the build)

## Engineering Decisions

See `docs/decisions/` for Architecture Decision Records.

### Why PostgreSQL?
Provides meaningful persistence and operational concerns (backups, restores, health checks) that demonstrate real infrastructure competence.

### Why Docker Compose?
Local multi-container environment with reproducible orchestration without unnecessary Kubernetes complexity. See [ADR-001](docs/decisions/001-docker-compose-over-kubernetes.md).

### Why MCP?
Structured interface between AI agent and infrastructure tools with explicit permission boundaries.

### Why Not Kubernetes?
Would add orchestration complexity without improving the core demonstration of container fundamentals.

### Why Persistent Volumes?
Container lifecycle and data lifecycle are different concerns. This project explicitly demonstrates that distinction.

### Why Tool Filtering?
AI infrastructure access should follow least privilege. Not every available tool should be automatically granted to an AI agent.

## Project Structure

```
containerops-ai/
├── app/                        # FastAPI application
│   ├── main.py                 # App entry with logging
│   ├── config.py               # Settings via pydantic-settings
│   ├── database.py             # SQLAlchemy async engine
│   ├── models.py               # User model
│   ├── schemas.py              # Pydantic schemas
│   └── routes/                 # API routes
├── docker/
│   ├── api/                    # API Dockerfile
│   └── postgres/               # PostgreSQL Dockerfile + init
├── scripts/                    # Backup/restore scripts
├── tests/                      # Test suite
├── docs/                       # Documentation
│   └── decisions/              # Architecture Decision Records
├── examples/                   # AI workflow examples
├── .github/workflows/          # CI/CD with Trivy scanning
├── compose.yaml                # Development Docker Compose
├── compose.prod.yaml           # Production Docker Compose
├── compose.test.yaml           # Test Docker Compose
├── Makefile                    # Developer workflow
├── SECURITY.md                 # Security & MCP governance
├── ARCHITECTURE.md             # System architecture
└── DEMO.md                     # 90-second demo script
```

## Makefile Commands

| Command | Description |
|---------|-------------|
| `make setup` | Create .env, build images |
| `make up` | Start services |
| `make down` | Stop services |
| `make health` | Check service health |
| `make logs` | View service logs |
| `make test` | Run tests |
| `make lint` | Check code style |
| `make backup` | Backup database |
| `make restore FILE=...` | Restore from backup |
| `make clean` | Remove containers and volumes |

## License

MIT
