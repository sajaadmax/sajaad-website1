#!/bin/bash

# Development Docker management script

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

# Function to start development environment
start_dev() {
    print_status "Starting development environment..."
    check_docker
    
    # Create environment file if it doesn't exist
    if [ ! -f backend/.env ]; then
        print_warning "Backend .env file not found. Creating from template..."
        cp backend/env.example backend/.env
        print_warning "Please edit backend/.env with your configuration"
    fi
    
    docker-compose -f docker-compose.dev.yml up -d
    print_success "Development environment started!"
    print_status "Services available at:"
    echo "  - Backend API: http://localhost:8000"
    echo "  - API Docs: http://localhost:8000/docs"
    echo "  - Database Admin: http://localhost:8080"
    echo "  - PostgreSQL: localhost:5432"
    echo "  - Redis: localhost:6379"
}

# Function to stop development environment
stop_dev() {
    print_status "Stopping development environment..."
    docker-compose -f docker-compose.dev.yml down
    print_success "Development environment stopped!"
}

# Function to restart development environment
restart_dev() {
    print_status "Restarting development environment..."
    docker-compose -f docker-compose.dev.yml restart
    print_success "Development environment restarted!"
}

# Function to view logs
logs_dev() {
    service=${1:-""}
    if [ -n "$service" ]; then
        docker-compose -f docker-compose.dev.yml logs -f "$service"
    else
        docker-compose -f docker-compose.dev.yml logs -f
    fi
}

# Function to execute commands in containers
exec_dev() {
    service=${1:-backend}
    shift
    docker-compose -f docker-compose.dev.yml exec "$service" "$@"
}

# Function to clean up development environment
clean_dev() {
    print_warning "This will remove all containers, volumes, and networks for the development environment."
    read -p "Are you sure? (y/N) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        print_status "Cleaning up development environment..."
        docker-compose -f docker-compose.dev.yml down -v --remove-orphans
        docker system prune -f
        print_success "Development environment cleaned up!"
    else
        print_status "Cleanup cancelled."
    fi
}

# Function to show status
status_dev() {
    print_status "Development environment status:"
    docker-compose -f docker-compose.dev.yml ps
}

# Function to run database migrations
migrate_dev() {
    print_status "Running database migrations..."
    docker-compose -f docker-compose.dev.yml exec backend python -m alembic upgrade head
    print_success "Database migrations completed!"
}

# Function to create database migration
create_migration() {
    message=${1:-"Auto migration"}
    print_status "Creating database migration: $message"
    docker-compose -f docker-compose.dev.yml exec backend python -m alembic revision --autogenerate -m "$message"
    print_success "Migration created!"
}

# Function to show help
show_help() {
    echo "Development Docker Management Script"
    echo
    echo "Usage: $0 [COMMAND]"
    echo
    echo "Commands:"
    echo "  start         Start the development environment"
    echo "  stop          Stop the development environment"
    echo "  restart       Restart the development environment"
    echo "  status        Show status of all services"
    echo "  logs [service] Show logs (optionally for specific service)"
    echo "  exec [service] [command] Execute command in container"
    echo "  clean         Remove all containers, volumes, and networks"
    echo "  migrate       Run database migrations"
    echo "  migration [message] Create new database migration"
    echo "  help          Show this help message"
    echo
    echo "Examples:"
    echo "  $0 start                    # Start all services"
    echo "  $0 logs backend             # Show backend logs"
    echo "  $0 exec backend bash        # Open bash in backend container"
    echo "  $0 migration 'Add user table' # Create migration"
}

# Main script logic
case "${1:-help}" in
    start)
        start_dev
        ;;
    stop)
        stop_dev
        ;;
    restart)
        restart_dev
        ;;
    status)
        status_dev
        ;;
    logs)
        logs_dev "$2"
        ;;
    exec)
        exec_dev "$2" "${@:3}"
        ;;
    clean)
        clean_dev
        ;;
    migrate)
        migrate_dev
        ;;
    migration)
        create_migration "$2"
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
