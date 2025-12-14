# Docker Compose Stacks

Production-ready Docker Compose configurations for homelab services.

## n8n Workflow Automation

Self-hosted workflow automation platform with PostgreSQL backend.

### Quick Start

```bash
cd docker-compose

# Copy and configure environment
cp .env.example .env
nano .env  # Set your POSTGRES_PASSWORD

# Start the stack
docker compose -f n8n.yml up -d

# Check status
docker compose -f n8n.yml ps
```

### Access

Open in browser: `http://your-server-ip:5678`

### Backup

```bash
# Backup PostgreSQL data
docker exec n8n-postgres pg_dump -U n8n n8n > n8n_backup.sql

# Backup n8n workflows (via UI)
# Settings → Export → Download all workflows
```

### Update

```bash
docker compose -f n8n.yml pull
docker compose -f n8n.yml up -d
```
