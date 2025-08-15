#!/bin/bash

# Project setup script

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

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to check prerequisites
check_prerequisites() {
    print_status "Checking prerequisites..."
    
    # Check Node.js
    if command_exists node; then
        NODE_VERSION=$(node --version)
        print_success "Node.js found: $NODE_VERSION"
    else
        print_error "Node.js is not installed. Please install Node.js 18+ and try again."
        exit 1
    fi
    
    # Check npm
    if command_exists npm; then
        NPM_VERSION=$(npm --version)
        print_success "npm found: $NPM_VERSION"
    else
        print_error "npm is not installed. Please install npm and try again."
        exit 1
    fi
    
    # Check Docker
    if command_exists docker; then
        DOCKER_VERSION=$(docker --version)
        print_success "Docker found: $DOCKER_VERSION"
    else
        print_warning "Docker is not installed. Docker features will not be available."
        print_status "You can install Docker from: https://docs.docker.com/get-docker/"
    fi
    
    # Check Docker Compose
    if command_exists docker-compose; then
        DOCKER_COMPOSE_VERSION=$(docker-compose --version)
        print_success "Docker Compose found: $DOCKER_COMPOSE_VERSION"
    else
        print_warning "Docker Compose is not installed. Docker features will not be available."
    fi
    
    # Check Python (for backend development)
    if command_exists python3; then
        PYTHON_VERSION=$(python3 --version)
        print_success "Python found: $PYTHON_VERSION"
    elif command_exists python; then
        PYTHON_VERSION=$(python --version)
        print_success "Python found: $PYTHON_VERSION"
    else
        print_warning "Python is not installed. Backend development will require Python 3.11+."
    fi
}

# Function to setup frontend
setup_frontend() {
    print_status "Setting up frontend..."
    
    # Install dependencies
    print_status "Installing frontend dependencies..."
    npm install
    
    # Create environment file
    if [ ! -f .env.local ]; then
        print_status "Creating frontend environment file..."
        cp env.example .env.local
        print_warning "Please edit .env.local with your configuration"
    fi
    
    print_success "Frontend setup completed!"
}

# Function to setup backend
setup_backend() {
    print_status "Setting up backend..."
    
    # Create Python virtual environment
    if [ ! -d "backend/venv" ]; then
        print_status "Creating Python virtual environment..."
        cd backend
        python3 -m venv venv
        source venv/bin/activate
        
        # Install dependencies
        print_status "Installing backend dependencies..."
        pip install --upgrade pip
        pip install -r requirements.txt
        
        cd ..
        print_success "Python virtual environment created!"
    else
        print_status "Python virtual environment already exists"
    fi
    
    # Create environment file
    if [ ! -f backend/.env ]; then
        print_status "Creating backend environment file..."
        cp backend/env.example backend/.env
        print_warning "Please edit backend/.env with your configuration"
    fi
    
    print_success "Backend setup completed!"
}

# Function to setup Docker
setup_docker() {
    if ! command_exists docker || ! command_exists docker-compose; then
        print_warning "Docker or Docker Compose not found. Skipping Docker setup."
        return
    fi
    
    print_status "Setting up Docker environment..."
    
    # Create necessary directories
    mkdir -p backups
    mkdir -p backend/uploads
    
    # Make scripts executable
    chmod +x scripts/docker-dev.sh
    chmod +x scripts/docker-prod.sh
    
    print_success "Docker setup completed!"
}

# Function to create initial database migration
create_initial_migration() {
    print_status "Creating initial database migration..."
    
    if [ -d "backend/venv" ]; then
        cd backend
        source venv/bin/activate
        
        # Initialize Alembic if not already done
        if [ ! -d "alembic" ]; then
            print_status "Initializing Alembic..."
            alembic init alembic
            
            # Update alembic.ini with database URL
            sed -i 's|sqlalchemy.url = driver://user:pass@localhost/dbname|sqlalchemy.url = postgresql://postgres:postgres@localhost:5432/modernweb|g' alembic.ini
        fi
        
        cd ..
        print_success "Database migration setup completed!"
    else
        print_warning "Python virtual environment not found. Skipping migration setup."
    fi
}

# Function to show next steps
show_next_steps() {
    print_success "Setup completed successfully!"
    echo
    print_status "Next steps:"
    echo "1. Edit your environment files:"
    echo "   - .env.local (frontend configuration)"
    echo "   - backend/.env (backend configuration)"
    echo
    echo "2. Choose your development approach:"
    echo
    echo "   Option A - Docker Development (Recommended):"
    echo "   ./scripts/docker-dev.sh start"
    echo
    echo "   Option B - Local Development:"
    echo "   Terminal 1: cd backend && source venv/bin/activate && uvicorn app.main:app --reload"
    echo "   Terminal 2: npm run dev"
    echo
    echo "3. Access your application:"
    echo "   - Frontend: http://localhost:3000"
    echo "   - Backend API: http://localhost:8000"
    echo "   - API Documentation: http://localhost:8000/docs"
    echo
    echo "4. For production deployment:"
    echo "   ./scripts/docker-prod.sh start"
    echo
    print_status "Happy coding! 🚀"
}

# Main setup function
main() {
    echo "🚀 ModernWeb Project Setup"
    echo "=========================="
    echo
    
    check_prerequisites
    echo
    
    setup_frontend
    echo
    
    setup_backend
    echo
    
    setup_docker
    echo
    
    create_initial_migration
    echo
    
    show_next_steps
}

# Run main function
main
