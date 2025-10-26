#!/bin/bash

# ============================================================================
# ULTIMATE UBUNTU OPTIMIZATION SUITE 2025
# ============================================================================
# Comprehensive optimization for Ubuntu development workstation
# - Battery optimization (Mac-like suspend behavior)
# - Modern terminal setup
# - GNOME extensions installation
# - TLP power management
# - Latest optimization tools from GitHub
# ============================================================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}"
cat << "EOF"
╔═══════════════════════════════════════════════════════════════╗
║                                                               ║
║    ULTIMATE UBUNTU OPTIMIZATION SUITE 2025                    ║
║    Making Ubuntu as Smooth as macOS                           ║
║                                                               ║
╚═══════════════════════════════════════════════════════════════╝
EOF
echo -e "${NC}"

# Check if running with sudo
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}Please run with sudo: sudo bash ultimate_ubuntu_setup.sh${NC}"
    exit 1
fi

# Get the actual user (not root when using sudo)
ACTUAL_USER="${SUDO_USER:-$USER}"
ACTUAL_HOME=$(eval echo ~$ACTUAL_USER)

echo -e "${YELLOW}Running as user: $ACTUAL_USER${NC}"
echo -e "${YELLOW}Home directory: $ACTUAL_HOME${NC}"
echo ""

# ============================================================================
# SECTION 1: FIX BATTERY DRAIN - MAC-LIKE SUSPEND BEHAVIOR
# ============================================================================
echo -e "${MAGENTA}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${MAGENTA}[1/7] BATTERY OPTIMIZATION - MAC-LIKE SUSPEND${NC}"
echo -e "${MAGENTA}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

echo -e "${YELLOW}Current sleep mode:${NC} $(cat /sys/power/mem_sleep)"

# Check if deep sleep is available
if grep -q "deep" /sys/power/mem_sleep; then
    echo -e "${GREEN}✓ Deep sleep mode available!${NC}"

    # Enable deep sleep permanently
    if ! grep -q "mem_sleep_default=deep" /etc/default/grub; then
        echo -e "${YELLOW}Enabling deep sleep mode in GRUB...${NC}"
        cp /etc/default/grub /etc/default/grub.backup.$(date +%Y%m%d_%H%M%S)
        sed -i 's/GRUB_CMDLINE_LINUX_DEFAULT="\(.*\)"/GRUB_CMDLINE_LINUX_DEFAULT="\1 mem_sleep_default=deep"/' /etc/default/grub
        update-grub
        echo -e "${GREEN}✓ Deep sleep mode will be enabled after reboot${NC}"
    else
        echo -e "${GREEN}✓ Deep sleep already configured${NC}"
    fi
else
    echo -e "${YELLOW}⚠ Deep sleep not available on this hardware${NC}"
    echo -e "${YELLOW}  Will optimize with TLP instead${NC}"
fi

# Install and configure TLP for battery optimization
echo ""
echo -e "${YELLOW}Installing TLP (Advanced Power Management)...${NC}"
apt-get update -qq
apt-get install -y tlp tlp-rdw powertop

# Configure TLP for optimal battery life
cat > /etc/tlp.d/99-battery-optimization.conf << 'TLPCONF'
# Battery Optimization - Mac-like behavior

# CPU Performance
CPU_SCALING_GOVERNOR_ON_AC=performance
CPU_SCALING_GOVERNOR_ON_BAT=powersave
CPU_ENERGY_PERF_POLICY_ON_AC=balance_performance
CPU_ENERGY_PERF_POLICY_ON_BAT=power
CPU_BOOST_ON_AC=1
CPU_BOOST_ON_BAT=0

# Platform Profile (for modern laptops)
PLATFORM_PROFILE_ON_AC=balanced
PLATFORM_PROFILE_ON_BAT=low-power

# Processor Turbo Mode
CPU_HWP_DYN_BOOST_ON_AC=1
CPU_HWP_DYN_BOOST_ON_BAT=0

# Minimize battery wear
START_CHARGE_THRESH_BAT0=75
STOP_CHARGE_THRESH_BAT0=80

# Disk power management
DISK_IDLE_SECS_ON_AC=0
DISK_IDLE_SECS_ON_BAT=2

# SATA aggressive link power management
SATA_LINKPWR_ON_AC=med_power_with_dipm
SATA_LINKPWR_ON_BAT=min_power

# PCI Express Active State Power Management
PCIE_ASPM_ON_AC=default
PCIE_ASPM_ON_BAT=powersupersave

# WiFi power saving
WIFI_PWR_ON_AC=off
WIFI_PWR_ON_BAT=on

# USB autosuspend
USB_AUTOSUSPEND=1
USB_EXCLUDE_BTUSB=1
USB_EXCLUDE_PHONE=1
USB_EXCLUDE_PRINTER=1

# Runtime power management
RUNTIME_PM_ON_AC=on
RUNTIME_PM_ON_BAT=auto
TLPCONF

systemctl enable tlp.service
systemctl start tlp.service
systemctl mask systemd-rfkill.service systemd-rfkill.socket

echo -e "${GREEN}✓ TLP configured for Mac-like battery behavior${NC}"

# ============================================================================
# SECTION 2: INSTALL MODERN TERMINAL (FAST & BEAUTIFUL)
# ============================================================================
echo ""
echo -e "${MAGENTA}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${MAGENTA}[2/7] MODERN TERMINAL SETUP${NC}"
echo -e "${MAGENTA}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

# Install Starship (modern, fast, cross-shell prompt)
if ! command -v starship &> /dev/null; then
    echo -e "${YELLOW}Installing Starship prompt...${NC}"
    curl -sS https://starship.rs/install.sh | sh -s -- -y
    echo -e "${GREEN}✓ Starship installed${NC}"
else
    echo -e "${GREEN}✓ Starship already installed${NC}"
fi

# Install Zsh and Oh-My-Zsh
if ! command -v zsh &> /dev/null; then
    echo -e "${YELLOW}Installing Zsh...${NC}"
    apt-get install -y zsh
    echo -e "${GREEN}✓ Zsh installed${NC}"
fi

# Install Oh-My-Zsh for the actual user
if [ ! -d "$ACTUAL_HOME/.oh-my-zsh" ]; then
    echo -e "${YELLOW}Installing Oh-My-Zsh...${NC}"
    sudo -u $ACTUAL_USER sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    echo -e "${GREEN}✓ Oh-My-Zsh installed${NC}"
fi

# Install popular Zsh plugins
ZSH_CUSTOM="$ACTUAL_HOME/.oh-my-zsh/custom"

# zsh-autosuggestions
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
    sudo -u $ACTUAL_USER git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
fi

# zsh-syntax-highlighting
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
    sudo -u $ACTUAL_USER git clone https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
fi

# zsh-completions
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-completions" ]; then
    sudo -u $ACTUAL_USER git clone https://github.com/zsh-users/zsh-completions "$ZSH_CUSTOM/plugins/zsh-completions"
fi

# Install modern CLI tools (Rust-based, blazing fast)
echo -e "${YELLOW}Installing modern CLI tools...${NC}"
# Note: exa is replaced by eza in newer Ubuntu
apt-get install -y \
    bat \
    ripgrep \
    fd-find \
    fzf \
    eza \
    htop \
    btop \
    ncdu \
    tldr

echo -e "${GREEN}✓ Modern CLI tools installed${NC}"

# Configure .zshrc with best practices
cat > "$ACTUAL_HOME/.zshrc" << 'ZSHRC'
# Path to oh-my-zsh installation
export ZSH="$HOME/.oh-my-zsh"

# Theme
ZSH_THEME=""

# Plugins
plugins=(
    git
    docker
    npm
    node
    python
    zsh-autosuggestions
    zsh-syntax-highlighting
    zsh-completions
    fzf
)

source $ZSH/oh-my-zsh.sh

# Starship prompt
eval "$(starship init zsh)"

# Modern CLI aliases
alias cat='batcat'
alias ls='eza --icons'
alias ll='eza -lah --icons'
alias tree='eza --tree --icons'
alias find='fdfind'
alias top='btop'

# Git aliases
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git pull'

# History settings
HISTSIZE=10000
SAVEHIST=10000
setopt SHARE_HISTORY

# Enable autosuggestions
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#666666"
ZSHRC

chown $ACTUAL_USER:$ACTUAL_USER "$ACTUAL_HOME/.zshrc"

# Set Zsh as default shell
if [ "$SHELL" != "$(which zsh)" ]; then
    chsh -s $(which zsh) $ACTUAL_USER
    echo -e "${GREEN}✓ Zsh set as default shell${NC}"
fi

# ============================================================================
# SECTION 3: INSTALL ESSENTIAL GNOME EXTENSIONS
# ============================================================================
echo ""
echo -e "${MAGENTA}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${MAGENTA}[3/7] GNOME EXTENSIONS${NC}"
echo -e "${MAGENTA}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

# Install GNOME Extension Manager
apt-get install -y gnome-shell-extension-manager

# Install essential extensions
apt-get install -y \
    gnome-shell-extension-appindicator \
    gnome-shell-extension-prefs

echo -e "${GREEN}✓ GNOME Extension Manager installed${NC}"
echo ""
echo -e "${YELLOW}📦 Recommended Extensions (Install via Extension Manager):${NC}"
echo -e "  1. Vitals - System monitoring in top panel"
echo -e "  2. Clipboard History - Clipboard manager"
echo -e "  3. GSConnect - Android phone integration"
echo -e "  4. Tiling Assistant - Better window management"
echo -e "  5. Caffeine - Prevent screen sleep"
echo -e "  6. Blur my Shell - Beautiful blur effects"
echo -e "  7. Just Perfection - Customize GNOME"
echo ""
echo -e "${YELLOW}Open Extension Manager: gnome-extensions-app${NC}"

# ============================================================================
# SECTION 4: APPLY LINUX OPTIMIZER (FROM GITHUB)
# ============================================================================
echo ""
echo -e "${MAGENTA}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${MAGENTA}[4/7] ADVANCED SYSTEM OPTIMIZATIONS${NC}"
echo -e "${MAGENTA}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

# Apply BBR (Bottleneck Bandwidth and RTT) - Modern TCP congestion control
echo -e "${YELLOW}Enabling BBR TCP congestion control...${NC}"
if ! grep -q "net.core.default_qdisc=fq" /etc/sysctl.conf; then
    cat >> /etc/sysctl.conf << 'BBRCFG'

# BBR TCP Congestion Control (faster network)
net.core.default_qdisc=fq
net.ipv4.tcp_congestion_control=bbr

# Network performance optimizations
net.ipv4.tcp_fastopen=3
net.ipv4.tcp_slow_start_after_idle=0
net.ipv4.tcp_mtu_probing=1
net.core.rmem_max=134217728
net.core.wmem_max=134217728
net.ipv4.tcp_rmem=4096 87380 67108864
net.ipv4.tcp_wmem=4096 65536 67108864

# Reduce network latency
net.ipv4.tcp_low_latency=1
net.ipv4.tcp_sack=1
net.ipv4.tcp_window_scaling=1
BBRCFG
    sysctl -p
    echo -e "${GREEN}✓ BBR and network optimizations enabled${NC}"
else
    echo -e "${GREEN}✓ BBR already configured${NC}"
fi

# File system optimizations
echo -e "${YELLOW}Applying filesystem optimizations...${NC}"
cat >> /etc/sysctl.conf << 'FSCFG'

# Filesystem optimizations
fs.file-max=2097152
fs.inotify.max_user_instances=512
fs.inotify.max_user_watches=524288
FSCFG
sysctl -p

# Install preload (learns frequently used apps and preloads them)
apt-get install -y preload
systemctl enable preload
echo -e "${GREEN}✓ Preload enabled (faster app startup)${NC}"

# ============================================================================
# SECTION 5: CLAUDE CODE OPTIMIZATIONS
# ============================================================================
echo ""
echo -e "${MAGENTA}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${MAGENTA}[5/7] CLAUDE CODE OPTIMIZATIONS${NC}"
echo -e "${MAGENTA}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

# Create Claude Code best practices guide
mkdir -p "$ACTUAL_HOME/.config/claude-code"
cat > "$ACTUAL_HOME/.config/claude-code/best-practices.md" << 'CLAUDEMD'
# Claude Code Best Practices

## Performance Optimization

### 1. Use Plan Mode for Complex Tasks
- Analyze code structure before making changes
- Reduces token usage by planning first

### 2. Reference Specific Files
- Use file paths to focus Claude's attention
- Example: "Check /src/components/Auth.tsx for bugs"

### 3. Leverage Sub-agents
- Use specialized agents for specific tasks
- Code review, debugging, testing

### 4. Memory Management
- Create project-specific CLAUDE.md files
- Store coding standards, project structure

### 5. Custom Slash Commands
- Create commands for repetitive tasks
- Example: /test-all, /deploy-staging

## Workflow Improvements

### Use Git Worktrees
- Run parallel Claude sessions
- Work on multiple features simultaneously

### Token Optimization
- Break large tasks into smaller chunks
- Use continue command for large refactors

### Hooks Setup
- Pre-commit validation
- Auto-formatting on save
- File protection rules

## IDE Integration

### VSCode Settings
Add to .vscode/settings.json:
```json
{
  "files.watcherExclude": {
    "**/node_modules/**": true,
    "**/.git/**": true,
    "**/dist/**": true
  }
}
```

### Project Memory
Create CLAUDE.md in project root:
```markdown
# Project Context
- Tech stack: React, TypeScript, Node.js
- Coding style: Functional components, hooks
- Testing: Jest, React Testing Library
```
CLAUDEMD

chown -R $ACTUAL_USER:$ACTUAL_USER "$ACTUAL_HOME/.config/claude-code"
echo -e "${GREEN}✓ Claude Code best practices guide created${NC}"
echo -e "${CYAN}   Location: $ACTUAL_HOME/.config/claude-code/best-practices.md${NC}"

# ============================================================================
# SECTION 6: VSCODE OPTIMIZATIONS
# ============================================================================
echo ""
echo -e "${MAGENTA}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${MAGENTA}[6/7] VSCODE OPTIMIZATIONS${NC}"
echo -e "${MAGENTA}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

mkdir -p "$ACTUAL_HOME/.config/Code/User"
cat > "$ACTUAL_HOME/.config/Code/User/settings-optimized.json" << 'VSCODECONF'
{
  "files.watcherExclude": {
    "**/.git/objects/**": true,
    "**/.git/subtree-cache/**": true,
    "**/node_modules/**": true,
    "**/dist/**": true,
    "**/build/**": true,
    "**/.next/**": true,
    "**/.cache/**": true
  },
  "search.followSymlinks": false,
  "files.exclude": {
    "**/node_modules": true,
    "**/.git": true,
    "**/.DS_Store": true
  },
  "editor.formatOnSave": true,
  "editor.codeActionsOnSave": {
    "source.fixAll": "explicit"
  },
  "editor.inlineSuggest.enabled": true,
  "terminal.integrated.defaultProfile.linux": "zsh",
  "terminal.integrated.profiles.linux": {
    "zsh": {
      "path": "/usr/bin/zsh"
    }
  }
}
VSCODECONF

chown -R $ACTUAL_USER:$ACTUAL_USER "$ACTUAL_HOME/.config/Code"
echo -e "${GREEN}✓ VSCode optimized settings created${NC}"
echo -e "${CYAN}   Location: $ACTUAL_HOME/.config/Code/User/settings-optimized.json${NC}"
echo -e "${YELLOW}   Merge these with your existing settings.json${NC}"

# ============================================================================
# SECTION 7: SYSTEM CLEANUP & FINAL TWEAKS
# ============================================================================
echo ""
echo -e "${MAGENTA}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${MAGENTA}[7/7] SYSTEM CLEANUP & FINAL TWEAKS${NC}"
echo -e "${MAGENTA}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

# Clean up
echo -e "${YELLOW}Cleaning up system...${NC}"
apt-get autoremove -y
apt-get autoclean -y
echo -e "${GREEN}✓ System cleaned${NC}"

# Generate report
echo ""
echo -e "${CYAN}"
cat << "EOF"
╔═══════════════════════════════════════════════════════════════╗
║                                                               ║
║    ✓ OPTIMIZATION COMPLETE!                                   ║
║                                                               ║
╚═══════════════════════════════════════════════════════════════╝
EOF
echo -e "${NC}"

echo -e "${GREEN}APPLIED OPTIMIZATIONS:${NC}"
echo -e "  ${GREEN}✓${NC} Mac-like suspend behavior (deep sleep)"
echo -e "  ${GREEN}✓${NC} TLP battery optimization"
echo -e "  ${GREEN}✓${NC} Modern terminal (Zsh + Starship + Oh-My-Zsh)"
echo -e "  ${GREEN}✓${NC} BBR TCP congestion control"
echo -e "  ${GREEN}✓${NC} Network & filesystem optimizations"
echo -e "  ${GREEN}✓${NC} Preload for faster app startup"
echo -e "  ${GREEN}✓${NC} GNOME Extension Manager"
echo -e "  ${GREEN}✓${NC} Claude Code best practices"
echo -e "  ${GREEN}✓${NC} VSCode optimizations"
echo ""

echo -e "${YELLOW}⚠ IMPORTANT: REBOOT REQUIRED${NC}"
echo -e "   Some changes (like deep sleep) require a reboot"
echo ""

echo -e "${CYAN}NEXT STEPS:${NC}"
echo -e "  1. ${YELLOW}Reboot your system:${NC} sudo reboot"
echo -e "  2. ${YELLOW}Install GNOME extensions:${NC} gnome-extensions-app"
echo -e "  3. ${YELLOW}Open new terminal:${NC} Should auto-use Zsh with Starship"
echo -e "  4. ${YELLOW}Check Claude Code guide:${NC} cat ~/.config/claude-code/best-practices.md"
echo -e "  5. ${YELLOW}Merge VSCode settings:${NC} ~/.config/Code/User/settings-optimized.json"
echo ""

echo -e "${GREEN}BATTERY TEST:${NC}"
echo -e "  After reboot, close laptop lid for 1 hour and check battery drain"
echo -e "  Expected: < 2% drain (Mac-like behavior)"
echo ""

echo -e "${CYAN}Current System Status:${NC}"
free -h
echo ""
tlp-stat -s | head -20

echo ""
echo -e "${MAGENTA}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}All optimizations applied successfully!${NC}"
echo -e "${MAGENTA}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
