# Example: Provision the Stack

## Scenario

Deploy the ContainerOps AI application stack for the first time.

## Steps

### 1. Clone and Setup

```bash
git clone https://github.com/Mahnoor-Zaffar/ContainerOps-AI.git
cd ContainerOps-AI
make setup
```

### 2. Verify Deployment

```bash
make status
```

Expected output:
```
NAME                    SERVICE                 STATUS
containerops-api        api                     running (healthy)
containerops-postgres   postgres                running (healthy)
```

### 3. Test the API

```bash
# Health check
curl http://localhost:8000/health
```

Expected:
```json
{
  "status": "healthy",
  "version": "1.0.0",
  "database": "connected"
}
```

### 4. Create Test Data

```bash
curl -X POST http://localhost:8000/users/ \
  -H "Content-Type: application/json" \
  -d '{"name": "Alice", "email": "alice@example.com"}'
```

## AI Workflow

When using OpenCode with Docker MCP:

```
Developer: "Deploy the application stack and verify all services are healthy."

OpenCode:
1. docker compose build
2. docker compose up -d
3. docker compose ps
4. curl http://localhost:8000/health
5. Reports: "Stack deployed. API healthy. PostgreSQL healthy."
```

## Verification

- [ ] API container running
- [ ] PostgreSQL container running
- [ ] Both containers healthy
- [ ] API responds to health check
- [ ] Database connection working
