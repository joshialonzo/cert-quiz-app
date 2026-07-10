.PHONY: help install test lint deploy-dev deploy-prod destroy-dev \
        docker-up docker-down docker-logs db-shell redis-shell \
        db-backup db-restore migrate seed

# ── Help ──────────────────────────────────────────────────────────────────────
help:
	@echo ""
	@echo "cert-quiz-app commands:"
	@echo ""
	@echo "  Local development:"
	@echo "    make install       Install all dependencies"
	@echo "    make docker-up     Start all containers"
	@echo "    make docker-down   Stop all containers"
	@echo "    make docker-logs   Tail container logs"
	@echo "    make migrate       Run Django migrations"
	@echo "    make seed          Seed question bank from content/"
	@echo "    make db-shell      Open psql in postgres container"
	@echo "    make redis-shell   Open redis-cli in redis container"
	@echo ""
	@echo "  Testing:"
	@echo "    make test          Run all tests (unit + BDD)"
	@echo "    make test-unit     Run unit tests only"
	@echo "    make test-bdd      Run BDD feature tests only"
	@echo "    make test-cov      Run tests with coverage report"
	@echo ""
	@echo "  Database:"
	@echo "    make db-backup     Run pg_dump to local backups/"
	@echo "    make db-restore    Restore from latest backup"
	@echo ""
	@echo "  AWS / CDK:"
	@echo "    make cdk-diff-dev  Preview dev infrastructure changes"
	@echo "    make cdk-diff-prod Preview prod infrastructure changes"
	@echo "    make deploy-dev    Deploy dev environment"
	@echo "    make destroy-dev   Destroy dev environment"
	@echo "    make deploy-prod   Deploy prod environment"
	@echo ""

# ── Dependencies ──────────────────────────────────────────────────────────────
install:
	cd backend && python -m venv .venv && \
	  source .venv/bin/activate && \
	  pip install -r requirements.txt
	cd infra && python -m venv .venv && \
	  source .venv/bin/activate && \
	  pip install -r requirements.txt
	cd frontend && npm install
	npm install -g aws-cdk
	@echo "✓ All dependencies installed"

# ── Docker ────────────────────────────────────────────────────────────────────
docker-up:
	docker compose -f docker-compose.dev.yml up -d
	@echo "✓ Containers started"
	@echo "  Django:   http://localhost:8000"
	@echo "  Postgres: localhost:5432"
	@echo "  Redis:    localhost:6379"

docker-down:
	docker compose -f docker-compose.dev.yml down

docker-logs:
	docker compose -f docker-compose.dev.yml logs -f

docker-build:
	docker compose -f docker-compose.dev.yml build

# ── Database ──────────────────────────────────────────────────────────────────
db-shell:
	docker compose -f docker-compose.dev.yml exec postgres \
	  psql -U certquiz -d certquiz

redis-shell:
	docker compose -f docker-compose.dev.yml exec redis redis-cli

migrate:
	docker compose -f docker-compose.dev.yml exec django \
	  python manage.py migrate

seed:
	docker compose -f docker-compose.dev.yml exec django \
	  python manage.py seed_cert --cert aws/aif-c01

db-backup:
	@mkdir -p backups
	docker compose -f docker-compose.dev.yml exec -T postgres \
	  pg_dump -U certquiz certquiz > backups/backup-$$(date +%Y%m%d-%H%M%S).sql
	@echo "✓ Backup saved to backups/"

db-restore:
	@echo "Restoring from latest backup..."
	@LATEST=$$(ls -t backups/*.sql | head -1); \
	  docker compose -f docker-compose.dev.yml exec -T postgres \
	  psql -U certquiz certquiz < $$LATEST
	@echo "✓ Restore complete"

# ── Tests ─────────────────────────────────────────────────────────────────────
test: docker-up
	cd backend && source .venv/bin/activate && \
	  pytest tests/unit tests/features -v

test-unit:
	cd backend && source .venv/bin/activate && \
	  pytest tests/unit -v

test-bdd:
	cd backend && source .venv/bin/activate && \
	  pytest tests/features -v

test-cov:
	cd backend && source .venv/bin/activate && \
	  pytest tests/unit tests/features \
	    --cov=apps --cov-report=html --cov-report=term-missing
	@echo "✓ Coverage at backend/htmlcov/index.html"

# ── CDK ───────────────────────────────────────────────────────────────────────
cdk-diff-dev:
	cd infra && source .venv/bin/activate && \
	  cdk diff --all -c env=dev

cdk-diff-prod:
	cd infra && source .venv/bin/activate && \
	  cdk diff --all -c env=prod

deploy-dev:
	cd infra && source .venv/bin/activate && \
	  cdk deploy --all -c env=dev --require-approval never

destroy-dev:
	cd infra && source .venv/bin/activate && \
	  cdk destroy --all -c env=dev --force

deploy-prod:
	cd infra && source .venv/bin/activate && \
	  cdk deploy --all -c env=prod --require-approval never
