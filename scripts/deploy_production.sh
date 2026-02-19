#!/bin/bash

# Flexlink Production Deployment Script
# This script handles the complete deployment process

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
APP_DIR="/opt/flexlink"
BACKUP_DIR="/opt/flexlink/backups"
LOG_FILE="/opt/flexlink/logs/deployment.log"

# Function to print status
print_status() {
    echo -e "${YELLOW}[INFO]${NC} $1"
    echo "$(date): $1" >> "$LOG_FILE"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
    echo "$(date): SUCCESS - $1" >> "$LOG_FILE"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
    echo "$(date): ERROR - $1" >> "$LOG_FILE"
}

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to create backup
create_backup() {
    print_status "Creating backup before deployment..."
    
    DATE=$(date +%Y%m%d_%H%M%S)
    BACKUP_FILE="$BACKUP_DIR/backup_$DATE.tar.gz"
    
    mkdir -p "$BACKUP_DIR"
    
    # Create backup of current application
    if [ -d "$APP_DIR" ]; then
        tar -czf "$BACKUP_FILE" -C /opt flexlink --exclude='flexlink/logs' --exclude='flexlink/backups'
        print_success "Backup created: $BACKUP_FILE"
    else
        print_status "No existing application to backup"
    fi
}

# Function to check prerequisites
check_prerequisites() {
    print_status "Checking prerequisites..."
    
    # Check if Docker is installed
    if ! command_exists docker; then
        print_error "Docker is not installed"
        exit 1
    fi
    
    # Check if Docker Compose is installed
    if ! command_exists docker-compose; then
        print_error "Docker Compose is not installed"
        exit 1
    fi
    
    # Check if we're in the right directory
    if [ ! -f "docker-compose.yml" ]; then
        print_error "docker-compose.yml not found. Please run this script from the application directory"
        exit 1
    fi
    
    # Check if .env.production exists
    if [ ! -f ".env.production" ]; then
        print_error ".env.production not found. Please create it first"
        exit 1
    fi
    
    print_success "Prerequisites check passed"
}

# Function to validate environment variables
validate_env() {
    print_status "Validating environment variables..."
    
    # Check required variables
    required_vars=(
        "PAYSTACK_SECRET_KEY"
        "PAYSTACK_PUBLIC_KEY"
        "VTPASS_USERNAME"
        "VTPASS_PASSWORD"
        "MONO_SECRET_KEY"
        "MONO_PUBLIC_KEY"
        "GEMINI_API_KEY"
    )
    
    for var in "${required_vars[@]}"; do
        if ! grep -q "^${var}=" .env.production; then
            print_error "Missing required environment variable: $var"
            exit 1
        fi
        
        # Check if it's not a placeholder
        if grep -q "^${var}=.*placeholder.*" .env.production || grep -q "^${var}=.*your_.*" .env.production; then
            print_error "Please replace placeholder value for: $var"
            exit 1
        fi
    done
    
    print_success "Environment variables validated"
}

# Function to stop services
stop_services() {
    print_status "Stopping existing services..."
    
    if [ -f "docker-compose.yml" ]; then
        docker-compose down --remove-orphans || true
        print_success "Services stopped"
    fi
}

# Function to build and start services
deploy_services() {
    print_status "Building and starting services..."
    
    # Build images
    print_status "Building Docker images..."
    docker-compose build --no-cache
    
    # Start services
    print_status "Starting services..."
    docker-compose up -d
    
    # Wait for services to be ready
    print_status "Waiting for services to be ready..."
    sleep 30
    
    print_success "Services deployed"
}

# Function to run database migrations
run_migrations() {
    print_status "Running database migrations..."
    
    # Wait for database to be ready
    print_status "Waiting for database to be ready..."
    for i in {1..30}; do
        if docker-compose exec -T postgres pg_isready -U flexlink_user > /dev/null 2>&1; then
            break
        fi
        sleep 2
    done
    
    # Run migrations
    if docker-compose exec -T backend python -m alembic upgrade head; then
        print_success "Database migrations completed"
    else
        print_error "Database migrations failed"
        exit 1
    fi
}

# Function to create admin user
create_admin_user() {
    print_status "Creating admin user..."
    
    # Check if admin user already exists
    if docker-compose exec -T backend python -c "
from models import User
from database import SessionLocal
db = SessionLocal()
admin = db.query(User).filter(User.email == 'admin@flexlink.ng').first()
db.close()
exit(0 if admin else 1)
" 2>/dev/null; then
        print_status "Admin user already exists"
        return
    fi
    
    # Create admin user
    docker-compose exec -T backend python -c "
from models import User
from database import SessionLocal
from auth import get_password_hash

db = SessionLocal()
admin = User(
    email='admin@flexlink.ng',
    hashed_password=get_password_hash('AdminPassword123!'),
    is_admin=True,
    first_name='Admin',
    last_name='User',
    phone_number='08012345678'
)
db.add(admin)
db.commit()
db.close()
print('Admin user created successfully')
"
    
    print_success "Admin user created"
}

# Function to run health checks
run_health_checks() {
    print_status "Running health checks..."
    
    # Check if services are running
    if ! docker-compose ps | grep -q "Up"; then
        print_error "Some services are not running"
        docker-compose ps
        exit 1
    fi
    
    # Check API health
    if ! curl -f http://localhost:8000/health > /dev/null 2>&1; then
        print_error "API health check failed"
        exit 1
    fi
    
    # Check database
    if ! docker-compose exec -T postgres pg_isready -U flexlink_user > /dev/null 2>&1; then
        print_error "Database health check failed"
        exit 1
    fi
    
    # Check Redis
    if ! docker-compose exec -T redis redis-cli ping > /dev/null 2>&1; then
        print_error "Redis health check failed"
        exit 1
    fi
    
    print_success "All health checks passed"
}

# Function to run integration tests
run_tests() {
    print_status "Running integration tests..."
    
    # Run API tests
    if python backend/test_api_integration.py --url http://localhost:8000; then
        print_success "Integration tests passed"
    else
        print_error "Integration tests failed"
        exit 1
    fi
}

# Function to clean up old images
cleanup() {
    print_status "Cleaning up old Docker images..."
    
    # Remove unused images
    docker image prune -f
    
    # Remove old backups (keep last 5)
    if [ -d "$BACKUP_DIR" ]; then
        ls -t "$BACKUP_DIR"/backup_*.tar.gz | tail -n +6 | xargs -r rm
    fi
    
    print_success "Cleanup completed"
}

# Function to display deployment info
display_info() {
    echo ""
    echo -e "${BLUE}🚀 Deployment Information${NC}"
    echo -e "${BLUE}========================${NC}"
    echo -e "Application URL: ${GREEN}https://flexlink.ng${NC}"
    echo -e "API URL: ${GREEN}https://api.flexlink.ng${NC}"
    echo -e "Admin Email: ${GREEN}admin@flexlink.ng${NC}"
    echo -e "Admin Password: ${GREEN}AdminPassword123!${NC}"
    echo ""
    echo -e "${YELLOW}Important:${NC}"
    echo "- Change the admin password after first login"
    echo "- Monitor the application logs: docker-compose logs -f"
    echo "- Check health status: /usr/local/bin/flexlink-health-check.sh"
    echo ""
}

# Main deployment function
main() {
    echo -e "${BLUE}🚀 Flexlink Production Deployment${NC}"
    echo -e "${BLUE}================================${NC}"
    echo ""
    
    # Create log directory
    mkdir -p "$(dirname "$LOG_FILE")"
    
    # Start deployment
    print_status "Starting deployment process..."
    
    # Run deployment steps
    check_prerequisites
    validate_env
    create_backup
    stop_services
    deploy_services
    run_migrations
    create_admin_user
    run_health_checks
    run_tests
    cleanup
    
    print_success "Deployment completed successfully!"
    display_info
}

# Handle script arguments
case "${1:-}" in
    --help|-h)
        echo "Usage: $0 [OPTIONS]"
        echo ""
        echo "Options:"
        echo "  --help, -h     Show this help message"
        echo "  --backup-only  Only create backup"
        echo "  --health-check Only run health checks"
        echo ""
        echo "Examples:"
        echo "  $0              Full deployment"
        echo "  $0 --backup-only Create backup only"
        echo "  $0 --health-check Run health checks only"
        ;;
    --backup-only)
        create_backup
        ;;
    --health-check)
        run_health_checks
        ;;
    "")
        main
        ;;
    *)
        print_error "Unknown option: $1"
        echo "Use --help for usage information"
        exit 1
        ;;
esac 