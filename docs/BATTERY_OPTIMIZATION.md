# Battery Optimization Guide

## 🔋 The Problem

### Why Ubuntu Drains Battery When Lid is Closed

Unlike macOS, which uses true suspend-to-RAM (deep sleep), Ubuntu by default uses **s2idle** (suspend-to-idle):

| Feature | s2idle (Ubuntu Default) | deep (macOS-like) |
|---------|------------------------|-------------------|
| CPU State | Active, low power | Completely suspended |
| RAM | Powered, refreshing | Powered, frozen |
| Processes | Running slowly | Completely frozen |
| Wake-up Time | < 1 second | 1-2 seconds |
| Battery Drain | ~20%/hour | ~1-2%/hour |
| Hardware Support | Universal | Requires BIOS support |

### Real-World Impact

**Before optimization:**
- Close lid at 100% battery
- Leave for 8 hours (overnight)
- Open lid: **20-40% battery remaining**
- Laptop may be hot to touch

**After optimization:**
- Close lid at 100% battery
- Leave for 8 hours (overnight)
- Open lid: **90-95% battery remaining**
- Laptop cool, exactly like macOS

## 🛠️ How The Fix Works

### 1. Enable Deep Sleep Mode

The script modifies GRUB bootloader configuration:

```bash
# Before
GRUB_CMDLINE_LINUX_DEFAULT="quiet splash"

# After
GRUB_CMDLINE_LINUX_DEFAULT="quiet splash mem_sleep_default=deep"
```

This tells the Linux kernel to prefer deep sleep over s2idle.

### 2. Install TLP (Advanced Power Management)

TLP is the industry-standard power management tool for Linux laptops. It:
- Automatically adjusts CPU frequency
- Manages USB device power states
- Controls WiFi power saving
- Optimizes disk operations
- Manages PCIe power states

### 3. Configure Aggressive Battery Saving

Our TLP configuration (`/etc/tlp.d/99-battery-optimization.conf`) includes:

```bash
# CPU scaling
CPU_SCALING_GOVERNOR_ON_BAT=powersave
CPU_BOOST_ON_BAT=0

# Platform profile
PLATFORM_PROFILE_ON_BAT=low-power

# Battery wear protection
START_CHARGE_THRESH_BAT0=75
STOP_CHARGE_THRESH_BAT0=80

# Aggressive power saving
SATA_LINKPWR_ON_BAT=min_power
PCIE_ASPM_ON_BAT=powersupersave
WIFI_PWR_ON_BAT=on
USB_AUTOSUSPEND=1
```

## 🔍 Verification

### Check Sleep Mode
```bash
cat /sys/power/mem_sleep
```

**Expected output:**
```
s2idle [deep]
```
The `[deep]` indicates deep sleep is active.

**If you see:**
```
[s2idle]
```
Deep sleep is not enabled. Check troubleshooting section.

### Check TLP Status
```bash
sudo tlp-stat -s
```

Look for:
```
+++ System Info
System         = ...
BIOS           = ...
...
TLP power save = enabled
```

### Check Battery Drain Rate
```bash
# Install powertop
sudo powertop

# Go to "Overview" tab
# Look for "The battery reports a discharge rate of X.XX W"
```

**Good values:**
- Idle on battery: 3-8W
- Suspended (deep sleep): < 0.5W
- Suspended (s2idle): 2-5W

## 🧪 Testing

### Deep Sleep Test (1 Hour)

1. **Preparation:**
   ```bash
   # Ensure TLP is running
   sudo systemctl status tlp

   # Check current battery
   upower -i /org/freedesktop/UPower/devices/battery_BAT0 | grep percentage
   ```

2. **Test:**
   - Note the current battery percentage
   - Close the laptop lid
   - Wait exactly 1 hour
   - Open the lid
   - Check battery percentage immediately

3. **Expected Results:**
   - Battery drain: < 2% per hour
   - Laptop is cool to touch
   - System resumes in 1-2 seconds

4. **If drain is > 5%:**
   - See troubleshooting section below

### Overnight Test (8 Hours)

Same as 1-hour test, but leave closed overnight.

**Expected:** < 10-15% drain total

## 🐛 Troubleshooting

### Deep Sleep Not Available

**Symptom:**
```bash
$ cat /sys/power/mem_sleep
[s2idle]
```

**Cause:** Your hardware/BIOS doesn't support deep sleep.

**Solutions:**

1. **Update BIOS:**
   - Check manufacturer's website for latest BIOS
   - Many manufacturers enable S3 (deep sleep) in newer BIOS versions

2. **Enable in BIOS:**
   - Reboot and enter BIOS (usually F2, F10, or Del)
   - Look for "S3 Sleep State" or "Linux S3 Sleep Support"
   - Enable it and save

3. **Fallback to Hibernate:**
   If deep sleep is not available, use hibernate instead:
   ```bash
   # Enable hibernate
   sudo systemctl unmask systemd-hibernate

   # Set lid close to hibernate
   gsettings set org.gnome.settings-daemon.plugins.power lid-close-battery-action 'hibernate'
   ```

### Still Draining with Deep Sleep

**Check for USB devices keeping system awake:**
```bash
# List USB autosuspend status
sudo tlp-stat -u

# Find devices preventing suspend
cat /sys/bus/usb/devices/*/power/wakeup
```

**Disable problematic USB wakeup:**
```bash
# Find the device
for device in /sys/bus/usb/devices/*/power/wakeup; do
    echo "disabled" | sudo tee "$device"
done
```

**Add to TLP config:**
```bash
# Edit TLP config
sudo nano /etc/tlp.d/99-battery-optimization.conf

# Add problematic USB devices
USB_EXCLUDE_BTUSB=1
USB_EXCLUDE_PHONE=1
USB_EXCLUDE_WWAN=1
```

### Check for Wake Locks

**Find what's preventing suspend:**
```bash
# Check active wake locks
cat /sys/power/wake_lock

# Check wakeup sources
cat /sys/kernel/debug/wakeup_sources
```

**Common culprits:**
- Bluetooth devices
- USB keyboards/mice
- Network adapters
- External monitors

### Disable Specific Wake Sources

```bash
# Disable bluetooth wake
echo disabled | sudo tee /sys/bus/usb/devices/*/power/wakeup

# Or via TLP
sudo nano /etc/tlp.d/99-battery-optimization.conf
# Add:
USB_EXCLUDE_BTUSB=1
```

## 📊 Battery Statistics

### View Battery Info
```bash
# Detailed battery information
upower -i /org/freedesktop/UPower/devices/battery_BAT0

# Current charge
cat /sys/class/power_supply/BAT0/capacity

# Current power draw
cat /sys/class/power_supply/BAT0/power_now
```

### Log Battery Drain

Create a simple script to log battery over time:

```bash
#!/bin/bash
# battery-log.sh

while true; do
    timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    percentage=$(cat /sys/class/power_supply/BAT0/capacity)
    status=$(cat /sys/class/power_supply/BAT0/status)
    echo "$timestamp - $percentage% - $status" >> ~/battery-log.txt
    sleep 300  # Log every 5 minutes
done
```

## ⚙️ Advanced TLP Configuration

### Custom Power Profiles

Edit `/etc/tlp.d/99-custom.conf`:

```bash
# Ultra power saving (for maximum battery)
CPU_SCALING_GOVERNOR_ON_BAT=powersave
CPU_ENERGY_PERF_POLICY_ON_BAT=power
CPU_MIN_PERF_ON_BAT=0
CPU_MAX_PERF_ON_BAT=30
CPU_BOOST_ON_BAT=0

# Balanced (performance + battery)
CPU_SCALING_GOVERNOR_ON_BAT=powersave
CPU_ENERGY_PERF_POLICY_ON_BAT=balance_power
CPU_MIN_PERF_ON_BAT=0
CPU_MAX_PERF_ON_BAT=50
CPU_BOOST_ON_BAT=0
```

### Per-Device USB Control

```bash
# List all USB devices with autosuspend status
sudo tlp-stat -u

# Exclude specific device (by USB ID)
USB_EXCLUDE_BTUSB=1
USB_EXCLUDE_PHONE=1
USB_EXCLUDE_PRINTER=1

# Or whitelist specific devices
USB_AUTOSUSPEND_DISABLE_ON_SHUTDOWN=1
```

## 🎯 Target Battery Life

### Realistic Expectations

| Use Case | Expected Battery Life | Notes |
|----------|----------------------|-------|
| Lid closed (deep sleep) | 200-300 hours | ~0.3-0.5%/hour |
| Idle (screen on) | 8-12 hours | Light browsing |
| Active coding (VSCode) | 5-8 hours | No compilation |
| Heavy compilation | 3-5 hours | High CPU usage |
| Video playback | 6-10 hours | Hardware decode |

### Comparison with macOS

With optimizations applied:

| Scenario | Ubuntu (optimized) | macOS | Difference |
|----------|-------------------|-------|------------|
| Sleep drain | 1-2%/hour | 0.5-1%/hour | ~1% worse |
| Idle | 8-10 hours | 10-12 hours | ~2 hours less |
| Active use | 5-7 hours | 6-8 hours | ~1 hour less |

**Why not identical?**
- macOS has deeper hardware integration
- Apple Silicon is more power efficient
- macOS suspends more aggressively

**But this is MUCH better than default Ubuntu!**

## 🔄 Maintenance

### Weekly
```bash
# Update TLP configuration
sudo tlp start

# Check battery health
upower -i /org/freedesktop/UPower/devices/battery_BAT0 | grep capacity
```

### Monthly
```bash
# Recalibrate battery
# 1. Charge to 100%
# 2. Discharge to 5%
# 3. Charge to 100% without interruption
```

### Check Battery Health
```bash
# Design capacity vs current capacity
upower -i /org/freedesktop/UPower/devices/battery_BAT0 | grep -E "capacity|energy-full"
```

## 📚 Additional Resources

- [TLP Documentation](https://linrunner.de/tlp/)
- [Linux Power Management](https://www.kernel.org/doc/html/latest/admin-guide/pm/)
- [Ubuntu Power Management](https://wiki.ubuntu.com/Kernel/PowerManagement)
- [ArchWiki - Power Management](https://wiki.archlinux.org/title/Power_management)

---

**Result:** Mac-like battery life on Ubuntu! 🎉
