#!/bin/bash

# Flexlink Production Monitoring Setup Script
# This script sets up comprehensive monitoring for the production environment

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
APP_DIR="/opt/flexlink"
MONITORING_DIR="/opt/monitoring"
LOG_DIR="/var/log/flexlink"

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

# Create monitoring directory
print_status "Creating monitoring directory..."
mkdir -p "$MONITORING_DIR"
mkdir -p "$LOG_DIR"
print_success "Monitoring directory created"

# Install monitoring tools
print_status "Installing monitoring tools..."
apt update
apt install -y htop iotop nethogs netdata prometheus-node-exporter

# Start and enable netdata
systemctl enable netdata
systemctl start netdata
print_success "Netdata monitoring installed and started"

# Start and enable node exporter
systemctl enable prometheus-node-exporter
systemctl start prometheus-node-exporter
print_success "Node exporter installed and started"

# Create comprehensive monitoring script
print_status "Creating comprehensive monitoring script..."
cat > /usr/local/bin/flexlink-comprehensive-monitor.sh << 'EOF'
#!/bin/bash

# Comprehensive monitoring script for Flexlink
# This script monitors all aspects of the application

LOG_FILE="/var/log/flexlink/monitoring.log"
ALERT_FILE="/var/log/flexlink/alerts.log"
DATE=$(date '+%Y-%m-%d %H:%M:%S')

# Function to log
log_message() {
    echo "[$DATE] $1" >> "$LOG_FILE"
}

log_alert() {
    echo "[$DATE] ALERT: $1" >> "$ALERT_FILE"
    echo "[$DATE] ALERT: $1" >> "$LOG_FILE"
}

# Check system resources
check_system_resources() {
    # Disk usage
    DISK_USAGE=$(df / | awk 'NR==2 {print $5}' | sed 's/%//')
    if [ $DISK_USAGE -gt 80 ]; then
        log_alert "Disk usage is ${DISK_USAGE}%"
    else
        log_message "Disk usage: ${DISK_USAGE}%"
    fi
    
    # Memory usage
    MEMORY_USAGE=$(free | awk 'NR==2{printf "%.0f", $3*100/$2}')
    if [ $MEMORY_USAGE -gt 80 ]; then
        log_alert "Memory usage is ${MEMORY_USAGE}%"
    else
        log_message "Memory usage: ${MEMORY_USAGE}%"
    fi
    
    # CPU usage
    CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1)
    if (( $(echo "$CPU_USAGE > 80" | bc -l) )); then
        log_alert "CPU usage is ${CPU_USAGE}%"
    else
        log_message "CPU usage: ${CPU_USAGE}%"
    fi
}

# Check Docker containers
check_docker_containers() {
    cd /opt/flexlink
    
    # Check if all containers are running
    RUNNING_CONTAINERS=$(docker-compose ps --services --filter "status=running" | wc -l)
    TOTAL_CONTAINERS=$(docker-compose ps --services | wc -l)
    
    if [ $RUNNING_CONTAINERS -lt $TOTAL_CONTAINERS ]; then
        log_alert "Some Docker containers are not running ($RUNNING_CONTAINERS/$TOTAL_CONTAINERS)"
        docker-compose ps >> "$LOG_FILE"
    else
        log_message "All Docker containers are running ($RUNNING_CONTAINERS/$TOTAL_CONTAINERS)"
    fi
    
    # Check container health
    for service in postgres redis backend frontend nginx; do
        if docker-compose ps $service | grep -q "unhealthy"; then
            log_alert "Container $service is unhealthy"
        fi
    done
}

# Check application health
check_application_health() {
    # Check API health
    if ! curl -f -s http://localhost:8000/health > /dev/null; then
        log_alert "API health check failed"
    else
        log_message "API health check passed"
    fi
    
    # Check database connectivity
    if ! docker-compose exec -T postgres pg_isready -U flexlink_user > /dev/null 2>&1; then
        log_alert "Database connectivity check failed"
    else
        log_message "Database connectivity check passed"
    fi
    
    # Check Redis connectivity
    if ! docker-compose exec -T redis redis-cli ping > /dev/null 2>&1; then
        log_alert "Redis connectivity check failed"
    else
        log_message "Redis connectivity check passed"
    fi
}

# Check SSL certificate
check_ssl_certificate() {
    DOMAIN="flexlink.ng"
    CERT_FILE="/etc/letsencrypt/live/$DOMAIN/fullchain.pem"
    
    if [ -f "$CERT_FILE" ]; then
        EXPIRY_DATE=$(openssl x509 -enddate -noout -in "$CERT_FILE" | cut -d= -f2)
        EXPIRY_EPOCH=$(date -d "$EXPIRY_DATE" +%s)
        CURRENT_EPOCH=$(date +%s)
        DAYS_LEFT=$(( ($EXPIRY_EPOCH - $CURRENT_EPOCH) / 86400 ))
        
        if [ $DAYS_LEFT -lt 7 ]; then
            log_alert "SSL certificate expires in $DAYS_LEFT days"
        else
            log_message "SSL certificate expires in $DAYS_LEFT days"
        fi
    else
        log_alert "SSL certificate file not found"
    fi
}

# Check application logs for errors
check_application_logs() {
    # Check for recent errors in application logs
    ERROR_COUNT=$(docker-compose logs --since="1h" | grep -i "error\|exception\|failed" | wc -l)
    
    if [ $ERROR_COUNT -gt 10 ]; then
        log_alert "High number of errors in application logs: $ERROR_COUNT"
    else
        log_message "Error count in last hour: $ERROR_COUNT"
    fi
}

# Check network connectivity
check_network_connectivity() {
    # Check external connectivity
    if ! ping -c 1 8.8.8.8 > /dev/null 2>&1; then
        log_alert "External network connectivity failed"
    else
        log_message "External network connectivity OK"
    fi
    
    # Check DNS resolution
    if ! nslookup flexlink.ng > /dev/null 2>&1; then
        log_alert "DNS resolution failed for flexlink.ng"
    else
        log_message "DNS resolution OK"
    fi
}

# Check backup status
check_backup_status() {
    BACKUP_DIR="/opt/flexlink/backups"
    if [ -d "$BACKUP_DIR" ]; then
        LATEST_BACKUP=$(find "$BACKUP_DIR" -name "*.sql" -type f -printf '%T@ %p\n' | sort -n | tail -1 | cut -d' ' -f2-)
        
        if [ -n "$LATEST_BACKUP" ]; then
            BACKUP_AGE=$(( ($(date +%s) - $(stat -c %Y "$LATEST_BACKUP")) / 3600 ))
            
            if [ $BACKUP_AGE -gt 24 ]; then
                log_alert "Latest backup is $BACKUP_AGE hours old"
            else
                log_message "Latest backup is $BACKUP_AGE hours old"
            fi
        else
            log_alert "No database backups found"
        fi
    else
        log_alert "Backup directory not found"
    fi
}

# Main monitoring function
main() {
    log_message "Starting comprehensive monitoring check"
    
    check_system_resources
    check_docker_containers
    check_application_health
    check_ssl_certificate
    check_application_logs
    check_network_connectivity
    check_backup_status
    
    log_message "Comprehensive monitoring check completed"
}

# Run monitoring
main
EOF

chmod +x /usr/local/bin/flexlink-comprehensive-monitor.sh
print_success "Comprehensive monitoring script created"

# Create alert notification script
print_status "Creating alert notification script..."
cat > /usr/local/bin/flexlink-send-alert.sh << 'EOF'
#!/bin/bash

# Alert notification script for Flexlink
# This script sends alerts via email or other notification methods

ALERT_FILE="/var/log/flexlink/alerts.log"
EMAIL="admin@flexlink.ng"  # Replace with your email

# Check if there are new alerts
if [ -f "$ALERT_FILE" ]; then
    # Get alerts from the last hour
    RECENT_ALERTS=$(grep "$(date -d '1 hour ago' '+%Y-%m-%d %H:%M')" "$ALERT_FILE" || true)
    
    if [ -n "$RECENT_ALERTS" ]; then
        # Send email alert (requires mailutils to be installed)
        if command -v mail > /dev/null 2>&1; then
            echo "$RECENT_ALERTS" | mail -s "Flexlink Alert - $(date)" "$EMAIL"
        fi
        
        # Log that alert was sent
        echo "[$(date)] Alert notification sent" >> "$ALERT_FILE"
    fi
fi
EOF

chmod +x /usr/local/bin/flexlink-send-alert.sh
print_success "Alert notification script created"

# Create log rotation for monitoring
print_status "Setting up log rotation for monitoring..."
cat > /etc/logrotate.d/flexlink-monitoring << EOF
/var/log/flexlink/*.log {
    daily
    missingok
    rotate 30
    compress
    delaycompress
    notifempty
    create 644 root root
    postrotate
        systemctl reload rsyslog > /dev/null 2>&1 || true
    endscript
}
EOF
print_success "Log rotation configured"

# Set up cron jobs for monitoring
print_status "Setting up cron jobs for monitoring..."
(crontab -l 2>/dev/null; echo "*/5 * * * * /usr/local/bin/flexlink-comprehensive-monitor.sh") | crontab -
(crontab -l 2>/dev/null; echo "*/15 * * * * /usr/local/bin/flexlink-send-alert.sh") | crontab -
print_success "Cron jobs configured"

# Create monitoring dashboard configuration
print_status "Creating monitoring dashboard configuration..."
cat > "$MONITORING_DIR/netdata.conf" << 'EOF'
[global]
    hostname = flexlink-production
    memory mode = dbengine
    page cache size = 256
    dbengine multihost disk space = 256

[web]
    bind to = 0.0.0.0:19999
    allow connections from = localhost 127.0.0.1 ::1
    allow dashboard from = localhost 127.0.0.1 ::1

[plugins]
    python = yes
    go.d = yes

[go.d]
    enabled = yes
    update every = 5
EOF
print_success "Netdata configuration created"

# Create Prometheus configuration
print_status "Creating Prometheus configuration..."
cat > "$MONITORING_DIR/prometheus.yml" << 'EOF'
global:
  scrape_interval: 15s
  evaluation_interval: 15s

rule_files:
  # - "first_rules.yml"
  # - "second_rules.yml"

scrape_configs:
  - job_name: 'prometheus'
    static_configs:
      - targets: ['localhost:9090']

  - job_name: 'node-exporter'
    static_configs:
      - targets: ['localhost:9100']

  - job_name: 'flexlink-api'
    static_configs:
      - targets: ['localhost:8000']
    metrics_path: '/metrics'
    scrape_interval: 30s
EOF
print_success "Prometheus configuration created"

# Create Grafana dashboard configuration
print_status "Creating Grafana dashboard configuration..."
mkdir -p "$MONITORING_DIR/grafana/dashboards"
cat > "$MONITORING_DIR/grafana/dashboards/flexlink-dashboard.json" << 'EOF'
{
  "dashboard": {
    "id": null,
    "title": "Flexlink Production Dashboard",
    "tags": ["flexlink", "production"],
    "timezone": "browser",
    "panels": [
      {
        "id": 1,
        "title": "System CPU Usage",
        "type": "graph",
        "targets": [
          {
            "expr": "100 - (avg by (instance) (irate(node_cpu_seconds_total{mode=\"idle\"}[5m])) * 100)",
            "legendFormat": "CPU Usage %"
          }
        ]
      },
      {
        "id": 2,
        "title": "System Memory Usage",
        "type": "graph",
        "targets": [
          {
            "expr": "(node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes) / node_memory_MemTotal_bytes * 100",
            "legendFormat": "Memory Usage %"
          }
        ]
      },
      {
        "id": 3,
        "title": "Disk Usage",
        "type": "graph",
        "targets": [
          {
            "expr": "100 - ((node_filesystem_avail_bytes{mountpoint=\"/\"} * 100) / node_filesystem_size_bytes{mountpoint=\"/\"})",
            "legendFormat": "Disk Usage %"
          }
        ]
      }
    ],
    "time": {
      "from": "now-1h",
      "to": "now"
    },
    "refresh": "30s"
  }
}
EOF
print_success "Grafana dashboard configuration created"

# Create systemd service for monitoring
print_status "Creating systemd service for monitoring..."
cat > /etc/systemd/system/flexlink-monitoring.service << 'EOF'
[Unit]
Description=Flexlink Monitoring Service
After=network.target

[Service]
Type=simple
User=root
ExecStart=/usr/local/bin/flexlink-comprehensive-monitor.sh
Restart=always
RestartSec=300

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable flexlink-monitoring
systemctl start flexlink-monitoring
print_success "Monitoring service created and started"

# Create monitoring status script
print_status "Creating monitoring status script..."
cat > /usr/local/bin/flexlink-monitoring-status.sh << 'EOF'
#!/bin/bash

# Monitoring status script for Flexlink
# This script shows the current status of all monitoring components

echo "=== Flexlink Monitoring Status ==="
echo ""

echo "1. System Resources:"
echo "   CPU Usage: $(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1)%"
echo "   Memory Usage: $(free | awk 'NR==2{printf "%.1f", $3*100/$2}')%"
echo "   Disk Usage: $(df / | awk 'NR==2 {print $5}')"
echo ""

echo "2. Docker Containers:"
cd /opt/flexlink
docker-compose ps
echo ""

echo "3. Application Health:"
if curl -f -s http://localhost:8000/health > /dev/null; then
    echo "   API: ✅ Healthy"
else
    echo "   API: ❌ Unhealthy"
fi

if docker-compose exec -T postgres pg_isready -U flexlink_user > /dev/null 2>&1; then
    echo "   Database: ✅ Healthy"
else
    echo "   Database: ❌ Unhealthy"
fi

if docker-compose exec -T redis redis-cli ping > /dev/null 2>&1; then
    echo "   Redis: ✅ Healthy"
else
    echo "   Redis: ❌ Unhealthy"
fi
echo ""

echo "4. Monitoring Services:"
if systemctl is-active --quiet netdata; then
    echo "   Netdata: ✅ Running (http://localhost:19999)"
else
    echo "   Netdata: ❌ Not running"
fi

if systemctl is-active --quiet prometheus-node-exporter; then
    echo "   Node Exporter: ✅ Running"
else
    echo "   Node Exporter: ❌ Not running"
fi

if systemctl is-active --quiet flexlink-monitoring; then
    echo "   Monitoring Service: ✅ Running"
else
    echo "   Monitoring Service: ❌ Not running"
fi
echo ""

echo "5. Recent Alerts:"
if [ -f "/var/log/flexlink/alerts.log" ]; then
    tail -5 /var/log/flexlink/alerts.log
else
    echo "   No alerts found"
fi
echo ""

echo "6. SSL Certificate:"
DOMAIN="flexlink.ng"
CERT_FILE="/etc/letsencrypt/live/$DOMAIN/fullchain.pem"
if [ -f "$CERT_FILE" ]; then
    EXPIRY_DATE=$(openssl x509 -enddate -noout -in "$CERT_FILE" | cut -d= -f2)
    echo "   Expires: $EXPIRY_DATE"
else
    echo "   ❌ Certificate not found"
fi
EOF

chmod +x /usr/local/bin/flexlink-monitoring-status.sh
print_success "Monitoring status script created"

# Install additional monitoring tools
print_status "Installing additional monitoring tools..."
apt install -y htop iotop nethogs iftop nload

# Create monitoring documentation
print_status "Creating monitoring documentation..."
cat > "$MONITORING_DIR/README.md" << 'EOF'
# Flexlink Production Monitoring

## Overview
This directory contains all monitoring configurations and scripts for the Flexlink production environment.

## Components

### 1. System Monitoring
- **Netdata**: Real-time system monitoring (http://localhost:19999)
- **Node Exporter**: Prometheus metrics exporter
- **htop/iotop/nethogs**: System resource monitoring tools

### 2. Application Monitoring
- **Health Checks**: Automated health checks every 5 minutes
- **Log Monitoring**: Application log analysis and alerting
- **Container Monitoring**: Docker container status monitoring

### 3. Alerting
- **Email Alerts**: Automatic email notifications for critical issues
- **Log-based Alerts**: Alert generation based on log analysis
- **Resource Alerts**: CPU, memory, and disk usage alerts

## Usage

### Check Monitoring Status
```bash
/usr/local/bin/flexlink-monitoring-status.sh
```

### View Recent Alerts
```bash
tail -f /var/log/flexlink/alerts.log
```

### Access Netdata Dashboard
```bash
# On the server
curl http://localhost:19999

# Or access via browser at http://your-server-ip:19999
```

### Manual Health Check
```bash
/usr/local/bin/flexlink-comprehensive-monitor.sh
```

## Configuration

### Cron Jobs
- Monitoring check: Every 5 minutes
- Alert notifications: Every 15 minutes
- SSL certificate renewal: Daily at 12:00 PM
- System backup: Daily at 3:00 AM

### Log Files
- Monitoring logs: `/var/log/flexlink/monitoring.log`
- Alert logs: `/var/log/flexlink/alerts.log`
- Application logs: Docker container logs

### Thresholds
- CPU Usage: Alert if > 80%
- Memory Usage: Alert if > 80%
- Disk Usage: Alert if > 80%
- SSL Certificate: Alert if expires in < 7 days

## Troubleshooting

### If monitoring stops working:
1. Check if the monitoring service is running:
   ```bash
   systemctl status flexlink-monitoring
   ```

2. Restart the monitoring service:
   ```bash
   systemctl restart flexlink-monitoring
   ```

3. Check logs for errors:
   ```bash
   journalctl -u flexlink-monitoring -f
   ```

### If alerts are not being sent:
1. Check if mailutils is installed:
   ```bash
   apt install mailutils
   ```

2. Configure email settings in `/usr/local/bin/flexlink-send-alert.sh`

### If Netdata is not accessible:
1. Check if Netdata is running:
   ```bash
   systemctl status netdata
   ```

2. Check firewall settings:
   ```bash
   ufw status
   ```

3. Restart Netdata:
   ```bash
   systemctl restart netdata
   ```
EOF
print_success "Monitoring documentation created"

print_success "Production monitoring setup completed!"
echo ""
echo -e "${GREEN}Monitoring Dashboard URLs:${NC}"
echo "- Netdata: http://localhost:19999"
echo "- System Status: /usr/local/bin/flexlink-monitoring-status.sh"
echo ""
echo -e "${YELLOW}Next Steps:${NC}"
echo "1. Configure email alerts in /usr/local/bin/flexlink-send-alert.sh"
echo "2. Set up external monitoring (optional): Prometheus + Grafana"
echo "3. Configure log forwarding to external service (optional)"
echo "4. Set up SMS alerts (optional)"
echo ""
echo -e "${BLUE}Monitoring is now active and will check every 5 minutes!${NC}" 