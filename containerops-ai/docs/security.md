# Security

## Principles

1. **Least privilege** — Containers run with minimum required permissions
2. **Secret isolation** — No secrets in code, images, or version control
3. **Network isolation** — Only necessary ports exposed
4. **Defense in depth** — Multiple security layers

## Container Security

### Non-Root Execution

API container runs as `appuser`:

```dockerfile
RUN groupadd -r appuser && useradd -r -g appuser -d /app -s /sbin/nologin appuser
USER appuser
```

### Minimal Base Images

| Service | Base Image | Size |
|---------|------------|------|
| API | `python:3.12-slim` | ~150MB |
| PostgreSQL | `postgres:16-alpine` | ~80MB |

### Read-Only Filesystem

Consider adding to `compose.yaml`:

```yaml
api:
  read_only: true
  tmpfs:
    - /tmp
```

## Secret Management

### What NOT to Do

```dockerfile
# NEVER
ENV POSTGRES_PASSWORD=secret123
```

```yaml
# NEVER
environment:
  - POSTGRES_PASSWORD=hardcoded
```

### What to Do

```bash
# .env file (gitignored)
POSTGRES_PASSWORD=secure_password_here
```

```yaml
# compose.yaml reads from .env
environment:
  - POSTGRES_PASSWORD=${POSTGRES_PASSWORD}
```

### .gitignore Protection

```
.env
.env.*
!.env.example
```

## Network Security

### Port Exposure

| Port | Exposed | Purpose |
|------|---------|---------|
| 8000 | Yes (host) | API access |
| 5432 | No | Internal only |

PostgreSQL is only reachable within `app_network`:

```yaml
networks:
  app_network:
    driver: bridge
```

### Service Communication

```
Host → :8000 → API → :5432 → PostgreSQL
              (exposed)      (internal)
```

## MCP Tool Governance

When using Docker MCP, AI agents should not receive unrestricted access.

### Permission Tiers

**READ (safe):**
- `inspect`
- `logs`
- `status`
- `health`

**WRITE (requires approval):**
- `restart`
- `create`
- `start`

**DESTRUCTIVE (never automatic):**
- `remove`
- `prune`
- `delete volume`

### Docker Socket

The Docker socket (`/var/run/docker.sock`) grants root access to the host. When mounting it for MCP:

- Understand the security implications
- Use Docker MCP's tool filtering
- Implement approval workflows for destructive operations

## Image Security

### Scanning

```bash
# Using Trivy
trivy image containerops-api:latest
trivy image containerops-postgres:latest
```

### Policy

| Severity | Action |
|----------|--------|
| CRITICAL | Fail build |
| HIGH | Fail if exploitable |
| MEDIUM | Report |
| LOW | Report |

## Dependency Management

```bash
# Python dependencies
pip-audit

# Docker base image updates
docker pull postgres:16-alpine
docker pull python:3.12-slim
```

## Checklist

- [ ] No secrets in Git
- [ ] No secrets in Dockerfiles
- [ ] No secrets in compose.yaml
- [ ] Non-root containers
- [ ] Minimal base images
- [ ] Only necessary ports exposed
- [ ] Resource limits set
- [ ] Health checks configured
- [ ] .dockerignore configured
- [ ] MCP tool permissions defined
