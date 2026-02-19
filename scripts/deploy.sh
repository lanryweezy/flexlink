#!/bin/bash
set -e

# Flexlink Production Deployment Script
# This script handles the complete production deployment process

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running as root
check_root() {
    if [[ $EUID -eq 0 ]]; then
        log_error "This script should not be run as root"
        exit 1
    fi
}

# Check dependencies
check_dependencies() {
    log_info "Checking dependencies..."
    
    local deps=("docker" "docker-compose" "git" "curl" "python3")
    for dep in "${deps[@]}"; do
        if ! command -v "$dep" &> /dev/null; then
            log_error "$dep is not installed"
            exit 1
        fi
    done
    
    log_success "All dependencies are installed"
}

# Backup current deployment
backup_current_deployment() {
    log_info "Creating backup of current deployment..."
    
    local backup_dir="backups/$(date +%Y%m%d_%H%M%S)"
    mkdir -p "$backup_dir"
    
    # Backup database
    if docker-compose exec -T postgres pg_dump -U flexlink_user flexlink > "$backup_dir/database.sql"; then
        log_success "Database backup created"
    else
        log_error "Database backup failed"
        exit 1
    fi
    
    # Backup application files
    cp -r .env.production "$backup_dir/" 2>/dev/null || true
    cp -r docker-compose.yml "$backup_dir/" 2>/dev/null || true
    
    log_success "Backup created in $backup_dir"
    echo "$backup_dir" > .last_backup_path
}

# Pull latest code
pull_latest_code() {
    log_info "Pulling latest code..."
    
    # Stash any local changes
    git stash push -m "Pre-deployment stash $(date)"
    
    # Pull latest changes
    if git pull origin main; then
        log_success "Code updated successfully"
    else
        log_error "Failed to pull latest code"
        exit 1
    fi
}

# Build Docker images
build_images() {
    log_info "Building Docker images..."
    
    # Build backend image
    if docker-compose build backend; then
        log_success "Backend image built successfully"
    else
        log_error "Backend image build failed"
        exit 1
    fi
    
    # Build frontend image
    if docker-compose build frontend; then
        log_success "Frontend image built successfully"
    else
        log_error "Frontend image build failed"
        exit 1
    fi
}

# Run pre-deployment tests
run_pre_deployment_tests() {
    log_info "Running pre-deployment tests..."
    
    # Start test environment
    docker-compose -f docker-compose.test.yml up -d postgres redis
    sleep 10
    
    # Run backend tests
    if python3 backend/tests/run_tests.py; then
        log_success "Backend tests passed"
    else
        log_error "Backend tests failed"
        docker-compose -f docker-compose.test.yml down
        exit 1
    fi
    
    # Run integration tests
    if python3 scripts/production_test_runner.py; then
        log_success "Integration tests passed"
    else
        log_error "Integration tests failed"
        docker-compose -f docker-compose.test.yml down
        exit 1
    fi
    
    # Cleanup test environment
    docker-compose -f docker-compose.test.yml down
}

# Update environment configuration
update_environment() {
    log_info "Updating environment configuration..."
    
    if [[ ! -f .env.production ]]; then
        log_error ".env.production file not found"
        log_info "Please copy .env.production.example to .env.production and configure it"
        exit 1
    fi
    
    # Validate environment variables
    local required_vars=("SECRET_KEY" "DATABASE_URL" "PAYSTACK_SECRET_KEY" "MONO_SECRET_KEY" "GEMINI_API_KEY")
    for var in "${required_vars[@]}"; do
        if ! grep -q "^$var=" .env.production; then
            log_error "Missing required environment variable: $var"
            exit 1
        fi
    done
    
    log_success "Environment configuration validated"
}

# Deploy application
deploy_application() {
    log_info "Deploying application..."
    
    # Stop current containers
    docker-compose down
    
    # Start new containers
    if docker-compose -f docker-compose.production.yml up -d; then
        log_success "Application containers started"
    else
        log_error "Failed to start application containers"
        rollback_deployment
        exit 1
    fi
    
    # Wait for services to be ready
    log_info "Waiting for services to be ready..."
    sleep 30
    
    # Check if services are healthy
    local max_attempts=30
    local attempt=1
    
    while [[ $attempt -le $max_attempts ]]; do
        if curl -f http://localhost:8000/health &> /dev/null; then
            log_success "Backend service is healthy"
            break
        fi
        
        log_info "Waiting for backend service... ($attempt/$max_attempts)"
        sleep 10
        ((attempt++))
    done
    
    if [[ $attempt -gt $max_attempts ]]; then
        log_error "Backend service failed to start"
        rollback_deployment
        exit 1
    fi
}

# Run database migrations
run_migrations() {
    log_info "Running database migrations..."
    
    if docker-compose -f docker-compose.production.yml exec backend alembic upgrade head; then
        log_success "Database migrations completed"
    else
        log_error "Database migrations failed"
        rollback_deployment
        exit 1
    fi
}

# Run post-deployment tests
run_post_deployment_tests() {
    log_info "Running post-deployment tests..."
    
    # Test API endpoints
    local endpoints=("/health" "/api/v1/billers/services")
    for endpoint in "${endpoints[@]}"; do
        if curl -f "http://localhost:8000$endpoint" &> /dev/null; then
            log_success "Endpoint $endpoint is working"
        else
            log_error "Endpoint $endpoint failed"
            rollback_deployment
            exit 1
        fi
    done
    
    # Test frontend
    if curl -f http://localhost:3000 &> /dev/null; then
        log_success "Frontend is working"
    else
        log_error "Frontend failed"
        rollback_deployment
        exit 1
    fi
}

# Rollback deployment
rollback_deployment() {
    log_warning "Rolling back deployment..."
    
    if [[ -f .last_backup_path ]]; then
        local backup_path
        backup_path=$(cat .last_backup_path)
        
        # Stop current containers
        docker-compose -f docker-compose.production.yml down
        
        # Restore database
        if [[ -f "$backup_path/database.sql" ]]; then
            docker-compose up -d postgres
            sleep 10
            docker-compose exec -T postgres psql -U flexlink_user -d flexlink < "$backup_path/database.sql"
        fi
        
        # Restore configuration
        cp "$backup_path/.env.production" . 2>/dev/null || true
        cp "$backup_path/docker-compose.yml" . 2>/dev/null || true
        
        # Start previous version
        docker-compose up -d
        
        log_success "Rollback completed"
    else
        log_error "No backup found for rollback"
    fi
}

# Update monitoring and alerts
update_monitoring() {
    log_info "Updating monitoring configuration..."
    
    # Restart monitoring services
    docker-compose -f docker-compose.production.yml restart prometheus grafana
    
    log_success "Monitoring updated"
}

# Send deployment notification
send_notification() {
    log_info "Sending deployment notification..."
    
    local deployment_status="$1"
    local webhook_url="${SLACK_WEBHOOK_URL:-}"
    
    if [[ -n "$webhook_url" ]]; then
        local payload="{\"text\":\"🚀 Flexlink deployment $deployment_status at $(date)\"}"
        curl -X POST -H 'Content-type: application/json' --data "$payload" "$webhook_url" || true
    fi
    
    log_success "Notification sent"
}

# Cleanup old Docker images
cleanup_docker() {
    log_info "Cleaning up old Docker images..."
    
    # Remove dangling images
    docker image prune -f
    
    # Remove old images (keep last 3 versions)
    docker images --format "table {{.Repository}}:{{.Tag}}\t{{.CreatedAt}}" | grep flexlink | tail -n +4 | awk '{print $1}' | xargs -r docker rmi || true
    
    log_success "Docker cleanup completed"
}

# Main deployment function
main() {
    log_info "Starting Flexlink production deployment..."
    
    # Pre-deployment checks
    check_root
    check_dependencies
    update_environment
    
    # Create backup
    backup_current_deployment
    
    # Update code
    pull_latest_code
    
    # Run tests
    run_pre_deployment_tests
    
    # Build and deploy
    build_images
    deploy_application
    run_migrations
    
    # Post-deployment validation
    run_post_deployment_tests
    update_monitoring
    
    # Cleanup
    cleanup_docker
    
    # Notify success
    send_notification "SUCCESSFUL"
    
    log_success "🎉 Deployment completed successfully!"
    log_info "Application is available at:"
    log_info "  Frontend: http://localhost:3000"
    log_info "  Backend API: http://localhost:8000"
    log_info "  Health Check: http://localhost:8000/health"
}

# Error handling
trap 'log_error "Deployment failed! Check the logs above."; send_notification "FAILED"; exit 1' ERR

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --rollback)
            rollback_deployment
            exit 0
            ;;
        --skip-tests)
            SKIP_TESTS=true
            shift
            ;;
        --help)
            echo "Usage: $0 [OPTIONS]"
            echo "Options:"
            echo "  --rollback    Rollback to previous deployment"
            echo "  --skip-tests  Skip pre-deployment tests"
            echo "  --help        Show this help message"
            exit 0
            ;;
        *)
            log_error "Unknown option: $1"
            exit 1
            ;;
    esac
done

# Run main deployment
main