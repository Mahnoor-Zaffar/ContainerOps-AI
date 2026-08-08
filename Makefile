.PHONY: setup build up down logs health test lint backup restore clean restart status dashboard

setup:
	cp -n .env.example .env 2>/dev/null || true
	docker compose build

build:
	docker compose build

up:
	docker compose up -d

down:
	docker compose down

logs:
	docker compose logs -f

logs-api:
	docker compose logs -f api

logs-postgres:
	docker compose logs -f postgres

health:
	docker compose ps
	@echo ""
	@echo "API Health:"
	@curl -s http://localhost:8000/health 2>/dev/null || echo "API not responding"

restart:
	docker compose restart

restart-api:
	docker compose restart api

restart-postgres:
	docker compose restart postgres

status:
	docker compose ps -a
	@echo ""
	@echo "Volumes:"
	@docker volume ls | grep containerops || echo "  No volumes found"
	@echo ""
	@echo "Networks:"
	@docker network ls | grep containerops || echo "  No networks found"

test:
	python -m pytest tests/ -v

lint:
	ruff check app/ tests/
	ruff format --check app/ tests/

format:
	ruff format app/ tests/

backup:
	@bash scripts/backup.sh

restore:
	@if [ -z "$(FILE)" ]; then \
		echo "Usage: make restore FILE=path/to/backup.sql" >&2; \
		exit 1; \
	fi
	@bash scripts/restore.sh $(FILE)

clean:
	docker compose down -v --remove-orphans
	rm -rf backups/*.sql
	rm -rf __pycache__ .pytest_cache .ruff_cache .mypy_cache
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete 2>/dev/null || true

destroy:
	docker compose down -v --remove-orphans --rmi local
	docker volume prune -f

dashboard:
	@bash scripts/dashboard.sh
