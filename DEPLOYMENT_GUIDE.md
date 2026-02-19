# Flexlink Deployment Guide

## 🚀 Production Deployment Guide

This guide covers the complete deployment process for the Flexlink Nigerian Fintech App, including backend API, frontend Flutter app, and all necessary infrastructure.

## 📋 Prerequisites

### Required Accounts & Services
- [ ] **Cloud Provider Account** (AWS, Google Cloud, or Azure)
- [ ] **Domain Name** (e.g., flexlink.ng)
- [ ] **SSL Certificate** (Let's Encrypt or paid)
- [ ] **Payment Provider Accounts**:
  - [ ] Paystack (Primary)
  - [ ] VTPass (Airtime/Data)
  - [ ] Mono (Open Banking)
  - [ ] NIBSS NPS (Instant Transfers)
- [ ] **Monitoring Services**:
  - [ ] Sentry (Error tracking)
  - [ ] New Relic (Performance monitoring)

### Required Skills
- [ ] Basic Linux server administration
- [ ] Docker containerization
- [ ] CI/CD pipeline setup
- [ ] Database management
- [ ] SSL/TLS configuration

## 🏗️ Infrastructure Setup

### 1. Server Setup (Ubuntu 20.04+)

```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install essential packages
sudo apt install -y curl wget git unzip software-properties-common apt-transport-https ca-certificates gnupg lsb-release

# Install Docker
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
echo "deb [arch=amd64 signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io

# Install Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/download/v2.20.0/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Install Nginx
sudo apt install -y nginx

# Install Certbot for SSL
sudo apt install -y certbot python3-certbot-nginx
```

### 2. Domain & DNS Configuration

```bash
# Point your domain to your server IP
# Add these DNS records:
# A     @           YOUR_SERVER_IP
# A     api         YOUR_SERVER_IP
# A     www         YOUR_SERVER_IP
# CNAME flexlink    @
```

### 3. SSL Certificate Setup

```bash
# Get SSL certificate
sudo certbot --nginx -d flexlink.ng -d www.flexlink.ng -d api.flexlink.ng

# Set up auto-renewal
sudo crontab -e
# Add this line:
# 0 12 * * * /usr/bin/certbot renew --quiet
```

## 🐳 Docker Configuration

### 1. Backend Dockerfile

Create `backend/Dockerfile`:

```dockerfile
FROM python:3.11-slim

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    gcc \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements and install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY . .

# Create non-root user
RUN useradd -m -u 1000 appuser && chown -R appuser:appuser /app
USER appuser

# Expose port
EXPOSE 8000

# Health check
HEALTHCHECK --interval=30s --timeout=30s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8000/health || exit 1

# Run application
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
```

### 2. Frontend Dockerfile

Create `frontend/Dockerfile`:

```dockerfile
FROM ubuntu:20.04

# Install Flutter dependencies
RUN apt-get update && apt-get install -y \
    curl \
    git \
    unzip \
    xz-utils \
    zip \
    libglu1-mesa \
    openjdk-11-jdk \
    && rm -rf /var/lib/apt/lists/*

# Install Flutter
RUN git clone https://github.com/flutter/flutter.git /flutter
ENV PATH="/flutter/bin:${PATH}"

# Pre-download Flutter artifacts
RUN flutter precache

# Set up workspace
WORKDIR /app
COPY . .

# Get dependencies
RUN flutter pub get

# Build for web
RUN flutter build web --release

# Install nginx for serving
RUN apt-get update && apt-get install -y nginx

# Copy nginx configuration
COPY nginx.conf /etc/nginx/sites-available/default

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
```

### 3. Docker Compose

Create `docker-compose.yml`:

```yaml
version: '3.8'

services:
  # PostgreSQL Database
  postgres:
    image: postgres:15
    environment:
      POSTGRES_DB: flexlink
      POSTGRES_USER: flexlink_user
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}
    volumes:
      - postgres_data:/var/lib/postgresql/data
    restart: unless-stopped
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U flexlink_user -d flexlink"]
      interval: 30s
      timeout: 10s
      retries: 3

  # Redis for caching
  redis:
    image: redis:7-alpine
    restart: unless-stopped
    volumes:
      - redis_data:/data
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 30s
      timeout: 10s
      retries: 3

  # Backend API
  backend:
    build: ./backend
    environment:
      - DATABASE_URL=postgresql://flexlink_user:${POSTGRES_PASSWORD}@postgres:5432/flexlink
      - REDIS_URL=redis://redis:6379
      - ENVIRONMENT=production
      - SECRET_KEY=${SECRET_KEY}
      - PAYSTACK_SECRET_KEY=${PAYSTACK_SECRET_KEY}
      - PAYSTACK_PUBLIC_KEY=${PAYSTACK_PUBLIC_KEY}
      - VTPASS_USERNAME=${VTPASS_USERNAME}
      - VTPASS_PASSWORD=${VTPASS_PASSWORD}
      - MONO_SECRET_KEY=${MONO_SECRET_KEY}
      - MONO_PUBLIC_KEY=${MONO_PUBLIC_KEY}
      - GEMINI_API_KEY=${GEMINI_API_KEY}
    depends_on:
      postgres:
        condition: service_healthy
      redis:
        condition: service_healthy
    restart: unless-stopped
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8000/health"]
      interval: 30s
      timeout: 10s
      retries: 3

  # Frontend
  frontend:
    build: ./frontend
    restart: unless-stopped
    ports:
      - "3000:80"

  # Nginx Reverse Proxy
  nginx:
    image: nginx:alpine
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf
      - ./ssl:/etc/nginx/ssl
    depends_on:
      - backend
      - frontend
    restart: unless-stopped

volumes:
  postgres_data:
  redis_data:
```

## 🔧 Environment Configuration

### 1. Production Environment File

Create `.env.production`:

```bash
# Application
ENVIRONMENT=production
DEBUG=false
SECRET_KEY=your-super-secure-secret-key-here
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=30

# Database
DATABASE_URL=postgresql://flexlink_user:your_db_password@postgres:5432/flexlink
REDIS_URL=redis://redis:6379

# Payment Providers
PAYMENT_ENVIRONMENT=live
PAYSTACK_SECRET_KEY=sk_live_your_paystack_secret_key
PAYSTACK_PUBLIC_KEY=pk_live_your_paystack_public_key
VTPASS_USERNAME=your_vtpass_username
VTPASS_PASSWORD=your_vtpass_password
MONO_SECRET_KEY=live_sk_your_mono_secret_key
MONO_PUBLIC_KEY=live_pk_your_mono_public_key

# AI
GEMINI_API_KEY=your_gemini_api_key

# Security
ALLOWED_HOSTS=flexlink.ng,www.flexlink.ng,api.flexlink.ng
CORS_ORIGINS=https://flexlink.ng,https://www.flexlink.ng

# Monitoring
SENTRY_DSN=your_sentry_dsn
NEW_RELIC_LICENSE_KEY=your_new_relic_key

# Feature Flags
USE_MOCK_BILLERS=false
ENABLE_VOICE_FEATURES=true
ENABLE_AI_FEATURES=true
```

### 2. Nginx Configuration

Create `nginx.conf`:

```nginx
events {
    worker_connections 1024;
}

http {
    upstream backend {
        server backend:8000;
    }

    upstream frontend {
        server frontend:80;
    }

    # Rate limiting
    limit_req_zone $binary_remote_addr zone=api:10m rate=10r/s;
    limit_req_zone $binary_remote_addr zone=web:10m rate=30r/s;

    # Gzip compression
    gzip on;
    gzip_vary on;
    gzip_min_length 1024;
    gzip_types text/plain text/css text/xml text/javascript application/javascript application/xml+rss application/json;

    # Security headers
    add_header X-Frame-Options DENY;
    add_header X-Content-Type-Options nosniff;
    add_header X-XSS-Protection "1; mode=block";
    add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;

    server {
        listen 80;
        server_name flexlink.ng www.flexlink.ng;
        return 301 https://$server_name$request_uri;
    }

    server {
        listen 443 ssl http2;
        server_name flexlink.ng www.flexlink.ng;

        ssl_certificate /etc/letsencrypt/live/flexlink.ng/fullchain.pem;
        ssl_certificate_key /etc/letsencrypt/live/flexlink.ng/privkey.pem;
        ssl_protocols TLSv1.2 TLSv1.3;
        ssl_ciphers ECDHE-RSA-AES256-GCM-SHA512:DHE-RSA-AES256-GCM-SHA512:ECDHE-RSA-AES256-GCM-SHA384:DHE-RSA-AES256-GCM-SHA384;
        ssl_prefer_server_ciphers off;

        # Frontend
        location / {
            limit_req zone=web burst=20 nodelay;
            proxy_pass http://frontend;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
        }
    }

    server {
        listen 443 ssl http2;
        server_name api.flexlink.ng;

        ssl_certificate /etc/letsencrypt/live/flexlink.ng/fullchain.pem;
        ssl_certificate_key /etc/letsencrypt/live/flexlink.ng/privkey.pem;
        ssl_protocols TLSv1.2 TLSv1.3;
        ssl_ciphers ECDHE-RSA-AES256-GCM-SHA512:DHE-RSA-AES256-GCM-SHA512:ECDHE-RSA-AES256-GCM-SHA384:DHE-RSA-AES256-GCM-SHA384;
        ssl_prefer_server_ciphers off;

        # API
        location / {
            limit_req zone=api burst=10 nodelay;
            proxy_pass http://backend;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
        }

        # Health check
        location /health {
            access_log off;
            proxy_pass http://backend;
        }
    }
}
```

## 🚀 Deployment Process

### 1. Initial Deployment

```bash
# Clone repository
git clone https://github.com/your-org/flexlink.git
cd flexlink

# Set up environment
cp .env.example .env.production
# Edit .env.production with your actual values

# Build and deploy
docker-compose -f docker-compose.yml --env-file .env.production up -d --build

# Check status
docker-compose ps
docker-compose logs -f
```

### 2. Database Migration

```bash
# Run database migrations
docker-compose exec backend python -m alembic upgrade head

# Create initial admin user
docker-compose exec backend python -c "
from models import User
from database import SessionLocal
from auth import get_password_hash

db = SessionLocal()
admin = User(
    email='admin@flexlink.ng',
    hashed_password=get_password_hash('AdminPassword123!'),
    is_admin=True,
    first_name='Admin',
    last_name='User'
)
db.add(admin)
db.commit()
db.close()
"
```

### 3. SSL Certificate Setup

```bash
# Get SSL certificate
sudo certbot --nginx -d flexlink.ng -d www.flexlink.ng -d api.flexlink.ng

# Test renewal
sudo certbot renew --dry-run
```

## 📊 Monitoring & Logging

### 1. Application Monitoring

```bash
# Install monitoring tools
sudo apt install -y htop iotop nethogs

# Set up log rotation
sudo tee /etc/logrotate.d/flexlink << EOF
/var/log/flexlink/*.log {
    daily
    missingok
    rotate 52
    compress
    delaycompress
    notifempty
    create 644 www-data www-data
}
EOF
```

### 2. Health Checks

```bash
# Create health check script
cat > /usr/local/bin/flexlink-health-check.sh << 'EOF'
#!/bin/bash

# Check API health
if ! curl -f https://api.flexlink.ng/health > /dev/null 2>&1; then
    echo "API health check failed"
    exit 1
fi

# Check database
if ! docker-compose exec -T postgres pg_isready -U flexlink_user > /dev/null 2>&1; then
    echo "Database health check failed"
    exit 1
fi

# Check Redis
if ! docker-compose exec -T redis redis-cli ping > /dev/null 2>&1; then
    echo "Redis health check failed"
    exit 1
fi

echo "All health checks passed"
EOF

chmod +x /usr/local/bin/flexlink-health-check.sh

# Add to crontab
echo "*/5 * * * * /usr/local/bin/flexlink-health-check.sh" | sudo crontab -
```

## 🔄 CI/CD Pipeline

### 1. GitHub Actions Workflow

Create `.github/workflows/deploy.yml`:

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
    
    - name: Set up Docker Buildx
      uses: docker/setup-buildx-action@v2
    
    - name: Login to Docker Hub
      uses: docker/login-action@v2
      with:
        username: ${{ secrets.DOCKER_USERNAME }}
        password: ${{ secrets.DOCKER_PASSWORD }}
    
    - name: Build and push Docker images
      run: |
        docker build -t flexlink/backend:${{ github.sha }} ./backend
        docker build -t flexlink/frontend:${{ github.sha }} ./frontend
        docker push flexlink/backend:${{ github.sha }}
        docker push flexlink/frontend:${{ github.sha }}
    
    - name: Deploy to server
      uses: appleboy/ssh-action@v0.1.5
      with:
        host: ${{ secrets.SERVER_HOST }}
        username: ${{ secrets.SERVER_USERNAME }}
        key: ${{ secrets.SERVER_SSH_KEY }}
        script: |
          cd /opt/flexlink
          docker-compose pull
          docker-compose up -d
          docker system prune -f
```

## 🔒 Security Hardening

### 1. Firewall Configuration

```bash
# Configure UFW firewall
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow ssh
sudo ufw allow 80
sudo ufw allow 443
sudo ufw enable
```

### 2. Security Headers

Add to nginx configuration:

```nginx
# Security headers
add_header X-Frame-Options DENY;
add_header X-Content-Type-Options nosniff;
add_header X-XSS-Protection "1; mode=block";
add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
add_header Content-Security-Policy "default-src 'self'; script-src 'self' 'unsafe-inline' 'unsafe-eval'; style-src 'self' 'unsafe-inline';";
```

### 3. Database Security

```sql
-- Create read-only user for monitoring
CREATE USER flexlink_monitor WITH PASSWORD 'monitor_password';
GRANT CONNECT ON DATABASE flexlink TO flexlink_monitor;
GRANT USAGE ON SCHEMA public TO flexlink_monitor;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO flexlink_monitor;
```

## 📱 Mobile App Deployment

### 1. Android App Store

```bash
# Build Android APK
flutter build apk --release

# Build Android App Bundle
flutter build appbundle --release

# Sign the app
jarsigner -verbose -sigalg SHA256withRSA -digestalg SHA-256 -keystore flexlink.keystore app-release.aab flexlink
```

### 2. iOS App Store

```bash
# Build iOS app
flutter build ios --release

# Archive and upload using Xcode
# Open ios/Runner.xcworkspace in Xcode
# Product > Archive > Distribute App
```

## 🧪 Testing

### 1. Run Integration Tests

```bash
# Test API endpoints
python backend/test_api_integration.py --url https://api.flexlink.ng

# Test payment flows
python backend/test_payment_flows.py

# Load testing
ab -n 1000 -c 10 https://api.flexlink.ng/health
```

### 2. Security Testing

```bash
# Run security scan
docker run --rm -v $(pwd):/app owasp/zap2docker-stable zap-baseline.py -t https://flexlink.ng

# SSL testing
curl -sSfL https://api.ssllabs.com/ssltest/analyze.html?d=flexlink.ng
```

## 📈 Performance Optimization

### 1. Database Optimization

```sql
-- Create indexes
CREATE INDEX idx_transactions_user_id ON transactions(user_id);
CREATE INDEX idx_transactions_created_at ON transactions(created_at);
CREATE INDEX idx_transactions_status ON transactions(status);

-- Analyze tables
ANALYZE transactions;
ANALYZE users;
```

### 2. Caching Strategy

```python
# Redis caching configuration
CACHE_TTL = {
    'user_profile': 3600,  # 1 hour
    'transaction_history': 300,  # 5 minutes
    'services_list': 86400,  # 24 hours
}
```

## 🚨 Incident Response

### 1. Backup Strategy

```bash
# Database backup
docker-compose exec postgres pg_dump -U flexlink_user flexlink > backup_$(date +%Y%m%d_%H%M%S).sql

# File backup
tar -czf flexlink_backup_$(date +%Y%m%d_%H%M%S).tar.gz /opt/flexlink
```

### 2. Rollback Procedure

```bash
# Rollback to previous version
docker-compose down
docker tag flexlink/backend:previous flexlink/backend:latest
docker-compose up -d
```

## 📞 Support & Maintenance

### 1. Monitoring Alerts

Set up alerts for:
- [ ] API response time > 2 seconds
- [ ] Error rate > 5%
- [ ] Database connection failures
- [ ] SSL certificate expiration
- [ ] Disk space > 80%

### 2. Regular Maintenance

```bash
# Weekly tasks
docker system prune -f
docker image prune -f
apt update && apt upgrade -y

# Monthly tasks
certbot renew
database backup
security updates
```

## ✅ Deployment Checklist

- [ ] Server provisioned and secured
- [ ] Domain configured with SSL
- [ ] Environment variables set
- [ ] Database migrated and seeded
- [ ] Docker containers running
- [ ] Health checks passing
- [ ] Monitoring configured
- [ ] Backup strategy implemented
- [ ] Security testing completed
- [ ] Performance testing completed
- [ ] Mobile apps submitted to stores
- [ ] Documentation updated
- [ ] Team trained on deployment process

## 🎯 Next Steps

1. **Go Live**: Deploy to production
2. **Monitor**: Watch for issues and performance
3. **Optimize**: Improve based on real usage data
4. **Scale**: Add more servers as needed
5. **Enhance**: Add new features based on user feedback

---

**Remember**: Always test in staging environment first, and have a rollback plan ready! 