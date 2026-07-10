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
