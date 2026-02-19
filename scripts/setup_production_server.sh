#!/bin/bash

# Flexlink Production Server Setup Script
# This script sets up a complete production environment for Flexlink

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
DOMAIN="flexlink.ng"
API_DOMAIN="api.flexlink.ng"
SERVER_IP=$(curl -s ifconfig.me)
DB_PASSWORD=$(openssl rand -base64 32)
SECRET_KEY=$(openssl rand -base64 64)

echo -e "${BLUE}🚀 Flexlink Production Server Setup${NC}"
echo -e "${BLUE}=====================================${NC}"
echo -e "Domain: ${GREEN}$DOMAIN${NC}"
echo -e "API Domain: ${GREEN}$API_DOMAIN${NC}"
echo -e "Server IP: ${GREEN}$SERVER_IP${NC}"
echo ""

# Function to print status
print_status() {
    echo -e "${YELLOW}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Update system
print_status "Updating system packages..."
apt update && apt upgrade -y
print_success "System updated"

# Install essential packages
print_status "Installing essential packages..."
apt install -y curl wget git unzip software-properties-common \
    apt-transport-https ca-certificates gnupg lsb-release \
    htop iotop nethogs fail2ban ufw
print_success "Essential packages installed"

# Install Docker
print_status "Installing Docker..."
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
echo "deb [arch=amd64 signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null
apt update
apt install -y docker-ce docker-ce-cli containerd.io
print_success "Docker installed"

# Install Docker Compose
print_status "Installing Docker Compose..."
curl -L "https://github.com/docker/compose/releases/download/v2.20.0/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose
print_success "Docker Compose installed"

# Install Nginx
print_status "Installing Nginx..."
apt install -y nginx
print_success "Nginx installed"

# Install Certbot
print_status "Installing Certbot..."
apt install -y certbot python3-certbot-nginx
print_success "Certbot installed"

# Configure firewall
print_status "Configuring firewall..."
ufw default deny incoming
ufw default allow outgoing
ufw allow ssh
ufw allow 80
ufw allow 443
ufw --force enable
print_success "Firewall configured"

# Configure fail2ban
print_status "Configuring fail2ban..."
cat > /etc/fail2ban/jail.local << EOF
[DEFAULT]
bantime = 3600
findtime = 600
maxretry = 3

[sshd]
enabled = true
port = ssh
filter = sshd
logpath = /var/log/auth.log
maxretry = 3

[nginx-http-auth]
enabled = true
filter = nginx-http-auth
port = http,https
logpath = /var/log/nginx/error.log
maxretry = 3
EOF

systemctl enable fail2ban
systemctl restart fail2ban
print_success "Fail2ban configured"

# Create application directory
print_status "Creating application directory..."
mkdir -p /opt/flexlink
cd /opt/flexlink
print_success "Application directory created"

# Create production environment file
print_status "Creating production environment file..."
cat > .env.production << EOF
# Application Configuration
ENVIRONMENT=production
DEBUG=false
SECRET_KEY=$SECRET_KEY
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=30

# Database Configuration
DATABASE_URL=postgresql://flexlink_user:$DB_PASSWORD@postgres:5432/flexlink
REDIS_URL=redis://redis:6379

# Payment Provider Configuration
PAYMENT_ENVIRONMENT=live

# Paystack Configuration (REPLACE WITH REAL KEYS)
PAYSTACK_SECRET_KEY=sk_live_your_paystack_secret_key_here
PAYSTACK_PUBLIC_KEY=pk_live_your_paystack_public_key_here

# VTPass Configuration (REPLACE WITH REAL KEYS)
VTPASS_USERNAME=your_vtpass_username_here
VTPASS_PASSWORD=your_vtpass_password_here

# Mono Configuration (REPLACE WITH REAL KEYS)
MONO_SECRET_KEY=live_sk_your_mono_secret_key_here
MONO_PUBLIC_KEY=live_pk_your_mono_public_key_here

# AI Configuration (REPLACE WITH REAL KEY)
GEMINI_API_KEY=your_gemini_api_key_here

# Security Configuration
ALLOWED_HOSTS=$DOMAIN,www.$DOMAIN,$API_DOMAIN
CORS_ORIGINS=https://$DOMAIN,https://www.$DOMAIN

# Feature Flags
USE_MOCK_BILLERS=false
ENABLE_VOICE_FEATURES=true
ENABLE_AI_FEATURES=true

# Nigerian Context
DEFAULT_CURRENCY=NGN
DEFAULT_COUNTRY=NG
TIMEZONE=Africa/Lagos
EOF
print_success "Production environment file created"

# Create Docker Compose file
print_status "Creating Docker Compose configuration..."
cat > docker-compose.yml << 'EOF'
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
    networks:
      - flexlink_network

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
    networks:
      - flexlink_network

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
      - ALLOWED_HOSTS=${ALLOWED_HOSTS}
      - CORS_ORIGINS=${CORS_ORIGINS}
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
    networks:
      - flexlink_network

  # Frontend
  frontend:
    build: ./frontend
    restart: unless-stopped
    networks:
      - flexlink_network

  # Nginx Reverse Proxy
  nginx:
    image: nginx:alpine
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf
      - /etc/letsencrypt:/etc/letsencrypt:ro
    depends_on:
      - backend
      - frontend
    restart: unless-stopped
    networks:
      - flexlink_network

volumes:
  postgres_data:
  redis_data:

networks:
  flexlink_network:
    driver: bridge
EOF
print_success "Docker Compose configuration created"

# Create Nginx configuration
print_status "Creating Nginx configuration..."
cat > nginx.conf << EOF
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
    limit_req_zone \$binary_remote_addr zone=api:10m rate=10r/s;
    limit_req_zone \$binary_remote_addr zone=web:10m rate=30r/s;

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
        server_name $DOMAIN www.$DOMAIN;
        return 301 https://\$server_name\$request_uri;
    }

    server {
        listen 443 ssl http2;
        server_name $DOMAIN www.$DOMAIN;

        ssl_certificate /etc/letsencrypt/live/$DOMAIN/fullchain.pem;
        ssl_certificate_key /etc/letsencrypt/live/$DOMAIN/privkey.pem;
        ssl_protocols TLSv1.2 TLSv1.3;
        ssl_ciphers ECDHE-RSA-AES256-GCM-SHA512:DHE-RSA-AES256-GCM-SHA512:ECDHE-RSA-AES256-GCM-SHA384:DHE-RSA-AES256-GCM-SHA384;
        ssl_prefer_server_ciphers off;

        # Frontend
        location / {
            limit_req zone=web burst=20 nodelay;
            proxy_pass http://frontend;
            proxy_set_header Host \$host;
            proxy_set_header X-Real-IP \$remote_addr;
            proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto \$scheme;
        }
    }

    server {
        listen 443 ssl http2;
        server_name $API_DOMAIN;

        ssl_certificate /etc/letsencrypt/live/$DOMAIN/fullchain.pem;
        ssl_certificate_key /etc/letsencrypt/live/$DOMAIN/privkey.pem;
        ssl_protocols TLSv1.2 TLSv1.3;
        ssl_ciphers ECDHE-RSA-AES256-GCM-SHA512:DHE-RSA-AES256-GCM-SHA512:ECDHE-RSA-AES256-GCM-SHA384:DHE-RSA-AES256-GCM-SHA384;
        ssl_prefer_server_ciphers off;

        # API
        location / {
            limit_req zone=api burst=10 nodelay;
            proxy_pass http://backend;
            proxy_set_header Host \$host;
            proxy_set_header X-Real-IP \$remote_addr;
            proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto \$scheme;
        }

        # Health check
        location /health {
            access_log off;
            proxy_pass http://backend;
        }
    }
}
EOF
print_success "Nginx configuration created"

# Create health check script
print_status "Creating health check script..."
cat > /usr/local/bin/flexlink-health-check.sh << 'EOF'
#!/bin/bash

# Check API health
if ! curl -f https://api.flexlink.ng/health > /dev/null 2>&1; then
    echo "API health check failed"
    exit 1
fi

# Check database
if ! docker-compose -f /opt/flexlink/docker-compose.yml exec -T postgres pg_isready -U flexlink_user > /dev/null 2>&1; then
    echo "Database health check failed"
    exit 1
fi

# Check Redis
if ! docker-compose -f /opt/flexlink/docker-compose.yml exec -T redis redis-cli ping > /dev/null 2>&1; then
    echo "Redis health check failed"
    exit 1
fi

echo "All health checks passed"
EOF

chmod +x /usr/local/bin/flexlink-health-check.sh
print_success "Health check script created"

# Set up log rotation
print_status "Setting up log rotation..."
cat > /etc/logrotate.d/flexlink << EOF
/opt/flexlink/logs/*.log {
    daily
    missingok
    rotate 52
    compress
    delaycompress
    notifempty
    create 644 www-data www-data
}
EOF
print_success "Log rotation configured"

# Create monitoring script
print_status "Creating monitoring script..."
cat > /usr/local/bin/flexlink-monitor.sh << 'EOF'
#!/bin/bash

# Check disk usage
DISK_USAGE=$(df / | awk 'NR==2 {print $5}' | sed 's/%//')
if [ $DISK_USAGE -gt 80 ]; then
    echo "WARNING: Disk usage is ${DISK_USAGE}%"
fi

# Check memory usage
MEMORY_USAGE=$(free | awk 'NR==2{printf "%.0f", $3*100/$2}')
if [ $MEMORY_USAGE -gt 80 ]; then
    echo "WARNING: Memory usage is ${MEMORY_USAGE}%"
fi

# Check Docker containers
if ! docker-compose -f /opt/flexlink/docker-compose.yml ps | grep -q "Up"; then
    echo "ERROR: Some Docker containers are not running"
    exit 1
fi

echo "System monitoring completed successfully"
EOF

chmod +x /usr/local/bin/flexlink-monitor.sh
print_success "Monitoring script created"

# Set up cron jobs
print_status "Setting up cron jobs..."
(crontab -l 2>/dev/null; echo "*/5 * * * * /usr/local/bin/flexlink-health-check.sh") | crontab -
(crontab -l 2>/dev/null; echo "0 12 * * * /usr/bin/certbot renew --quiet") | crontab -
(crontab -l 2>/dev/null; echo "0 2 * * * /usr/local/bin/flexlink-monitor.sh") | crontab -
print_success "Cron jobs configured"

# Create backup script
print_status "Creating backup script..."
cat > /usr/local/bin/flexlink-backup.sh << 'EOF'
#!/bin/bash

BACKUP_DIR="/opt/flexlink/backups"
DATE=$(date +%Y%m%d_%H%M%S)

mkdir -p $BACKUP_DIR

# Database backup
docker-compose -f /opt/flexlink/docker-compose.yml exec -T postgres pg_dump -U flexlink_user flexlink > $BACKUP_DIR/db_backup_$DATE.sql

# File backup
tar -czf $BACKUP_DIR/files_backup_$DATE.tar.gz /opt/flexlink

# Keep only last 7 days of backups
find $BACKUP_DIR -name "*.sql" -mtime +7 -delete
find $BACKUP_DIR -name "*.tar.gz" -mtime +7 -delete

echo "Backup completed: $DATE"
EOF

chmod +x /usr/local/bin/flexlink-backup.sh
print_success "Backup script created"

# Add daily backup to cron
(crontab -l 2>/dev/null; echo "0 3 * * * /usr/local/bin/flexlink-backup.sh") | crontab -

print_success "Production server setup completed!"
echo ""
echo -e "${GREEN}Next steps:${NC}"
echo "1. Update .env.production with your real API keys"
echo "2. Point your domain DNS to this server IP: $SERVER_IP"
echo "3. Get SSL certificate: certbot --nginx -d $DOMAIN -d www.$DOMAIN -d $API_DOMAIN"
echo "4. Deploy your application code to /opt/flexlink"
echo "5. Run: docker-compose up -d --build"
echo ""
echo -e "${YELLOW}Important:${NC} Remember to replace placeholder API keys in .env.production with real ones!" 