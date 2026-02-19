# 🚀 Flexlink Production Setup Guide

## Complete Step-by-Step Production Deployment

This guide will walk you through setting up the complete production environment for Flexlink, from server provisioning to go-live.

---

## 📋 Prerequisites Checklist

Before starting, ensure you have:

- [ ] **Cloud Server** (Ubuntu 20.04+ recommended)
- [ ] **Domain Name** (e.g., flexlink.ng)
- [ ] **Payment Provider Accounts**:
  - [ ] Paystack (Primary payment processor)
  - [ ] VTPass (Airtime/Data provider)
  - [ ] Mono (Open Banking)
- [ ] **AI API Key** (Google Gemini)
- [ ] **SSH Access** to your server
- [ ] **Basic Linux knowledge**

---

## 🖥️ Step 1: Server Provisioning

### 1.1 Create Your Server

**Option A: DigitalOcean**
```bash
# Create a droplet with these specs:
# - Ubuntu 20.04 LTS
# - 4GB RAM, 2 vCPUs
# - 80GB SSD
# - Location: Frankfurt (closest to Nigeria)
```

**Option B: AWS EC2**
```bash
# Launch instance with:
# - Ubuntu Server 20.04 LTS
# - t3.medium (2 vCPU, 4GB RAM)
# - 20GB gp3 storage
# - Security group with ports 22, 80, 443
```

**Option C: Google Cloud**
```bash
# Create VM with:
# - Ubuntu 20.04 LTS
# - e2-medium (2 vCPU, 4GB RAM)
# - 20GB standard persistent disk
```

### 1.2 Connect to Your Server

```bash
# SSH into your server
ssh root@YOUR_SERVER_IP

# Update system
apt update && apt upgrade -y
```

---

## 🔧 Step 2: Initial Server Setup

### 2.1 Run the Production Setup Script

```bash
# Download and run the setup script
curl -fsSL https://raw.githubusercontent.com/your-repo/flexlink/main/scripts/setup_production_server.sh | bash
```

**What this script does:**
- ✅ Installs Docker, Docker Compose, Nginx
- ✅ Configures firewall and security
- ✅ Sets up monitoring and logging
- ✅ Creates production environment files
- ✅ Configures SSL certificates
- ✅ Sets up automated backups

### 2.2 Verify Installation

```bash
# Check if Docker is installed
docker --version
docker-compose --version

# Check if Nginx is running
systemctl status nginx

# Check firewall status
ufw status
```

---

## 🌐 Step 3: Domain Configuration

### 3.1 Configure DNS Records

In your domain registrar's DNS settings, add these records:

```bash
# A Records
@           YOUR_SERVER_IP
www         YOUR_SERVER_IP
api         YOUR_SERVER_IP

# CNAME Records (optional)
flexlink    @
```

### 3.2 Get SSL Certificate

```bash
# Get SSL certificate for your domain
certbot --nginx -d flexlink.ng -d www.flexlink.ng -d api.flexlink.ng

# Test certificate renewal
certbot renew --dry-run
```

---

## 🔑 Step 4: API Keys Configuration

### 4.1 Get Your API Keys

**Paystack:**
1. Go to [Paystack Dashboard](https://dashboard.paystack.com)
2. Create a new app
3. Get your live secret and public keys

**VTPass:**
1. Go to [VTPass](https://vtpass.com)
2. Register and get your username/password

**Mono:**
1. Go to [Mono Dashboard](https://app.withmono.com)
2. Create a new app
3. Get your live secret and public keys

**Google Gemini:**
1. Go to [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Create a new API key

### 4.2 Update Environment Variables

```bash
# Edit the production environment file
nano /opt/flexlink/.env.production
```

Replace the placeholder values with your real API keys:

```bash
# Paystack Configuration
PAYSTACK_SECRET_KEY=sk_live_your_real_paystack_secret_key
PAYSTACK_PUBLIC_KEY=pk_live_your_real_paystack_public_key

# VTPass Configuration
VTPASS_USERNAME=your_real_vtpass_username
VTPASS_PASSWORD=your_real_vtpass_password

# Mono Configuration
MONO_SECRET_KEY=live_sk_your_real_mono_secret_key
MONO_PUBLIC_KEY=live_pk_your_real_mono_public_key

# AI Configuration
GEMINI_API_KEY=your_real_gemini_api_key
```

---

## 📦 Step 5: Application Deployment

### 5.1 Deploy Your Code

```bash
# Navigate to application directory
cd /opt/flexlink

# Clone your repository (replace with your actual repo)
git clone https://github.com/your-username/flexlink.git .

# Or upload your code via SCP/SFTP
# scp -r ./flexlink/* root@YOUR_SERVER_IP:/opt/flexlink/
```

### 5.2 Run the Deployment Script

```bash
# Make the deployment script executable
chmod +x scripts/deploy_production.sh

# Run the deployment
./scripts/deploy_production.sh
```

**What this script does:**
- ✅ Creates database backup
- ✅ Builds Docker images
- ✅ Starts all services
- ✅ Runs database migrations
- ✅ Creates admin user
- ✅ Runs health checks
- ✅ Runs integration tests

### 5.3 Verify Deployment

```bash
# Check if all containers are running
docker-compose ps

# Check application health
curl https://api.flexlink.ng/health

# Check frontend
curl https://flexlink.ng
```

---

## 📊 Step 6: Monitoring Setup

### 6.1 Run Monitoring Setup

```bash
# Run the monitoring setup script
chmod +x scripts/setup_monitoring.sh
./scripts/setup_monitoring.sh
```

### 6.2 Configure Alerts

```bash
# Edit the alert script to add your email
nano /usr/local/bin/flexlink-send-alert.sh

# Replace the email address
EMAIL="your-email@example.com"
```

### 6.3 Access Monitoring Dashboards

```bash
# Check monitoring status
/usr/local/bin/flexlink-monitoring-status.sh

# Access Netdata dashboard (if accessible)
# http://YOUR_SERVER_IP:19999
```

---

## 🧪 Step 7: Testing

### 7.1 Run Integration Tests

```bash
# Test all API endpoints
cd /opt/flexlink
python backend/test_api_integration.py --url https://api.flexlink.ng

# Test payment flows
python backend/test_payment_flows.py
```

### 7.2 Manual Testing

**Test the Frontend:**
1. Visit https://flexlink.ng
2. Test user registration
3. Test login functionality
4. Test AI chat features

**Test Payment Flows:**
1. Try buying airtime
2. Try buying data
3. Try paying electricity
4. Verify transaction confirmations

**Test API Endpoints:**
```bash
# Health check
curl https://api.flexlink.ng/health

# Get services
curl https://api.flexlink.ng/api/v1/billers/services

# Test with authentication
curl -H "Authorization: Bearer YOUR_TOKEN" https://api.flexlink.ng/api/v1/billers/transactions
```

---

## 🔒 Step 8: Security Hardening

### 8.1 Additional Security Measures

```bash
# Install fail2ban for additional protection
apt install fail2ban

# Configure fail2ban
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
EOF

systemctl enable fail2ban
systemctl restart fail2ban
```

### 8.2 Regular Security Updates

```bash
# Set up automatic security updates
apt install unattended-upgrades
dpkg-reconfigure -plow unattended-upgrades
```

---

## 📱 Step 9: Mobile App Deployment

### 9.1 Android App Store

```bash
# Build Android APK
cd /opt/flexlink/frontend
flutter build apk --release

# Build Android App Bundle
flutter build appbundle --release

# Sign the app (you'll need a keystore)
jarsigner -verbose -sigalg SHA256withRSA -digestalg SHA-256 -keystore flexlink.keystore app-release.aab flexlink
```

### 9.2 iOS App Store

```bash
# Build iOS app
flutter build ios --release

# Open in Xcode for archiving and distribution
open ios/Runner.xcworkspace
```

---

## 🚀 Step 10: Go Live Checklist

### 10.1 Pre-Launch Checklist

- [ ] **Domain DNS** points to server IP
- [ ] **SSL certificates** are valid and auto-renewing
- [ ] **All API keys** are configured and working
- [ ] **Database** is migrated and seeded
- [ ] **All services** are running and healthy
- [ ] **Monitoring** is active and alerting
- [ ] **Backups** are working
- [ ] **Security** measures are in place
- [ ] **Mobile apps** are submitted to stores
- [ ] **Integration tests** are passing

### 10.2 Launch Commands

```bash
# Final health check
/usr/local/bin/flexlink-health-check.sh

# Check monitoring status
/usr/local/bin/flexlink-monitoring-status.sh

# View recent logs
docker-compose logs --tail=50

# Test all endpoints
python backend/test_api_integration.py --url https://api.flexlink.ng
```

### 10.3 Post-Launch Monitoring

```bash
# Monitor application logs
docker-compose logs -f

# Monitor system resources
htop

# Check for alerts
tail -f /var/log/flexlink/alerts.log

# Monitor SSL certificate
certbot certificates
```

---

## 🔧 Step 11: Maintenance

### 11.1 Regular Maintenance Tasks

**Daily:**
```bash
# Check system status
/usr/local/bin/flexlink-monitoring-status.sh

# Check for alerts
tail -20 /var/log/flexlink/alerts.log
```

**Weekly:**
```bash
# Update system packages
apt update && apt upgrade -y

# Clean up Docker
docker system prune -f

# Check backup status
ls -la /opt/flexlink/backups/
```

**Monthly:**
```bash
# Review security logs
journalctl -u fail2ban

# Check SSL certificate renewal
certbot renew --dry-run

# Review monitoring thresholds
nano /usr/local/bin/flexlink-comprehensive-monitor.sh
```

### 11.2 Backup and Recovery

```bash
# Manual backup
/usr/local/bin/flexlink-backup.sh

# Restore from backup
docker-compose down
tar -xzf /opt/flexlink/backups/files_backup_YYYYMMDD_HHMMSS.tar.gz
docker-compose up -d
```

---

## 📞 Step 12: Support and Troubleshooting

### 12.1 Common Issues

**Application Not Starting:**
```bash
# Check container logs
docker-compose logs backend

# Check environment variables
docker-compose exec backend env | grep -E "(PAYSTACK|VTPASS|MONO)"

# Restart services
docker-compose restart
```

**Database Connection Issues:**
```bash
# Check database status
docker-compose exec postgres pg_isready -U flexlink_user

# Check database logs
docker-compose logs postgres

# Restart database
docker-compose restart postgres
```

**SSL Certificate Issues:**
```bash
# Check certificate status
certbot certificates

# Renew certificate
certbot renew

# Check Nginx configuration
nginx -t
```

### 12.2 Getting Help

**Logs Location:**
- Application logs: `docker-compose logs`
- System logs: `/var/log/flexlink/`
- Nginx logs: `/var/log/nginx/`
- SSL logs: `/var/log/letsencrypt/`

**Useful Commands:**
```bash
# Check all services status
systemctl status nginx docker fail2ban

# Check disk usage
df -h

# Check memory usage
free -h

# Check network connectivity
ping 8.8.8.8
```

---

## 🎉 Congratulations!

Your Flexlink production environment is now live! 

**Important URLs:**
- 🌐 **Frontend**: https://flexlink.ng
- 🔌 **API**: https://api.flexlink.ng
- 📊 **Monitoring**: http://YOUR_SERVER_IP:19999
- 📚 **Documentation**: /opt/flexlink/README.md

**Admin Access:**
- 📧 **Email**: admin@flexlink.ng
- 🔑 **Password**: AdminPassword123!

**Remember to:**
1. Change the admin password after first login
2. Set up additional monitoring (optional)
3. Configure SMS alerts (optional)
4. Set up log forwarding to external service (optional)
5. Schedule regular security audits

---

## 📞 Support

If you encounter any issues:

1. **Check the logs** first
2. **Run health checks** to identify problems
3. **Review this guide** for troubleshooting steps
4. **Contact support** with detailed error information

**Good luck with your Flexlink deployment! 🚀** 