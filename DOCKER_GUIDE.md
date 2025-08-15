# 🐳 Docker Guide for ModernWeb

This guide covers Docker setup, development, and deployment for the ModernWeb full-stack application.

## 📋 Prerequisites

- Docker Desktop (Windows/Mac) or Docker Engine (Linux)
- Docker Compose v2.0+
- Git

## 🏗️ Architecture

Our Docker setup includes:

- **Frontend**: Next.js application (Port 3000)
- **Backend**: FastAPI Python application (Port 8000)
- **Database**: PostgreSQL 15 (Port 5432)
- **Cache**: Redis 7 (Port 6379)
- **Admin**: Adminer for database management (Port 8080)

## 🚀 Quick Start

### Development Environment

1. **Clone and setup**:

   ```bash
   git clone <your-repo>
   cd modern-web-app
   ./scripts/setup.sh
   ```

2. **Start development environment**:

   ```bash
   ./scripts/docker-dev.sh start
   ```

3. **Access services**:
   - Frontend: http://localhost:3000
   - Backend API: http://localhost:8000
   - API Documentation: http://localhost:8000/docs
   - Database Admin: http://localhost:8080

### Production Environment

1. **Configure production environment**:

   ```bash
   cp env.example .env.production
   cp backend/env.example backend/.env
   # Edit files with production values
   ```

2. **Start production environment**:
   ```bash
   ./scripts/docker-prod.sh start
   ```

## 🛠️ Development Workflow

### Managing Development Environment

```bash
# Start all services
./scripts/docker-dev.sh start

# Stop all services
./scripts/docker-dev.sh stop

# Restart services
./scripts/docker-dev.sh restart

# View logs
./scripts/docker-dev.sh logs
./scripts/docker-dev.sh logs backend  # specific service

# Check status
./scripts/docker-dev.sh status

# Execute commands in containers
./scripts/docker-dev.sh exec backend bash
./scripts/docker-dev.sh exec postgres psql -U postgres -d modernweb_dev

# Clean up (removes containers, volumes, networks)
./scripts/docker-dev.sh clean
```

### Database Management

```bash
# Run migrations
./scripts/docker-dev.sh migrate

# Create new migration
./scripts/docker-dev.sh migration "Add new table"

# Access database directly
./scripts/docker-dev.sh exec postgres psql -U postgres -d modernweb_dev
```

## 🔧 Configuration

### Environment Variables

#### Frontend (.env.local)

```bash
NEXT_PUBLIC_API_URL=http://localhost:8000/api/v1
NEXT_PUBLIC_APP_ENV=development
```

#### Backend (backend/.env)

```bash
# Database
POSTGRES_SERVER=postgres
POSTGRES_USER=postgres
POSTGRES_PASSWORD=postgres
POSTGRES_DB=modernweb_dev
POSTGRES_PORT=5432

# Redis
REDIS_URL=redis://redis:6379

# Security
SECRET_KEY=dev-secret-key-not-for-production
ACCESS_TOKEN_EXPIRE_MINUTES=10080

# Environment
ENVIRONMENT=development
DEBUG=true
```

### Docker Compose Files

- `docker-compose.dev.yml`: Development environment
- `docker-compose.yml`: Production environment
- `docker-compose.override.yml`: Local overrides (optional)

## 📦 Production Deployment

### Production Setup

1. **Configure environment**:

   ```bash
   # Copy and edit production environment files
   cp env.example .env.production
   cp backend/env.example backend/.env

   # Set production values
   vim .env.production
   vim backend/.env
   ```

2. **Deploy application**:

   ```bash
   ./scripts/docker-prod.sh start
   ```

3. **Deploy updates**:
   ```bash
   ./scripts/docker-prod.sh deploy
   ```

### Production Management

```bash
# Start production environment
./scripts/docker-prod.sh start

# Deploy updates (pull, build, restart, migrate)
./scripts/docker-prod.sh deploy

# Create database backup
./scripts/docker-prod.sh backup

# Restore from backup
./scripts/docker-prod.sh restore backup_20231201_120000.sql

# View logs
./scripts/docker-prod.sh logs
./scripts/docker-prod.sh logs backend

# Execute commands
./scripts/docker-prod.sh exec backend bash
```

### SSL/HTTPS Setup (Optional)

For production with SSL, uncomment the nginx service in `docker-compose.yml`:

1. **Create SSL certificates**:

   ```bash
   mkdir -p nginx/ssl
   # Add your SSL certificates to nginx/ssl/
   ```

2. **Configure nginx**:

   ```bash
   # Create nginx configuration
   mkdir -p nginx
   cp nginx.conf.example nginx/nginx.conf
   # Edit nginx/nginx.conf with your domain
   ```

3. **Start with nginx**:
   ```bash
   docker-compose --profile production up -d
   ```

## 🔍 Troubleshooting

### Common Issues

1. **Port conflicts**:

   ```bash
   # Check what's using the ports
   netstat -tulpn | grep :3000
   netstat -tulpn | grep :8000
   netstat -tulpn | grep :5432

   # Stop conflicting services or change ports in docker-compose
   ```

2. **Permission issues**:

   ```bash
   # Fix file permissions
   sudo chown -R $USER:$USER .
   chmod +x scripts/*.sh
   ```

3. **Database connection issues**:

   ```bash
   # Check database logs
   ./scripts/docker-dev.sh logs postgres

   # Recreate database
   ./scripts/docker-dev.sh clean
   ./scripts/docker-dev.sh start
   ```

4. **Backend not starting**:

   ```bash
   # Check backend logs
   ./scripts/docker-dev.sh logs backend

   # Check Python dependencies
   ./scripts/docker-dev.sh exec backend pip list

   # Rebuild backend
   docker-compose -f docker-compose.dev.yml build --no-cache backend
   ```

### Logs and Debugging

```bash
# View all logs
docker-compose -f docker-compose.dev.yml logs -f

# View specific service logs
docker-compose -f docker-compose.dev.yml logs -f backend

# Follow logs in real-time
docker-compose -f docker-compose.dev.yml logs -f --tail=100

# Check container status
docker-compose -f docker-compose.dev.yml ps

# Inspect containers
docker inspect modernweb-backend-dev
```

## 🔄 CI/CD Integration

### GitHub Actions Example

```yaml
name: Deploy to Production

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3

      - name: Deploy to server
        run: |
          ssh ${{ secrets.SERVER_USER }}@${{ secrets.SERVER_HOST }} '
            cd /path/to/modern-web-app &&
            git pull origin main &&
            ./scripts/docker-prod.sh deploy
          '
```

### Docker Registry

```bash
# Build and tag images
docker build -t your-registry/modernweb-frontend:latest .
docker build -t your-registry/modernweb-backend:latest ./backend

# Push to registry
docker push your-registry/modernweb-frontend:latest
docker push your-registry/modernweb-backend:latest

# Update docker-compose.yml to use registry images
```

## 📊 Monitoring and Health Checks

### Health Check Endpoints

- Frontend: http://localhost:3000/api/health
- Backend: http://localhost:8000/health

### Container Health

```bash
# Check container health
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

# View health check logs
docker inspect --format='{{json .State.Health}}' modernweb-backend-dev
```

## 🔐 Security Considerations

### Production Security

1. **Environment Variables**:
   - Use strong, unique passwords
   - Generate secure JWT secret keys
   - Use environment-specific database credentials

2. **Network Security**:
   - Configure firewall rules
   - Use HTTPS in production
   - Limit database access to application containers

3. **Container Security**:
   - Run containers as non-root users
   - Keep images updated
   - Scan images for vulnerabilities

### Example Production Environment

```bash
# backend/.env (production)
SECRET_KEY=super-secure-secret-key-generated-randomly
POSTGRES_PASSWORD=very-secure-database-password
ENVIRONMENT=production
DEBUG=false
ALLOWED_ORIGINS=https://yourdomain.com,https://www.yourdomain.com
```

## 📚 Additional Resources

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [Next.js Docker Documentation](https://nextjs.org/docs/deployment#docker-image)
- [FastAPI Docker Documentation](https://fastapi.tiangolo.com/deployment/docker/)

## 🆘 Support

If you encounter issues:

1. Check the logs: `./scripts/docker-dev.sh logs`
2. Verify configuration files
3. Clean and restart: `./scripts/docker-dev.sh clean && ./scripts/docker-dev.sh start`
4. Check Docker system status: `docker system df`

---

_Happy containerizing! 🐳_
