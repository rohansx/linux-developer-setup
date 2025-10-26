# Quick Start Guide

Get your Ubuntu development environment optimized in minutes!

## ⚡ One-Line Installation

```bash
git clone https://github.com/rohansx/linux-developer-setup.git && cd linux-developer-setup && sudo bash ultimate_ubuntu_setup.sh
```

## 📋 Step-by-Step

### 1. Clone the Repository
```bash
git clone https://github.com/rohansx/linux-developer-setup.git
cd linux-developer-setup
```

### 2. Review the Script (Optional but Recommended)
```bash
cat ultimate_ubuntu_setup.sh
```

### 3. Run the Setup Script
```bash
sudo bash ultimate_ubuntu_setup.sh
```

**What happens:**
- Enables Mac-like deep sleep (fixes battery drain)
- Installs TLP power management
- Sets up modern terminal (Zsh + Starship)
- Installs modern CLI tools
- Applies system optimizations
- Configures GNOME extensions

**Duration:** ~5-10 minutes

### 4. Reboot (Required!)
```bash
sudo reboot
```

### 5. Verify Installation

After reboot:

```bash
# Check deep sleep
cat /sys/power/mem_sleep
# Should show: s2idle [deep]

# Check TLP
sudo tlp-stat -s

# Check Zsh
echo $SHELL
# Should show: /usr/bin/zsh

# Open new terminal - should show Starship prompt
```

## 🎨 Post-Installation

### Install GNOME Extensions

```bash
gnome-extensions-app
```

**Recommended extensions:**
1. Vitals
2. Clipboard History
3. Tiling Assistant
4. GSConnect
5. Caffeine

### Configure VSCode

```bash
# Merge with your settings
cat configs/vscode-settings.json
```

### Configure Starship

```bash
# Copy sample config
mkdir -p ~/.config
cp configs/starship.toml ~/.config/starship.toml

# Customize it
nano ~/.config/starship.toml
```

## 🔋 Battery Test

1. Charge to 100%
2. Close lid
3. Wait 1 hour
4. Open and check battery

**Expected:** < 2% drain (Mac-like!)

## 📚 Learn More

- **[Full Documentation](README.md)** - Complete guide
- **[Battery Optimization](docs/BATTERY_OPTIMIZATION.md)** - Deep dive
- **[Terminal Setup](docs/TERMINAL_SETUP.md)** - Terminal guide
- **[Claude Code Tips](docs/CLAUDE_CODE_TIPS.md)** - AI coding
- **[Optimization Guide](OPTIMIZATION_GUIDE.md)** - All tweaks

## 🐛 Troubleshooting

### Deep Sleep Not Working?
```bash
# Check if available
grep -i "deep" /sys/power/mem_sleep

# Update BIOS if needed
```

### Zsh Not Loading?
```bash
chsh -s $(which zsh)
# Logout and login
```

### Extensions Not Working?
```bash
# Restart GNOME
Alt + F2, type 'r', press Enter
```

See [OPTIMIZATION_GUIDE.md](OPTIMIZATION_GUIDE.md) for more troubleshooting.

## 🤝 Need Help?

- [Open an Issue](https://github.com/rohansx/linux-developer-setup/issues)
- [Read the Docs](README.md)
- [Check Troubleshooting](OPTIMIZATION_GUIDE.md#troubleshooting)

## ⭐ Show Support

If this helped you:
- ⭐ Star the repository
- 🐦 Share with others
- 🤝 Contribute improvements

---

**Happy coding! 🚀**
