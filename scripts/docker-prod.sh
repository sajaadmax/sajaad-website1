#!/bin/bash

# Production Docker management script

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if Docker is running
check_docker() {
    if ! docker info > /dev/null 2>&1; then
        print_error "Docker is not running. Please start Docker and try again."
        exit 1
    fi
}

# Function to start production environment
start_prod() {
    print_status "Starting production environment..."
    check_docker
    
    # Create environment files if they don't exist
    if [ ! -f .env.production ]; then
        print_warning "Production .env file not found. Creating from template..."
        cp env.example .env.production
        print_warning "Please edit .env.production with your configuration"
    fi
    
    if [ ! -f backend/.env ]; then
        print_warning "Backend .env file not found. Creating from template..."
        cp backend/env.example backend/.env
        print_warning "Please edit backend/.env with your configuration"
    fi
    
    # Build and start services
    docker-compose --env-file .env.production up -d --build
    print_success "Production environment started!"
    print_status "Services available at:"
    echo "  - Frontend: http://localhost:3000"
    echo "  - Backend API: http://localhost:8000"
    echo "  - API Docs: http://localhost:8000/docs"
}

# Function to stop production environment
stop_prod() {
    print_status "Stopping production environment..."
    docker-compose down
    print_success "Production environment stopped!"
}

# Function to restart production environment
restart_prod() {
    print_status "Restarting production environment..."
    docker-compose restart
    print_success "Production environment restarted!"
}

# Function to view logs
logs_prod() {
    service=${1:-""}
    if [ -n "$service" ]; then
        docker-compose logs -f "$service"
    else
        docker-compose logs -f
    fi
}

# Function to execute commands in containers
exec_prod() {
    service=${1:-backend}
    shift
    docker-compose exec "$service" "$@"
}

# Function to deploy updates
deploy_prod() {
    print_status "Deploying production updates..."
    
    # Pull latest changes
    print_status "Pulling latest code..."
    git pull origin main
    
    # Rebuild and restart services
    print_status "Rebuilding services..."
    docker-compose build --no-cache
    
    print_status "Restarting services..."
    docker-compose up -d
    
    # Run migrations
    print_status "Running database migrations..."
    docker-compose exec backend python -m alembic upgrade head
    
    print_success "Production deployment completed!"
}

# Function to backup database
backup_prod() {
    timestamp=$(date +"%Y%m%d_%H%M%S")
    backup_file="backup_${timestamp}.sql"
    
    print_status "Creating database backup: $backup_file"
    docker-compose exec postgres pg_dump -U postgres modernweb > "backups/$backup_file"
    print_success "Database backup created: backups/$backup_file"
}

# Function to restore database
restore_prod() {
    backup_file=${1}
    if [ -z "$backup_file" ]; then
        print_error "Please specify backup file to restore"
        exit 1
    fi
    
    if [ ! -f "backups/$backup_file" ]; then
        print_error "Backup file not found: backups/$backup_file"
        exit 1
    fi
    
    print_warning "This will replace the current database with the backup."
    read -p "Are you sure? (y/N) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        print_status "Restoring database from: $backup_file"
        docker-compose exec -T postgres psql -U postgres -d modernweb < "backups/$backup_file"
        print_success "Database restored successfully!"
    else
        print_status "Restore cancelled."
    fi
}

# Function to show status
status_prod() {
    print_status "Production environment status:"
    docker-compose ps
}

# Function to show help
show_help() {
    echo "Production Docker Management Script"
    echo
    echo "Usage: $0 [COMMAND]"
    echo
    echo "Commands:"
    echo "  start         Start the production environment"
    echo "  stop          Stop the production environment"
    echo "  restart       Restart the production environment"
    echo "  status        Show status of all services"
    echo "  logs [service] Show logs (optionally for specific service)"
    echo "  exec [service] [command] Execute command in container"
    echo "  deploy        Deploy updates (pull, build, restart, migrate)"
    echo "  backup        Create database backup"
    echo "  restore [file] Restore database from backup"
    echo "  help          Show this help message"
    echo
    echo "Examples:"
    echo "  $0 start                    # Start all services"
    echo "  $0 deploy                   # Deploy updates"
    echo "  $0 backup                   # Create database backup"
    echo "  $0 restore backup_20231201_120000.sql # Restore from backup"
}

# Create backups directory if it doesn't exist
mkdir -p backups

# Main script logic
case "${1:-help}" in
    start)
        start_prod
        ;;
    stop)
        stop_prod
        ;;
    restart)
        restart_prod
        ;;
    status)
        status_prod
        ;;
    logs)
        logs_prod "$2"
        ;;
    exec)
        exec_prod "$2" "${@:3}"
        ;;
    deploy)
        deploy_prod
        ;;
    backup)
        backup_prod
        ;;
    restore)
        restore_prod "$2"
        ;;
    help|--help|-h)
        show_help
        ;;
    *)
        print_error "Unknown command: $1"
        show_help
        exit 1
        ;;
esac
