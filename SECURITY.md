# Security

## Principles

1. **Least privilege**: Containers and AI agents run with minimum required permissions
2. **Defense in depth**: Multiple security layers
3. **Explicit trust**: No implicit access granted
4. **Audit trail**: Log all significant operations

## Container Security

### Non-Root Execution

API container runs as `appuser` (non-root):

```dockerfile
RUN groupadd -r appuser && useradd -r -g appuser -d /app -s /sbin/nologin appuser
USER appuser
```

### Read-Only Filesystem

Production compose uses read-only root filesystem:

```yaml
read_only: true
tmpfs:
  - /tmp
```

### Capability Dropping

All capabilities dropped, only necessary ones added:

```yaml
cap_drop:
  - ALL
cap_add:
  - NET_BIND_SERVICE  # API only
```

### No New Privileges

Prevents privilege escalation:

```yaml
security_opt:
  - no-new-privileges:true
```

## Network Security

### Port Exposure

| Port | Host Binding | Purpose |
|------|--------------|---------|
| 8000 | `127.0.0.1:8000` | API (localhost only) |
| 5432 | None | PostgreSQL (internal only) |

### Network Isolation

```yaml
networks:
  app_network:
    driver: bridge
```

PostgreSQL is only reachable within the Docker network.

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

### Docker Secrets (Production)

For production, use Docker secrets:

```yaml
secrets:
  db_password:
    file: ./secrets/db_password.txt
```

## MCP Tool Governance

### The Problem

AI agents with unrestricted Docker access can:
- Delete all containers
- Remove all volumes
- Access sensitive environment variables
- Execute arbitrary commands
- Modify system configuration

### The Solution: Permission Tiers

#### Tier 1: READ (Safe for AI)

- `docker compose ps` — Container status
- `docker compose logs` — View logs
- `docker inspect` — Container details
- `docker network inspect` — Network details
- `curl /health` — Health checks

**No approval required.**

#### Tier 2: WRITE (Requires Approval)

- `docker compose restart` — Restart services
- `docker compose up` — Start services
- `docker compose stop` — Stop services

**Requires human approval before execution.**

#### Tier 3: DESTRUCTIVE (Never Automatic)

- `docker compose down -v` — Remove volumes
- `docker volume rm` — Delete volumes
- `docker rm` — Remove containers
- `docker rmi` — Remove images
- `docker system prune` — System cleanup

**Never execute automatically. Always require explicit human approval.**

### Docker MCP Configuration

```json
{
  "mcpServers": {
    "docker": {
      "command": "docker",
      "args": ["mcp", "gateway", "run"],
      "env": {}
    }
  }
}
```

### Tool Filtering

Docker MCP supports tool filtering. Configure which tools are available:

```bash
# Only allow read operations
docker mcp tools call docker --tools "ps,logs,inspect"

# Block destructive operations
docker mcp config write --block-tools "rm,rmi,prune"
```

### Gateway Controls

```bash
# Run gateway with restrictions
docker mcp gateway run \
  --block-network \
  --block-secrets \
  --tools "ps,logs,inspect,health"
```

## AI Agent Boundaries

### What AI Should Do

1. Inspect container status
2. Read logs for debugging
3. Check health endpoints
4. Report diagnostics
5. Propose remediation

### What AI Should NOT Do

1. Automatically restart services
2. Delete containers or volumes
3. Modify environment variables
4. Execute arbitrary commands
5. Access secrets directly

### The Pattern

```
Observe → Reason → Propose → Approve → Act → Verify
```

Not:

```
AI → Execute
```

## Image Security

### Scanning

CI pipeline scans images with Trivy:

```yaml
- name: Run Trivy vulnerability scanner
  uses: aquasecurity/trivy-action@0.28.0
  with:
    image-ref: containerops-api:scan
    severity: CRITICAL,HIGH
    exit-code: 1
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
- [ ] Read-only filesystem (production)
- [ ] Capabilities dropped
- [ ] No new privileges
- [ ] Image scanning in CI
