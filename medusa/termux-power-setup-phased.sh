    5)
        echo "⚙️  PHASE 5: Automation, Tooling & Finalization"
        echo "=============================================="
        cd "$PROJECT_DIR"
        
        print_status "Initializing database..."
        $PREFIX/bin/start-postgres
        sleep 3
        createdb medusa_db || echo "Database might already exist."
        cd backend
        yarn db:migrate
        yarn db:seed
        cd ..
        
        print_status "Configuring PM2 for persistent services..."
        cat > ecosystem.config.js << 'EOF'
module.exports = {
  apps: [
    { name: 'medusa-backend', script: 'yarn', args: 'start', cwd: './backend', instances: 1, autorestart: true, watch: false, max_memory_restart: '750M', env: { NODE_ENV: 'development', PORT: 9000 } },
    { name: 'nextjs-frontend', script: 'npm', args: 'run dev', cwd: './frontend', instances: 1, autorestart: true, watch: false, max_memory_restart: '500M' },
    { name: 'medusa-admin', script: 'npm', args: 'run dev', cwd: './admin', instances: 1, autorestart: true, watch: false, max_memory_restart: '500M' },
  ],
};
EOF
        
        # --- START OF ADVANCED ADDITIONS ---

        print_status "Applying advanced performance configurations..."
        # Configure PostgreSQL for high-concurrency (overwrites previous settings)
        cat > "$PREFIX/var/lib/postgresql/postgresql.conf" << 'EOF'
# Performance tuning for mobile e-commerce
shared_buffers = 128MB
effective_cache_size = 512MB
maintenance_work_mem = 64MB
checkpoint_completion_target = 0.9
wal_buffers = 16MB
default_statistics_target = 100
random_page_cost = 1.1
effective_io_concurrency = 200
work_mem = 4MB
min_wal_size = 1GB
max_wal_size = 4GB
max_connections = 100
EOF
        # Restart PostgreSQL with new config
        pg_ctl -D "$PREFIX/var/lib/postgresql" restart

        # Configure Redis for memory efficiency (overwrites previous settings)
        cat > "$PREFIX/etc/redis.conf" << 'EOF'
# Mobile-optimized Redis config
maxmemory 256mb
maxmemory-policy allkeys-lru
save 900 1
save 300 10
save 60 10000
tcp-keepalive 300
timeout 0
daemonize yes
dir /data/data/com.termux/files/usr/var/lib/redis
EOF

        print_status "Installing mobile-specific development tools..."
        pkg install -y termux-api

        print_status "Creating utility and monitoring scripts..."
        # Device Monitor
        cat > ~/dev-monitor << 'EOF'
#!/data/data/com.termux/files/usr/bin/bash
echo "📊 System Resource Monitor"
echo "=========================="
echo "CPU Usage: $(top -n 1 | grep CPU | awk '{print $2}')"
echo "Memory: $(free -h | grep Mem | awk '{print $3"/"$2}')"
echo "Storage: $(df -h | grep '/data' | awk '{print $3"/"$2" ("$5")"}')"
echo "=========================="
echo "Services Status:"
pm2 status
echo "=========================="
echo "Database Connections:"
psql medusa_db -c "SELECT count(*) FROM pg_stat_activity;" -t | xargs
EOF
        chmod +x ~/dev-monitor

        # Build Notifier
        cat > ~/notify-build << 'EOF'
#!/data/data/com.termux/files/usr/bin/bash
termux-vibrate -d 500
termux-notification --title "Process Complete" --content "Your task has finished!" --sound
EOF
        chmod +x ~/notify-build

        # Product Importer
        cat > ~/import-products << 'EOF'
#!/data/data/com.termux/files/usr/bin/bash
echo "🛍️  Product Import Tool"
echo "Usage: ./import-products <csv-file>"
if [ -z "$1" ]; then
    echo "Error: Please provide a CSV file path"
    exit 1
fi
cd ~/projects/techslack-store/backend
medusa import --path "$1" --type products
echo "✅ Product import completed"
~/notify-build
EOF
        chmod +x ~/import-products

        # Database Backup
        cat > ~/backup-db << 'EOF'
#!/data/data/com.termux/files/usr/bin/bash
BACKUP_DIR="$HOME/backups"
mkdir -p "$BACKUP_DIR"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
pg_dump medusa_db > "$BACKUP_DIR/medusa_backup_$TIMESTAMP.sql"
echo "✅ Database backed up to $BACKUP_DIR/medusa_backup_$TIMESTAMP.sql"
EOF
        chmod +x ~/backup-db

        # Security Auditor
        cat > ~/security-audit << 'EOF'
#!/data/data/com.termux/files/usr/bin/bash
echo "🔒 Security Audit Report"
echo "======================="
echo "Checking for default secrets..."
if grep -r "supersecret\|CHANGE_THIS" ~/projects/techslack-store/; then
    echo "⚠️  WARNING: Default secrets found! Update your .env files."
else
    echo "✅ No default secrets found."
fi
echo "Checking open ports..."
netstat -tuln | grep -E "(3000|9000|7000|5432|6379)"
echo "======================="
EOF
        chmod +x ~/security-audit

        # Performance Dashboard
        cat > ~/performance-dashboard << 'EOF'
#!/data/data/com.termux/files/usr/bin/bash
watch -n 5 '
echo "📊 E-Commerce Performance Dashboard"
echo "=================================="
echo "System Load: $(uptime | awk -F"load average:" "{print $2}")"
echo "Memory Usage: $(free -h | grep Mem | awk "{print \$3"/"\$2}")"
echo "Disk Usage: $(df -h | grep "/data" | awk "{print \$5}")"
echo ""
echo "Service Status:"
pm2 jlist | jq -r ".[] | \"\(.name): \(.pm2_env.status) - CPU: \(.monit.cpu)% - MEM: \(.monit.memory)MB\"" 2>/dev/null || echo "Install jq for detailed stats: pkg install jq"
echo ""
echo "Database Stats:"
psql medusa_db -c "SELECT count(*) as total_products FROM product;" -t | xargs
echo "Active Connections: $(psql medusa_db -c "SELECT count(*) FROM pg_stat_activity;" -t | xargs)"
'
EOF
        chmod +x ~/performance-dashboard

        # Log Rotation
        cat > ~/rotate-logs << 'EOF'
#!/data/data/com.termux/files/usr/bin/bash
LOG_DIR="$HOME/projects/techslack-store/logs"
mkdir -p "$LOG_DIR"
pm2 flush
find "$LOG_DIR" -name "*.log" -mtime +7 -exec gzip {} \; 2>/dev/null
echo "✅ Log rotation completed"
EOF
        chmod +x ~/rotate-logs

        print_status "Creating comprehensive startup and shutdown scripts..."
        # Comprehensive Startup Script
        cat > ~/start-ecom << 'EOF'
#!/data/data/com.termux/files/usr/bin/bash
echo "🚀 Starting Complete E-Commerce Environment..."
echo "=========================================="
$PREFIX/bin/start-postgres
$PREFIX/bin/start-redis
sleep 5
cd ~/projects/techslack-store
pm2 start ecosystem.config.js
echo "=========================================="
echo "Services Status:"
pm2 status
echo "=========================================="
echo "Access URLs:"
echo "  Store: http://localhost:3000"
echo "  API:   http://localhost:9000"
echo "  Admin: http://localhost:7000"
echo "=========================================="
~/notify-build
EOF
        chmod +x ~/start-ecom

        # Comprehensive Shutdown Script
        cat > ~/stop-ecom << 'EOF'
#!/data/data/com.termux/files/usr/bin/bash
echo "🛑 Shutting down E-Commerce Environment..."
pm2 stop all
pm2 delete all
pg_ctl -D $PREFIX/var/lib/postgresql stop
pkill redis-server
echo "✅ All services stopped"
EOF
        chmod +x ~/stop-ecom

        print_status "Adding final aliases to .bashrc..."
        cat >> ~/.bashrc << 'EOF'
# E-Commerce Development Aliases
alias start-ecom='~/start-ecom'
alias stop-ecom='~/stop-ecom'
alias monitor='~/performance-dashboard'
alias backup='~/backup-db'
alias import='~/import-products'
alias audit='~/security-audit'
alias logs='pm2 logs'
alias status='pm2 status'
alias dev-mon='~/dev-monitor'
alias rotate='~/rotate-logs'
EOF

        # --- END OF ADVANCED ADDITIONS ---

        print_success "🎉 ALL PHASES COMPLETE! 🎉"
        echo ""
        echo "📱 NEXT STEPS:"
        echo "1. Restart Termux one last time to load all new aliases."
        echo "2. Start the development stack: \`start-ecom\`"
        echo "3. Open your browser to http://localhost:7000 for the admin panel."
        echo "4. CHANGE DEFAULT SECRETS in '$PROJECT_DIR/backend/.env' IMMEDIATELY!"
        echo ""
        echo "🛠️  New Commands Available:"
        echo "   monitor     - Real-time performance dashboard"
        echo "   backup      - Backup the database"
        echo "   import      - Import products from a CSV file"
        echo "   audit       - Run a security check"
        echo "   dev-mon     - Quick system resource check"
        echo "   rotate      - Clean up old log files"
        termux-vibrate -d 1000
        termux-notification --title "Setup Complete" --content "Your e-commerce powerhouse is ready!" --sound
        ;;
