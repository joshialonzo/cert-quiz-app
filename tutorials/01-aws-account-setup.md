# Tutorial 01 — AWS Account, Tools, Repository, and Docker

**Series:** Cert Quiz App — AWS AI Practitioner Study App  
**Path:** `tutorials/01-aws-account-setup.md`  
**Cost:** $0 — nothing is deployed to AWS in this tutorial  
**Time:** ~2 hours  
**Next:** [Tutorial 02 — CDK Bootstrap + GitHub Actions OIDC](./02-cdk-bootstrap-github-actions.md)

---

## What you will have at the end

- A secured AWS account with MFA on root and IAM user
- All tools installed: AWS CLI, CDK, Docker, Python, Node.js, GitHub CLI
- AWS credentials configured and verified locally
- A GitHub repository with the complete project folder structure
- Docker running locally with PostgreSQL + pgvector, Redis, and Django
- A `Makefile` with commands for every common operation
- Everything verified before Tutorial 02 touches any AWS infrastructure

---

## Prerequisites

You need a machine running macOS, Ubuntu/Debian, or Windows.  
Check what you already have:

```bash
python3 --version    # need 3.11+
git --version
docker --version     # optional — installed in Part 2
```

> **Windows users:** use PowerShell as Administrator. Replace `brew install` with
> `winget install` or `choco install` (Chocolatey) throughout.

---

## Part 1 — AWS Account Setup

### 1.1 Create the root account

Go to [aws.amazon.com](https://aws.amazon.com) → **Create an AWS Account**.

```
Email:     use a dedicated address  e.g. yourname+aws@gmail.com
Password:  strong, saved in a password manager
Plan:      Personal
```

AWS will verify your email and request a credit card.  
You will not be charged during this tutorial — the free tier covers everything
in the early tutorials.

---

### 1.2 Secure the root account immediately

The root account has unlimited power and **cannot** be restricted by IAM
policies. You use it exactly once — to create your IAM user — then never again.

```
1. Log into the AWS Console as root
2. Top-right menu → Security credentials
3. Multi-factor authentication → Assign MFA device
4. Choose: Authenticator app
5. Scan the QR code with Google Authenticator, Authy, or 1Password
6. Enter two consecutive codes to verify
7. Click Assign MFA
```

After enabling MFA, open the **IAM Dashboard** (search "IAM" in the Console)
and confirm you see green checkmarks for:

```
✓  MFA enabled for root account
✓  No access keys for root account
```

If a root access key exists, delete it now.

---

### 1.3 Understand IAM before clicking anything

Every action in AWS is an API call. Every API call must be signed by an
identity. IAM is the gatekeeper in front of all of them.

```
Identity types:
  User   → a human, has long-lived access keys
  Role   → assumed temporarily by services or CI/CD systems
  Group  → a collection of users sharing the same policies

Policy → a JSON document listing allowed/denied actions
         attached to a User, Group, or Role
```

Roles you will create across the tutorial series:

| Role name | Type | Created in | Used by |
|---|---|---|---|
| `cert-quiz-developer` | IAM User | Tutorial 01 | You, locally |
| `GitHubActionsDeploy` | IAM Role | Tutorial 02 | GitHub Actions via OIDC |
| `CertQuizEC2Role` | IAM Role | Tutorial 04 | EC2 instance profile |
| `BedrockAgentRole` | IAM Role | Tutorial 13 | Bedrock Agents |

---

### 1.4 Create your IAM developer user

```
AWS Console → search "IAM" → Users → Create user

Username:         cert-quiz-developer
Console access:   Enable
Custom password:  set a strong password
Require reset:    uncheck (it is just you)
```

Click **Next** → **Attach policies directly** → search and select:

```
AdministratorAccess
```

Click **Next** → **Create user**.

Now enable MFA for this user too:

```
IAM → Users → cert-quiz-developer
→ Security credentials tab
→ Multi-factor authentication → Assign MFA device
→ Authenticator app → scan → verify
```

---

### 1.5 Find and note your AWS account ID

You will need your 12-digit account ID throughout the tutorials.

```
Top-right menu in the AWS Console → your account name
→ Account ID is shown  e.g. 123456789012
```

Write it down or copy it to your password manager.

---

### 1.6 Create access keys for the CLI

```
IAM → Users → cert-quiz-developer
→ Security credentials tab
→ Access keys → Create access key
→ Use case: Command Line Interface (CLI)
→ Confirm the checkbox → Next
→ Create access key
→ Download .csv file immediately
```

> The secret access key is shown **only once**. Download the CSV before
> closing the dialog.

---

## Part 2 — Install All Tools

### 2.1 AWS CLI

```bash
# macOS
brew install awscli

# Ubuntu / Debian
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o awscliv2.zip
unzip awscliv2.zip && sudo ./aws/install

# Windows (PowerShell as Administrator)
winget install Amazon.AWSCLI

# Verify
aws --version
# aws-cli/2.x.x Python/3.x.x ...
```

---

### 2.2 Node.js

CDK is a Node.js tool even when writing CDK code in Python. Required.

```bash
# macOS
brew install node

# Ubuntu / Debian
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt-get install -y nodejs

# Windows
winget install OpenJS.NodeJS.LTS

# Verify
node --version    # v20.x.x or v22.x.x
npm --version
```

---

### 2.3 AWS CDK

```bash
npm install -g aws-cdk

# Verify
cdk --version     # 2.x.x
```

---

### 2.4 Docker Desktop

Docker Desktop includes the Docker engine and Docker Compose v2, used from
Tutorial 05 onward.

```bash
# macOS
brew install --cask docker
# Open Docker.app from Applications and let it start

# Ubuntu
sudo apt-get update
sudo apt-get install -y ca-certificates curl gnupg
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | \
  sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg
echo \
  "deb [arch=$(dpkg --print-architecture) \
  signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io \
  docker-buildx-plugin docker-compose-plugin
sudo usermod -aG docker $USER
newgrp docker

# Windows
winget install Docker.DockerDesktop
# Open Docker Desktop and let it start

# Verify both
docker --version           # Docker version 26.x.x
docker compose version     # Docker Compose version v2.x.x
```

---

### 2.5 Python 3.12

```bash
# macOS
brew install python@3.12

# Ubuntu / Debian
sudo apt install python3.12 python3.12-venv python3-pip

# Verify
python3 --version    # Python 3.12.x
```

---

### 2.6 GitHub CLI

```bash
# macOS
brew install gh

# Ubuntu
sudo apt install gh

# Windows
winget install GitHub.cli

# Verify
gh --version
```

---

### 2.7 Git

```bash
# macOS (usually pre-installed)
brew install git

# Ubuntu
sudo apt install git

# Windows
winget install Git.Git

# Configure your identity
git config --global user.name "Your Name"
git config --global user.email "your@email.com"
git config --global init.defaultBranch main

# Verify
git --version
```

---

## Part 3 — Configure AWS Credentials

### 3.1 Configure the AWS CLI

```bash
aws configure
```

Enter the four values when prompted:

```
AWS Access Key ID:      AKIA...   (from the CSV downloaded in 1.6)
AWS Secret Access Key:  ...       (from the CSV downloaded in 1.6)
Default region name:    us-east-1
Default output format:  json
```

This writes two files to your machine:

```
~/.aws/credentials    ← your access keys
~/.aws/config         ← region and output preferences
```

---

### 3.2 Verify the configuration

```bash
aws sts get-caller-identity
```

Expected output:

```json
{
    "UserId": "AIDA...",
    "Account": "123456789012",
    "Arn": "arn:aws:iam::123456789012:user/cert-quiz-developer"
}
```

If you see your account ID and user ARN, your machine can talk to AWS.

> **ARN format:** `arn:aws:SERVICE:REGION:ACCOUNT:RESOURCE-TYPE/RESOURCE-NAME`  
> Every resource in AWS has a unique ARN following this pattern.

---

### 3.3 Protect your credentials

```bash
# Create a global gitignore — these files must never enter git
cat >> ~/.gitignore_global << 'EOF'
# AWS credentials — NEVER commit
.aws/
*.pem
*.key
.env
.env.*
.env.local
EOF

git config --global core.excludesfile ~/.gitignore_global
```

---

## Part 4 — Create the GitHub Repository

### 4.1 Authenticate the GitHub CLI

```bash
gh auth login
# Choose: GitHub.com → HTTPS → Login with a web browser
# Follow the prompts in your browser
```

---

### 4.2 Create the repository

```bash
gh repo create cert-quiz-app \
  --public \
  --description "AWS AI Practitioner study app — EC2 + Docker + Bedrock" \
  --clone

cd cert-quiz-app
```

---

### 4.3 Create the complete folder structure

Run this entire block in one go:

```bash
# GitHub Actions
mkdir -p .github/workflows

# Infrastructure — AWS CDK Python
mkdir -p infra/stacks
mkdir -p infra/config

# Backend — Django
mkdir -p backend/config
mkdir -p backend/apps/catalog/migrations
mkdir -p backend/apps/catalog/services
mkdir -p backend/apps/progress/migrations
mkdir -p backend/apps/progress/services
mkdir -p backend/apps/users/migrations

# Frontend — React + TypeScript PWA
mkdir -p frontend/src/components
mkdir -p frontend/src/hooks
mkdir -p frontend/src/api
mkdir -p frontend/public

# Docker — Compose and config files
mkdir -p docker/nginx
mkdir -p docker/postgres

# Content — question bank JSON files
mkdir -p content/aws/aif-c01
mkdir -p content/linux-foundation/ckad

# Tests — BDD + TDD
mkdir -p tests/features/quiz
mkdir -p tests/features/progress
mkdir -p tests/features/ai
mkdir -p tests/features/auth
mkdir -p tests/step_defs
mkdir -p tests/unit
mkdir -p tests/integration
mkdir -p tests/contract

# Specs — architecture decision records and domain specs
mkdir -p specs/adr
mkdir -p specs/api/schemas
mkdir -p specs/domain
mkdir -p specs/ai

# Claude — prompts and evals
mkdir -p claude/prompts
mkdir -p claude/evals/data

# Tutorials — learning notes
mkdir -p tutorials

echo "✓ Folder structure created"
```

---

### 4.4 Create all placeholder files

```bash
# CDK
touch infra/app.py
touch infra/cdk.json
touch infra/requirements.txt
touch infra/config/__init__.py
touch infra/config/environment.py
touch infra/config/dev.py
touch infra/config/prod.py
touch infra/stacks/__init__.py
touch infra/stacks/oidc_stack.py
touch infra/stacks/networking_stack.py
touch infra/stacks/ec2_stack.py
touch infra/stacks/auth_stack.py
touch infra/stacks/backup_stack.py
touch infra/stacks/monitoring_stack.py

# Backend
touch backend/manage.py
touch backend/requirements.txt
touch backend/pytest.ini
touch backend/Dockerfile
touch backend/config/__init__.py
touch backend/config/settings.py
touch backend/config/urls.py
touch backend/config/wsgi.py
touch backend/apps/__init__.py
touch backend/apps/catalog/__init__.py
touch backend/apps/catalog/models.py
touch backend/apps/catalog/serializers.py
touch backend/apps/catalog/views.py
touch backend/apps/catalog/urls.py
touch backend/apps/catalog/admin.py
touch backend/apps/catalog/services/__init__.py
touch backend/apps/catalog/services/xp_calculator.py
touch backend/apps/catalog/services/rag_pipeline.py
touch backend/apps/progress/__init__.py
touch backend/apps/progress/models.py
touch backend/apps/progress/serializers.py
touch backend/apps/progress/views.py
touch backend/apps/progress/urls.py
touch backend/apps/progress/services/__init__.py
touch backend/apps/progress/services/streak_calculator.py
touch backend/apps/users/__init__.py
touch backend/apps/users/models.py
touch backend/apps/users/middleware.py

# Frontend
touch frontend/package.json
touch frontend/vite.config.ts
touch frontend/tsconfig.json
touch frontend/index.html
touch frontend/public/manifest.json

# Docker
touch docker-compose.yml
touch docker-compose.dev.yml
touch docker/nginx/nginx.conf
touch docker/nginx/nginx.dev.conf
touch docker/postgres/init.sql

# GitHub Actions
touch .github/workflows/test.yml
touch .github/workflows/deploy-dev.yml
touch .github/workflows/deploy-prod.yml

# Tests
touch tests/conftest.py
touch tests/unit/test_xp_calculator.py
touch tests/unit/test_streak_calculator.py
touch tests/features/progress/xp_calculation.feature
touch tests/features/quiz/answer_question.feature

# Specs
touch specs/adr/0001-ec2-docker-over-serverless.md
touch specs/adr/0002-aurora-serverless-v2.md
touch specs/domain/xp-and-streaks.md
touch specs/domain/quiz-engine.md
touch specs/ai/rag-quality-criteria.md
touch specs/ai/agent-study-coach.md

# Claude
touch claude/CLAUDE.md
touch claude/prompts/generate-feature-file.md
touch claude/prompts/generate-unit-tests.md
touch claude/evals/rag-retrieval-eval.py

# Root
touch README.md
touch Makefile

echo "✓ All files created"
```

---

### 4.5 Create `.gitignore`

```bash
cat > .gitignore << 'EOF'
# Python
__pycache__/
*.py[cod]
*.pyo
.venv/
venv/
*.egg-info/
dist/
build/
.pytest_cache/
.coverage
htmlcov/

# Django
*.sqlite3
media/

# CDK
infra/cdk.out/
infra/.venv/

# Frontend
frontend/node_modules/
frontend/dist/
frontend/.vite/

# Docker
.docker/

# Environment files — NEVER commit secrets
.env
.env.*
.env.local
.env.production

# AWS — NEVER commit credentials
.aws/
*.pem
*.key

# OS
.DS_Store
Thumbs.db

# IDE
.idea/
.vscode/
*.swp
*.swo

# Logs
*.log
logs/
EOF
```

---

### 4.6 Create `Makefile`

```bash
cat > Makefile << 'EOF'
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
EOF
```

---

### 4.7 Create `README.md`

```bash
cat > README.md << 'EOF'
# Cert Quiz App

A Progressive Web App for studying AWS and other certification exams.
Built as a learning project covering AWS, Docker, CDK, Bedrock, and AI engineering.

## Stack

| Layer       | Technology                              |
|-------------|-----------------------------------------|
| Frontend    | React + TypeScript + Vite (PWA)         |
| Backend     | Django + Django REST Framework          |
| Database    | PostgreSQL 16 + pgvector                |
| Cache       | Redis 7                                 |
| Proxy       | nginx                                   |
| Containers  | Docker + Docker Compose                 |
| Compute     | AWS EC2 t3.small                        |
| Auth        | Amazon Cognito                          |
| AI          | Amazon Bedrock (Claude + Titan)         |
| IaC         | AWS CDK (Python)                        |
| CI/CD       | GitHub Actions + OIDC                   |

## Quick start

```bash
make install     # install all dependencies
make docker-up   # start postgres, redis, django
make migrate     # run Django migrations
make seed        # load AIF-C01 question bank
make test        # run unit + BDD tests
```

## Environments

| Environment | Trigger               | Lifetime    | Cost           |
|-------------|-----------------------|-------------|----------------|
| dev         | Push to feature branch | ~2 hours   | ~$0.10 / cycle |
| prod        | Merge to main         | Permanent   | ~$17 / month   |

## Tutorial series

| # | Topic | Cost |
|---|-------|------|
| 01 | AWS account, tools, repository, Docker | $0 |
| 02 | CDK bootstrap, GitHub Actions OIDC | $0 |
| 03 | VPC, public subnet, security groups | $0 |
| 04 | EC2, EBS, IAM instance profile, SSM | ~$0.02/hr |
| 05 | Docker Compose — all four containers | included |
| 06 | nginx, HTTPS, certbot SSL | included |
| 07 | Cognito + Django JWT auth | $0 |
| 08 | GitHub Actions → SSM deploy pipeline | $0 |
| 09 | Backups — pg_dump to S3 + EBS snapshots | ~$0.10/mo |
| 10 | CloudWatch agent, alarms, log groups | $0 |
| 11 | pgvector + Titan Embeddings + semantic search | ~$0.02/mo |
| 12 | RAG pipeline with AWS docs | ~$0.50/mo |
| 13 | Bedrock Agent as study coach | ~$1.50/mo |
| 14 | Multi-agent cert advisor | ~$2/mo |

## Certifications covered

- AWS Certified AI Practitioner (AIF-C01)
- CKAD — Certified Kubernetes Application Developer
- HashiCorp Terraform Associate

See `specs/` for architecture decisions and domain specs.  
See `tutorials/` for step-by-step build guides.
EOF
```

---

## Part 5 — Set Up Docker Locally

### 5.1 Verify Docker is running

```bash
docker info
docker compose version    # Docker Compose version v2.x.x
```

---

### 5.2 Create `docker-compose.dev.yml`

```bash
cat > docker-compose.dev.yml << 'EOF'
services:

  postgres:
    image: pgvector/pgvector:pg16
    container_name: certquiz-postgres
    environment:
      POSTGRES_DB: certquiz
      POSTGRES_USER: certquiz
      POSTGRES_PASSWORD: certquiz_dev_pass
    ports:
      - "5432:5432"
    volumes:
      - postgres-data:/var/lib/postgresql/data
      - ./docker/postgres/init.sql:/docker-entrypoint-initdb.d/init.sql
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U certquiz -d certquiz"]
      interval: 5s
      timeout: 5s
      retries: 5
    restart: unless-stopped

  redis:
    image: redis:7-alpine
    container_name: certquiz-redis
    ports:
      - "6379:6379"
    volumes:
      - redis-data:/data
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 5s
      timeout: 3s
      retries: 5
    restart: unless-stopped

  django:
    build:
      context: ./backend
      dockerfile: Dockerfile
    container_name: certquiz-django
    command: >
      sh -c "python manage.py migrate &&
             python manage.py runserver 0.0.0.0:8000"
    environment:
      DATABASE_URL: postgres://certquiz:certquiz_dev_pass@postgres:5432/certquiz
      REDIS_URL: redis://redis:6379/0
      DJANGO_SETTINGS_MODULE: config.settings
      DJANGO_DEBUG: "true"
      SECRET_KEY: dev-secret-key-not-for-production
      ALLOWED_HOSTS: "localhost,127.0.0.1,0.0.0.0"
      AWS_REGION: us-east-1
    ports:
      - "8000:8000"
    volumes:
      - ./backend:/app
    depends_on:
      postgres:
        condition: service_healthy
      redis:
        condition: service_healthy
    restart: unless-stopped

volumes:
  postgres-data:
  redis-data:
EOF
```

---

### 5.3 Create `docker/postgres/init.sql`

```bash
cat > docker/postgres/init.sql << 'EOF'
-- Enable pgvector extension on first boot
CREATE EXTENSION IF NOT EXISTS vector;

-- Verify installation
SELECT extname, extversion FROM pg_extension WHERE extname = 'vector';
EOF
```

---

### 5.4 Create `backend/Dockerfile`

```bash
cat > backend/Dockerfile << 'EOF'
FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

WORKDIR /app

RUN apt-get update && apt-get install -y \
    build-essential \
    libpq-dev \
    curl \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

EXPOSE 8000
EOF
```

---

### 5.5 Create `backend/requirements.txt`

```bash
cat > backend/requirements.txt << 'EOF'
# Web framework
django==5.0.6
djangorestframework==3.15.2
django-cors-headers==4.4.0

# Database
psycopg2-binary==2.9.9
dj-database-url==2.2.0
pgvector==0.3.2

# Cache
django-redis==5.4.0

# Auth
python-jose[cryptography]==3.3.0

# AWS SDK
boto3==1.34.144

# Server
gunicorn==22.0.0

# Testing
pytest==8.3.2
pytest-django==4.8.1
pytest-bdd==7.3.0
pytest-cov==5.0.0
pytest-asyncio==0.23.8
factory-boy==3.3.1
EOF
```

---

### 5.6 Create `backend/config/settings.py`

```bash
cat > backend/config/settings.py << 'EOF'
import os
import dj_database_url
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent

SECRET_KEY = os.environ.get("SECRET_KEY", "dev-secret-key-change-in-prod")
DEBUG = os.environ.get("DJANGO_DEBUG", "false").lower() == "true"
ALLOWED_HOSTS = os.environ.get("ALLOWED_HOSTS", "localhost").split(",")

INSTALLED_APPS = [
    "django.contrib.admin",
    "django.contrib.auth",
    "django.contrib.contenttypes",
    "django.contrib.sessions",
    "django.contrib.messages",
    "django.contrib.staticfiles",
    "rest_framework",
    "corsheaders",
    "apps.catalog",
    "apps.progress",
    "apps.users",
]

MIDDLEWARE = [
    "corsheaders.middleware.CorsMiddleware",
    "django.middleware.security.SecurityMiddleware",
    "django.contrib.sessions.middleware.SessionMiddleware",
    "django.middleware.common.CommonMiddleware",
    "django.middleware.csrf.CsrfViewMiddleware",
    "django.contrib.auth.middleware.AuthenticationMiddleware",
    "django.contrib.messages.middleware.MessageMiddleware",
    "django.middleware.clickjacking.XFrameOptionsMiddleware",
]

ROOT_URLCONF = "config.urls"
WSGI_APPLICATION = "config.wsgi.application"

DATABASES = {
    "default": dj_database_url.config(
        default=os.environ.get(
            "DATABASE_URL",
            "postgres://certquiz:certquiz_dev_pass@localhost:5432/certquiz"
        ),
        conn_max_age=600,
    )
}

CACHES = {
    "default": {
        "BACKEND": "django_redis.cache.RedisCache",
        "LOCATION": os.environ.get("REDIS_URL", "redis://localhost:6379/0"),
        "OPTIONS": {
            "CLIENT_CLASS": "django_redis.client.DefaultClient",
        },
    }
}

STATIC_URL = "/static/"
STATIC_ROOT = BASE_DIR / "staticfiles"
DEFAULT_AUTO_FIELD = "django.db.models.BigAutoField"

CORS_ALLOWED_ORIGINS = [
    "http://localhost:5173",
    "http://localhost:3000",
]

AWS_REGION = os.environ.get("AWS_REGION", "us-east-1")
COGNITO_USER_POOL_ID = os.environ.get("COGNITO_USER_POOL_ID", "")
COGNITO_APP_CLIENT_ID = os.environ.get("COGNITO_APP_CLIENT_ID", "")

REST_FRAMEWORK = {
    "DEFAULT_PERMISSION_CLASSES": [
        "rest_framework.permissions.IsAuthenticated",
    ],
    "DEFAULT_PAGINATION_CLASS":
        "rest_framework.pagination.PageNumberPagination",
    "PAGE_SIZE": 20,
}

TEMPLATES = [{
    "BACKEND": "django.template.backends.django.DjangoTemplates",
    "DIRS": [],
    "APP_DIRS": True,
    "OPTIONS": {
        "context_processors": [
            "django.template.context_processors.debug",
            "django.template.context_processors.request",
            "django.contrib.auth.context_processors.auth",
            "django.contrib.messages.context_processors.messages",
        ],
    },
}]
EOF
```

---

### 5.7 Create `backend/config/urls.py`

```bash
cat > backend/config/urls.py << 'EOF'
from django.contrib import admin
from django.urls import path, include

urlpatterns = [
    path("admin/", admin.site.urls),
    path("api/", include("apps.catalog.urls")),
]
EOF
```

---

### 5.8 Create `backend/pytest.ini`

```bash
cat > backend/pytest.ini << 'EOF'
[pytest]
DJANGO_SETTINGS_MODULE = config.settings
python_files = test_*.py
python_classes = Test*
python_functions = test_*
addopts = -v --tb=short
bdd_features_base_dir = ../tests/features
EOF
```

---

### 5.9 Test the Docker stack

```bash
# Start all containers
make docker-up

# Wait 10 seconds for postgres to be ready, then check status
docker compose -f docker-compose.dev.yml ps
```

Expected output — all three containers should show `Up (healthy)`:

```
NAME                 IMAGE                    STATUS
certquiz-django      cert-quiz-app-django     Up (healthy)
certquiz-postgres    pgvector/pgvector:pg16   Up (healthy)
certquiz-redis       redis:7-alpine           Up (healthy)
```

Verify pgvector is active:

```bash
make db-shell
```

Inside psql:

```sql
SELECT extname, extversion FROM pg_extension WHERE extname = 'vector';
--  extname | extversion
-- ---------+------------
--  vector  | 0.7.0

\q
```

Verify Redis responds:

```bash
make redis-shell
```

Inside redis-cli:

```
127.0.0.1:6379> ping
PONG
127.0.0.1:6379> exit
```

Verify Django responds:

```bash
curl -s -o /dev/null -w "%{http_code}" http://localhost:8000/admin/
# 301 or 302
```

Stop everything cleanly:

```bash
make docker-down
```

---

## Part 6 — First Commit

### 6.1 Verify no secrets are staged

```bash
git status
# Confirm .aws/ and .env files do NOT appear in the list
```

### 6.2 Commit and push

```bash
git add .

git commit -m "chore: initial project structure, Docker local dev stack

- Full folder structure for all 14 tutorials
- docker-compose.dev.yml with postgres+pgvector, redis, django
- Django minimal settings with dj-database-url and django-redis
- backend/Dockerfile for Django + Gunicorn
- Makefile with commands for docker, testing, CDK, and database
- .gitignore protecting credentials and build artifacts
- README with stack overview and tutorial series index"

git push origin main
```

Open your repository on GitHub and confirm the full structure is visible.

---

## Part 7 — Final Verification Checklist

Run each command and confirm the expected result before moving to Tutorial 02:

```bash
# 1. AWS identity
aws sts get-caller-identity
# → shows your account ID and user ARN

# 2. CDK version
cdk --version
# → 2.x.x

# 3. Docker
docker --version && docker compose version
# → Docker version 26.x.x, Docker Compose version v2.x.x

# 4. Python
python3 --version
# → Python 3.12.x

# 5. Node
node --version
# → v20.x.x or v22.x.x

# 6. GitHub CLI
gh auth status
# → Logged in to github.com as YOUR_USERNAME

# 7. Docker stack starts clean
make docker-up && sleep 10
docker compose -f docker-compose.dev.yml ps
# → all three containers show Up (healthy)

# 8. pgvector present
docker compose -f docker-compose.dev.yml exec -T postgres \
  psql -U certquiz -d certquiz -c \
  "SELECT extname, extversion FROM pg_extension WHERE extname='vector';"
# → vector | 0.7.0

# 9. Django responds
curl -s -o /dev/null -w "%{http_code}" http://localhost:8000/admin/
# → 301 or 302

# 10. Clean shutdown
make docker-down
```

---

## Summary — What You Built

```
AWS
  ✓ Root account with MFA — never use root again
  ✓ IAM user cert-quiz-developer with MFA and AdministratorAccess
  ✓ Access keys configured in ~/.aws/credentials
  ✓ aws sts get-caller-identity returns your ARN

Tools
  ✓ AWS CLI 2.x
  ✓ Node.js 20.x  (required by CDK)
  ✓ AWS CDK 2.x
  ✓ Docker Desktop with Docker Compose v2
  ✓ Python 3.12
  ✓ GitHub CLI

Repository
  ✓ cert-quiz-app on GitHub, public
  ✓ Complete folder structure for all 14 tutorials
  ✓ .gitignore protecting credentials and build artifacts
  ✓ Makefile with 20+ development commands
  ✓ README with stack overview and tutorial index

---

## Next Tutorial

**[Tutorial 02 — CDK Bootstrap + GitHub Actions OIDC](./02-cdk-bootstrap-github-actions.md)**

You will create the CDK Python project, create the OIDC trust between GitHub
and AWS so deployments never require stored secrets, and run your first
`cdk deploy` — creating a real CloudFormation stack. No EC2 yet. Cost: ~$0.

> **Note:** If you see `cdk-hnb659fds-*` roles in your IAM console, your
> account is already bootstrapped. Skip the `cdk bootstrap` step in Tutorial 02
> and proceed directly to creating the OIDC stack.