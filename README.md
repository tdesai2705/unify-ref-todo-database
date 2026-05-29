# Database Schemas and Migrations

PostgreSQL database schemas, migrations, and seed data for the 2-tier to-do application.

## Database Schema

### Tables

#### 1. **users**
User authentication and profile information.

| Column | Type | Constraints |
|--------|------|-------------|
| id | SERIAL | PRIMARY KEY |
| username | VARCHAR(80) | UNIQUE, NOT NULL, length >= 3 |
| email | VARCHAR(120) | UNIQUE, NOT NULL, valid email format |
| password_hash | VARCHAR(255) | NOT NULL |
| created_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP |

**Indexes:**
- `idx_users_username` on username
- `idx_users_email` on email
- `idx_users_created_at` on created_at

#### 2. **todos**
Todo items with relationships to users.

| Column | Type | Constraints |
|--------|------|-------------|
| id | SERIAL | PRIMARY KEY |
| user_id | INTEGER | FK → users.id, NOT NULL, ON DELETE CASCADE |
| title | VARCHAR(200) | NOT NULL, length >= 1 |
| description | TEXT | - |
| completed | BOOLEAN | DEFAULT FALSE |
| priority | VARCHAR(20) | DEFAULT 'medium', IN ('high', 'medium', 'low') |
| category | VARCHAR(50) | - |
| due_date | TIMESTAMP | - |
| created_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP |
| updated_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP, auto-updated |

**Indexes:**
- `idx_todos_user_id` on user_id
- `idx_todos_completed` on completed
- `idx_todos_priority` on priority
- `idx_todos_category` on category
- `idx_todos_due_date` on due_date
- `idx_todos_created_at` on created_at
- `idx_todos_user_completed` on (user_id, completed)
- `idx_todos_user_priority` on (user_id, priority)

**Triggers:**
- `update_todos_updated_at`: Auto-updates `updated_at` on row update

## Quick Start

### Using Docker Compose (Recommended)

```bash
# Start PostgreSQL with initialization
docker-compose up -d

# Check logs
docker-compose logs -f

# Stop database
docker-compose down

# Stop and remove volumes (clean slate)
docker-compose down -v
```

### Manual Setup

```bash
# 1. Start PostgreSQL (if not using Docker Compose)
docker run -d \
  --name todo-postgres \
  -e POSTGRES_USER=todouser \
  -e POSTGRES_PASSWORD=todopass \
  -e POSTGRES_DB=todos \
  -p 5432:5432 \
  postgres:15-alpine

# 2. Run schema migrations
psql -h localhost -U todouser -d todos -f schemas/001_create_users.sql
psql -h localhost -U todouser -d todos -f schemas/002_create_todos.sql

# 3. Load seed data (optional)
psql -h localhost -U todouser -d todos -f seed_data/sample_data.sql
```

## Project Structure

```
database/
├── schemas/
│   ├── 001_create_users.sql      # Users table schema
│   └── 002_create_todos.sql      # Todos table schema
├── migrations/
│   └── init_db.sh                # Database initialization script
├── seed_data/
│   └── sample_data.sql           # Sample test data
├── docker-compose.yml            # Docker Compose configuration
├── .env.example                  # Environment variables template
└── README.md                     # This file
```

## Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `POSTGRES_USER` | Database user | `todouser` |
| `POSTGRES_PASSWORD` | Database password | `todopass` |
| `POSTGRES_DB` | Database name | `todos` |
| `LOAD_SEED_DATA` | Load sample data | `true` |

## Connection String

```
postgresql://todouser:todopass@localhost:5432/todos
```

For Kubernetes:
```
postgresql://todouser:todopass@postgres-service:5432/todos
```

## Sample Data

The seed data includes:
- **3 test users**: testuser, admin, demo
- **16 sample todos**: Various priorities, categories, and completion states

**Default password for all users**: `password123` (hashed)

## Database Migrations

For production deployments, consider using Flask-Migrate (Alembic):

```bash
# In backend repository
flask db init
flask db migrate -m "Initial migration"
flask db upgrade
```

## Kubernetes Deployment

For Kubernetes, use StatefulSet with PersistentVolume:

```yaml
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: postgres
spec:
  serviceName: postgres-service
  replicas: 1
  template:
    spec:
      containers:
      - name: postgres
        image: postgres:15-alpine
        volumeMounts:
        - name: postgres-storage
          mountPath: /var/lib/postgresql/data
  volumeClaimTemplates:
  - metadata:
      name: postgres-storage
    spec:
      accessModes: ["ReadWriteOnce"]
      resources:
        requests:
          storage: 10Gi
```

See `infrastructure` repository for complete Kubernetes manifests.

## Backup and Restore

### Backup
```bash
pg_dump -h localhost -U todouser todos > backup.sql
```

### Restore
```bash
psql -h localhost -U todouser todos < backup.sql
```

## Troubleshooting

### Connection refused
```bash
# Check if PostgreSQL is running
docker ps | grep postgres

# Check logs
docker logs todo-postgres
```

### Permission denied
```bash
# Ensure user has correct permissions
psql -h localhost -U todouser -d todos -c "GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO todouser;"
```

## CloudBees Unify Integration

This database integrates with:
- ✅ Backend REST API (SQLAlchemy ORM)
- ✅ Kubernetes deployment (StatefulSet + PVC)
- ✅ Multi-environment setup (Dev, QA, Prod databases)

Part of CloudBees Unify Reference Architecture project.

**Team**: Tejas Desai (2-tier), Dinesh Narlakanti (3-tier), Anudeep Nalla (Infrastructure)
**Lead**: Xhesi Galanxhi
