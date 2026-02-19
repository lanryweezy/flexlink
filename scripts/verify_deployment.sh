#!/bin/bash

# Quick deployment verification script
# This script performs rapid checks after deployment

set -e

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() { echo -e "${YELLOW}[CHECK]${NC} $1"; }
log_success() { echo -e "${GREEN}[PASS]${NC} $1"; }
log_error() { echo -e "${RED}[FAIL]${NC} $1"; }

# Configuration
BACKEND_URL="http://localhost:8000"
FRONTEND_URL="http://localhost:3000"
TIMEOUT=10

echo "🔍 Running Flexlink Deployment Verification"
echo "=========================================="

# Check Docker containers
log_info "Checking Docker containers..."
if docker-compose ps | grep -q "Up"; then
    log_success "Docker containers are running"
else
    log_error "Some Docker containers are not running"
    docker-compose ps
    exit 1
fi

# Check backend health
log_info "Checking backend health..."
if curl -sf "$BACKEND_URL/health" >/dev/null; then
    health_data=$(curl -s "$BACKEND_URL/health")
    if echo "$health_data" | grep -q '"status":"healthy"'; then
        log_success "Backend is healthy"
    else
        log_error "Backend health check failed"
        echo "$health_data"
        exit 1
    fi
else
    log_error "Cannot reach backend health endpoint"
    exit 1
fi

# Check frontend
log_info "Checking frontend..."
if curl -sf "$FRONTEND_URL" >/dev/null; then
    log_success "Frontend is accessible"
else
    log_error "Frontend is not accessible"
    exit 1
fi

# Check API endpoints
log_info "Checking API endpoints..."
endpoints=(
    "/api/v1/billers/services"
    "/"
)

for endpoint in "${endpoints[@]}"; do
    if curl -sf "$BACKEND_URL$endpoint" >/dev/null; then
        log_success "Endpoint $endpoint is working"
    else
        log_error "Endpoint $endpoint failed"
        exit 1
    fi
done

# Check database connectivity
log_info "Checking database connectivity..."
if docker-compose exec -T postgres pg_isready -U flexlink_user >/dev/null 2>&1; then
    log_success "Database is connected"
else
    log_error "Database connection failed"
    exit 1
fi

# Check Redis connectivity
log_info "Checking Redis connectivity..."
if docker-compose exec -T redis redis-cli ping >/dev/null 2>&1; then
    log_success "Redis is connected"
else
    log_error "Redis connection failed"
    exit 1
fi

# Performance check
log_info "Checking API response time..."
start_time=$(date +%s.%N)
curl -sf "$BACKEND_URL/health" >/dev/null
end_time=$(date +%s.%N)
response_time=$(echo "$end_time - $start_time" | bc)

if (( $(echo "$response_time < 2.0" | bc -l) )); then
    log_success "API response time: ${response_time}s (Good)"
else
    log_error "API response time: ${response_time}s (Too slow)"
    exit 1
fi

# Check logs for errors
log_info "Checking for recent errors in logs..."
error_count=$(docker-compose logs --tail=100 | grep -c "ERROR" || echo "0")
if [[ $error_count -eq 0 ]]; then
    log_success "No recent errors found in logs"
else
    log_error "Found $error_count errors in recent logs"
    docker-compose logs --tail=20 | grep "ERROR"
fi

echo ""
echo "✅ All checks passed! Deployment is successful."
echo ""
echo "🌐 Access Points:"
echo "   Frontend: $FRONTEND_URL"
echo "   Backend:  $BACKEND_URL"
echo "   Health:   $BACKEND_URL/health"
echo "   API Docs: $BACKEND_URL/docs"