#!/bin/bash

# System Optimization Script for Development Workstation
# Optimizes memory management, I/O, and file watching for smooth VSCode performance

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}System Optimization Script${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

# Check if running with sudo
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}Please run with sudo: sudo bash optimize_system.sh${NC}"
    exit 1
fi

echo -e "${YELLOW}Current Settings:${NC}"
echo "Swappiness: $(cat /proc/sys/vm/swappiness)"
echo "VFS Cache Pressure: $(cat /proc/sys/vm/vfs_cache_pressure)"
echo "Dirty Ratio: $(cat /proc/sys/vm/dirty_ratio)"
echo "Dirty Background Ratio: $(cat /proc/sys/vm/dirty_background_ratio)"
echo "File Watchers: $(cat /proc/sys/fs/inotify/max_user_watches)"
echo ""

echo -e "${YELLOW}Applying optimizations...${NC}"

# 1. Lower swappiness (reduce aggressive swapping)
echo -e "${GREEN}[1/6]${NC} Setting swappiness to 10..."
sysctl vm.swappiness=10
echo "  ✓ Swappiness set to 10 (less aggressive swapping)"

# 2. Reduce VFS cache pressure (better filesystem metadata caching)
echo -e "${GREEN}[2/6]${NC} Setting VFS cache pressure to 50..."
sysctl vm.vfs_cache_pressure=50
echo "  ✓ VFS cache pressure set to 50 (better file operation performance)"

# 3. Optimize dirty page ratios (smoother writes)
echo -e "${GREEN}[3/6]${NC} Optimizing dirty page ratios..."
sysctl vm.dirty_ratio=15
sysctl vm.dirty_background_ratio=5
echo "  ✓ Dirty ratios optimized (15/5 for smoother I/O)"

# 4. Increase file watchers for VSCode
echo -e "${GREEN}[4/6]${NC} Increasing inotify file watchers..."
sysctl fs.inotify.max_user_watches=524288
echo "  ✓ File watchers increased to 524288"

# 5. Optimize I/O scheduler for NVMe
echo -e "${GREEN}[5/6]${NC} Optimizing I/O scheduler for NVMe..."
if [ -e /sys/block/nvme0n1/queue/scheduler ]; then
    CURRENT_SCHEDULER=$(cat /sys/block/nvme0n1/queue/scheduler)
    echo "  Current scheduler: $CURRENT_SCHEDULER"
    echo none > /sys/block/nvme0n1/queue/scheduler 2>/dev/null || echo "mq-deadline" > /sys/block/nvme0n1/queue/scheduler
    echo "  ✓ I/O scheduler optimized for NVMe SSD"
else
    echo "  ⚠ NVMe device not found, skipping I/O scheduler optimization"
fi

# 6. Clear PageCache, dentries and inodes (optional - frees memory)
echo -e "${GREEN}[6/6]${NC} Clearing system caches..."
sync
echo 3 > /proc/sys/vm/drop_caches
echo "  ✓ System caches cleared"

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Optimization Complete!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

echo -e "${YELLOW}New Settings:${NC}"
echo "Swappiness: $(cat /proc/sys/vm/swappiness)"
echo "VFS Cache Pressure: $(cat /proc/sys/vm/vfs_cache_pressure)"
echo "Dirty Ratio: $(cat /proc/sys/vm/dirty_ratio)"
echo "Dirty Background Ratio: $(cat /proc/sys/vm/dirty_background_ratio)"
echo "File Watchers: $(cat /proc/sys/fs/inotify/max_user_watches)"
echo ""

echo -e "${YELLOW}Memory Status:${NC}"
free -h
echo ""

echo -e "${YELLOW}⚠ IMPORTANT:${NC} These changes are temporary and will reset on reboot."
echo ""
echo -e "${YELLOW}To make these changes permanent:${NC}"
echo "Run the following command:"
echo ""
echo -e "${GREEN}sudo bash optimize_system.sh --permanent${NC}"
echo ""

# Check if --permanent flag is passed
if [[ "$1" == "--permanent" ]]; then
    echo -e "${YELLOW}Making changes permanent...${NC}"

    # Backup existing sysctl.conf
    cp /etc/sysctl.conf /etc/sysctl.conf.backup.$(date +%Y%m%d_%H%M%S)
    echo "  ✓ Backed up /etc/sysctl.conf"

    # Add settings to sysctl.conf if not already present
    add_setting() {
        local setting=$1
        if ! grep -q "^$setting" /etc/sysctl.conf; then
            echo "$setting" >> /etc/sysctl.conf
            echo "  ✓ Added: $setting"
        else
            echo "  ⚠ Already exists: $setting"
        fi
    }

    add_setting "vm.swappiness=10"
    add_setting "vm.vfs_cache_pressure=50"
    add_setting "vm.dirty_ratio=15"
    add_setting "vm.dirty_background_ratio=5"
    add_setting "fs.inotify.max_user_watches=524288"

    # Create systemd service for I/O scheduler on boot
    cat > /etc/systemd/system/nvme-scheduler.service <<EOF
[Unit]
Description=Set NVMe I/O Scheduler
After=multi-user.target

[Service]
Type=oneshot
ExecStart=/bin/bash -c 'echo none > /sys/block/nvme0n1/queue/scheduler 2>/dev/null || echo mq-deadline > /sys/block/nvme0n1/queue/scheduler'

[Install]
WantedBy=multi-user.target
EOF

    systemctl daemon-reload
    systemctl enable nvme-scheduler.service
    echo "  ✓ Created systemd service for I/O scheduler"

    echo ""
    echo -e "${GREEN}✓ All optimizations are now permanent!${NC}"
    echo -e "${GREEN}✓ Settings will persist after reboot${NC}"
fi

echo ""
echo -e "${YELLOW}Test your VSCode performance now!${NC}"
echo "If you experience any issues, reboot to restore original settings."
