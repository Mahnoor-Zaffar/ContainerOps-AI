# Persistence

## Concept

Container lifecycle and data lifecycle are different concerns.

```
Container created → Container started → Container stopped → Container removed
        │                    │                  │                  │
        └────────────────────┴──────────────────┴──────────────────┘
                                     │
                              Data persists
                                     │
                              Volume intact
```

## Demonstrating Persistence

### Step 1: Start and Create Data

```bash
make up

# Create a user
curl -X POST http://localhost:8000/users/ \
  -H "Content-Type: application/json" \
  -d '{"name": "Alice", "email": "alice@example.com"}'

# Verify
curl http://localhost:8000/users/
```

### Step 2: Stop and Restart (Data Persists)

```bash
make down
make up

# Data still exists
curl http://localhost:8000/users/
```

### Step 3: Destroy with Volume (Data Lost)

```bash
docker compose down -v
make up

# Data is gone
curl http://localhost:8000/users/
```

## Key Commands

| Command | Data Behavior |
|---------|---------------|
| `docker compose down` | Volume persists |
| `docker compose down -v` | Volume deleted |
| `docker compose restart` | Volume persists |

## Volume Inspection

```bash
# List volumes
docker volume ls | grep containerops

# Inspect volume
docker volume inspect dockers_postgres_data

# Check volume size
docker system df -v
```

## Backup Strategy

Persistent volumes are not a backup strategy. They protect against container removal but not disk failure, accidental deletion, or corruption.

Always maintain separate backups:

```bash
make backup
```

See [disaster-recovery.md](disaster-recovery.md) for full backup and recovery procedures.
