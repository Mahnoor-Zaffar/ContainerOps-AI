# Demo Script (90 seconds)

## Scene 1: Setup (10s)
```bash
git clone https://github.com/Mahnoor-Zaffar/ContainerOps-AI.git
cd ContainerOps-AI
make setup && make up
```

## Scene 2: Health Check (10s)
```bash
make health
```
Output:
```
containerops-api        healthy
containerops-postgres   healthy
{"status":"healthy","version":"1.0.0","database":"connected"}
```

## Scene 3: Create Data (10s)
```bash
curl -X POST http://localhost:8000/users/ \
  -H "Content-Type: application/json" \
  -d '{"name": "Alice", "email": "alice@example.com"}'

curl http://localhost:8000/users/
```

## Scene 4: Backup (10s)
```bash
make backup
```

## Scene 5: Destroy (10s)
```bash
docker compose down -v
make up
curl http://localhost:8000/users/
# Output: [] (empty)
```

## Scene 6: Restore (15s)
```bash
make restore FILE=backups/database-*.sql
curl http://localhost:8000/users/
# Output: [{"name": "Alice", ...}] (data restored)
```

## Scene 7: AI-Assisted Debug (20s)
OpenCode:
> "Check the health of the application stack"

OpenCode runs:
- docker compose ps
- curl /health
- Reports status

## Scene 8: End (5s)
```
ContainerOps AI — AI-Assisted Container Operations
```
