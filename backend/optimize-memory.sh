#!/data/data/com.termux/files/usr/bin/bash
# Mobile Memory Optimization for Medusa
# Optimizes RAM usage and prevents thermal throttling

echo "📱 Starting Mobile Memory Optimization..."

# Check if running on Android
if [ ! -f "/system/build.prop" ]; then
    echo "⚠️  Not running on Android. Some optimizations skipped."
fi

# ZRAM Configuration (if available)
if [ -w "/sys/block/zram0" ]; then
    echo "🔧 Configuring ZRAM..."
    echo 1 > /sys/block/zram0/reset
    echo 2147483648 > /sys/block/zram0/disksize  # 2GB ZRAM
    echo lz4 > /sys/block/zram0/comp_algorithm
    echo 100 > /sys/block/zram0/max_comp_streams
    mkswap /dev/zram0
    swapon /dev/zram0
fi

# Kernel Memory Settings
echo "🔧 Tuning kernel memory parameters..."
echo 1 > /proc/sys/vm/overcommit_memory
echo 5 > /proc/sys/vm/swappiness
echo 5 > /proc/sys/vm/dirty_background_ratio
echo 10 > /proc/sys/vm/dirty_ratio
echo 500 > /proc/sys/vm/dirty_expire_centisecs
echo 50 > /proc/sys/vm/vfs_cache_pressure

# Process Priorities (Renice Medusa processes)
echo "🔧 Setting Medusa process priorities..."
for pid in $(pgrep -f "medusa"); do
    renice -10 $pid 2>/dev/null || true
done

# OOM Killer Adjustments
echo -1000 > /proc/self/oom_score_adj 2>/dev/null || echo "⚠️  Cannot adjust OOM score"

# Limit background processes
echo 10 > /proc/sys/kernel/threads-max
echo 2048 > /proc/sys/vm/max_map_count

# Reduce memory fragmentation
echo 1 > /proc/sys/vm/compact_memory 2>/dev/null || true

echo "✅ Memory optimization complete!"
free -h


#!/data/data/com.termux/files/usr/bin/bash
# Storage Performance Optimization for Termux Medusa

echo "💾 Starting Storage Optimization..."

# Create essential directories
mkdir -p $HOME/.medusa/{cache,logs,temp}
mkdir -p $PREFIX/var/lib/{postgresql,redis}

# Optimize database storage locations
export PGDATA="$PREFIX/var/lib/postgresql"
export REDIS_DIR="$PREFIX/var/lib/redis"

# SQLite Performance Tuning (for local databases)
cat > $HOME/.sqliterc << 'EOF'
.mode column
.headers on
.timer on
EOF

# PostgreSQL SSD Optimization
cat > $PREFIX/var/lib/postgresql/postgresql.conf << 'EOF'
# Mobile-optimized PostgreSQL Configuration
listen_addresses = '127.0.0.1'
port = 5432
max_connections = 20
shared_buffers = 64MB
effective_cache_size = 512MB
maintenance_work_mem = 32MB
checkpoint_completion_target = 0.9
wal_buffers = 4MB
default_statistics_target = 100
random_page_cost = 1.1
effective_io_concurrency = 200
work_mem = 4MB
min_wal_size = 100MB
max_wal_size = 1GB
checkpoint_timeout = 30min
synchronous_commit = off
fsync = off
full_page_writes = off
EOF

# Redis SSD Optimization
cat > $PREFIX/etc/redis.conf << 'EOF'
# Mobile-optimized Redis Configuration
bind 127.0.0.1
port 6379
timeout 300
tcp-keepalive 60
loglevel notice
databases 4
save 900 1
save 300 10
save 60 10000
stop-writes-on-bgsave-error yes
rdbcompression yes
rdbchecksum yes
dbfilename dump.rdb
dir ./
maxmemory 128mb
maxmemory-policy allkeys-lru
appendonly no
appendfsync everysec
no-appendfsync-on-rewrite no
auto-aof-rewrite-percentage 100
auto-aof-rewrite-min-size 64mb
lua-time-limit 5000
slowlog-log-slower-than 10000
slowlog-max-len 128
latency-monitor-threshold 0
notify-keyspace-events ""
EOF

# Temporary file cleanup system
cat > $HOME/cleanup-temp.sh << 'EOF'
#!/data/data/com.termux/files/usr/bin/bash
find $HOME/.medusa/temp -type f -mtime +1 -delete 2>/dev/null || true
find $TMPDIR -type f -mtime +1 -delete 2>/dev/null || true
find $HOME/.cache -type f -mtime +2 -delete 2>/dev/null || true
sync
EOF

chmod +x $HOME/cleanup-temp.sh

# Set up daily cleanup cron
(crontab -l 2>/dev/null; echo "0 2 * * * $HOME/cleanup-temp.sh") | crontab -

echo "✅ Storage optimization complete!"
df -h



# monitor-performance.sh

# Real-time resource usage dashboard
echo "Monitoring resource usage..."
top -bn1 | grep "Cpu(s)" | sed "s/.*, *$[0-9.]*$%* id.*/\1/" | awk "{print 100-$1}"

# Thermal throttling detection
echo "Monitoring thermal throttling..."
cat /sys/class/thermal/thermal_zone0/temp

# Memory pressure alerts
echo "Monitoring memory pressure..."
cat /proc/meminfo | grep "MemFree"

# Automated cleanup triggers
echo "Triggering automated cleanup..."
./auto-maintain.sh

# Make the script executable
chmod +x monitor-performance.sh

# auto-maintain.sh

# Daily cache cleanup
echo "Cleaning up cache..."
find ~/.medusa/cache -type f -delete

# Weekly database vacuum
echo "Vacuuming database..."
vacuum ~/.medusa/postgresql/postgresql.conf

# Monthly storage optimization
echo "Optimizing storage..."
./optimize-storage.sh

# Low storage auto-cleanup
echo "Cleaning up storage..."
find ~/.medusa/tmp -type f -delete

# Make the script executable
chmod +x auto-maintain.sh
