# Modern Terminal Setup Guide

## 🖥️ What Gets Installed

This setup transforms your terminal from basic bash to a modern, productive powerhouse.

### Components

1. **Zsh** - Modern shell with powerful features
2. **Oh-My-Zsh** - Framework with 300+ plugins
3. **Starship** - Fast, customizable prompt
4. **Modern CLI tools** - Rust-based replacements

## 🎨 Starship Prompt

### What is Starship?

Starship is a minimal, blazing-fast, and infinitely customizable prompt for any shell.

**Features:**
- ⚡ Fast (written in Rust)
- 🎨 Customizable
- 🔋 Git integration
- 📦 Shows project context (Node, Python, Rust, etc.)
- 🌈 Beautiful icons

### What You'll See

```
~/projects/my-app on  main [!?] via  v18.0.0 took 2s
❯
```

This shows:
- Current directory
- Git branch (`main`)
- Git status (`!?` = uncommitted changes)
- Node.js version (v18.0.0)
- Last command duration (2s)

### Customization

Edit `~/.config/starship.toml`:

```toml
# Get editor completions based on the config schema
"$schema" = 'https://starship.rs/config-schema.json'

# Timeout for commands
command_timeout = 500

# Add new line before prompt
add_newline = true

# Format
format = """
[┌─](bold green)$username$hostname$directory$git_branch$git_status
[└─](bold green)$character"""

[character]
success_symbol = "[❯](bold green)"
error_symbol = "[❯](bold red)"

[directory]
truncation_length = 3
truncate_to_repo = true
style = "bold cyan"

[git_branch]
symbol = " "
style = "bold purple"

[git_status]
ahead = "⇡${count}"
diverged = "⇕⇡${ahead_count}⇣${behind_count}"
behind = "⇣${count}"
conflicted = "="
deleted = "✘"
renamed = "»"
modified = "!"
staged = "+"
untracked = "?"
style = "bold red"

[nodejs]
symbol = " "
format = "via [$symbol($version )]($style)"

[python]
symbol = " "
format = "via [$symbol$pyenv_prefix($version )]($style)"

[rust]
symbol = " "
format = "via [$symbol($version )]($style)"

[docker_context]
symbol = " "
format = "via [$symbol$context]($style) "
```

## 🔧 Zsh Configuration

### Installed Plugins

1. **git** - Git aliases and helpers
2. **docker** - Docker completions
3. **npm** - NPM completions
4. **node** - Node.js completions
5. **python** - Python completions
6. **zsh-autosuggestions** - Fish-like suggestions
7. **zsh-syntax-highlighting** - Command syntax highlighting
8. **zsh-completions** - Additional completions
9. **fzf** - Fuzzy finder integration

### Aliases

Pre-configured aliases in `~/.zshrc`:

```bash
# Modern CLI tools
alias cat='batcat'              # Syntax highlighted cat
alias ls='exa --icons'          # Beautiful ls
alias ll='exa -lah --icons'     # Detailed listing
alias tree='exa --tree --icons' # Tree view
alias find='fdfind'             # Fast find
alias top='btop'                # Beautiful top

# Git shortcuts
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git pull'
alias gco='git checkout'
alias gb='git branch'
alias gd='git diff'
alias glog='git log --oneline --graph --decorate'
```

### Custom Additions

Add your own aliases to `~/.zshrc`:

```bash
# Docker shortcuts
alias dc='docker compose'
alias dcu='docker compose up -d'
alias dcd='docker compose down'
alias dps='docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"'

# Navigation
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

# Quick edit configs
alias zshrc='code ~/.zshrc'
alias zshreload='source ~/.zshrc'

# Project shortcuts
alias work='cd ~/projects/work'
alias personal='cd ~/projects/personal'
```

## 🚀 Modern CLI Tools

### bat (Better cat)

Syntax highlighting and Git integration.

```bash
# Basic usage
batcat file.js

# With line numbers
batcat -n file.js

# Show Git changes
batcat --diff file.js

# Pipe support
curl -s https://example.com | batcat -l html
```

**Configuration:** `~/.config/bat/config`
```bash
--theme="Dracula"
--style="numbers,changes,header"
```

### exa (Better ls)

Modern replacement for ls with icons and colors.

```bash
# Basic listing
exa

# Detailed with icons
exa -lah --icons

# Tree view
exa --tree --level=3 --icons

# Sort by modified time
exa -lah --sort=modified --icons

# Git status
exa -lah --git --icons
```

### ripgrep (Better grep)

Blazing fast search tool.

```bash
# Basic search
rg "TODO"

# Search in specific files
rg "function" -t js

# Case insensitive
rg -i "error"

# Show context (2 lines before/after)
rg -C 2 "import"

# Search and replace preview
rg "old" -r "new" --passthru
```

### fd (Better find)

Fast and user-friendly alternative to find.

```bash
# Find files
fdfind "config"

# Find by extension
fdfind -e js

# Execute command on results
fdfind -e jpg -x convert {} {.}.png

# Ignore patterns
fdfind "test" -E "*node_modules*"
```

### fzf (Fuzzy Finder)

Interactive fuzzy finder.

```bash
# Find and edit file
vim $(fzf)

# Search command history
# Press Ctrl+R in terminal

# Find and cd into directory
cd $(fdfind -t d | fzf)

# Git branch switcher
git checkout $(git branch | fzf)

# Kill process
kill -9 $(ps aux | fzf | awk '{print $2}')
```

**Key bindings:**
- `Ctrl+T` - Paste selected files
- `Ctrl+R` - Search command history
- `Alt+C` - cd into selected directory

### btop (Better top)

Beautiful system monitor.

```bash
# Launch
btop

# Key bindings:
# q - quit
# m - menu
# f - filter
# / - search
```

**Configuration:** `~/.config/btop/btop.conf`

## 🎯 Workflow Examples

### Development Workflow

```bash
# Navigate to project
cd ~/projects/my-app

# Check git status
gs

# Find and edit files
vim $(fdfind "component" | fzf)

# Search for TODOs
rg "TODO|FIXME" -C 2

# Run tests
npm test

# View logs with syntax highlighting
tail -f app.log | batcat -l log
```

### System Administration

```bash
# Monitor system
btop

# Find large files
fd -t f -x du -h {} | sort -rh | head -20

# Search logs
rg -i "error" /var/log/*.log

# Check running services
systemctl list-units --type=service --state=running | fzf
```

### Docker Workflow

```bash
# List containers
dps

# Follow logs
docker logs -f $(docker ps | fzf | awk '{print $1}')

# Execute into container
docker exec -it $(docker ps | fzf | awk '{print $1}') bash

# Clean up
docker system prune -af
```

## 🔨 Customization

### Change Theme

Oh-My-Zsh has 100+ themes. Edit `~/.zshrc`:

```bash
# Current
ZSH_THEME=""  # Using Starship

# Popular alternatives
ZSH_THEME="robbyrussell"  # Default
ZSH_THEME="agnoster"      # Powerline style
ZSH_THEME="powerlevel10k/powerlevel10k"  # Most popular
```

### Add More Plugins

Edit `~/.zshrc`:

```bash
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
    # Add more:
    kubectl          # Kubernetes
    terraform        # Terraform
    aws              # AWS CLI
    golang           # Go
    rust             # Rust
)
```

Install plugin:
```bash
git clone https://github.com/[plugin-repo] ~/.oh-my-zsh/custom/plugins/[plugin-name]
```

### Custom Functions

Add to `~/.zshrc`:

```bash
# Quick note taking
note() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $*" >> ~/notes.txt
}

# Extract any archive
extract() {
    if [ -f $1 ]; then
        case $1 in
            *.tar.bz2)   tar xjf $1     ;;
            *.tar.gz)    tar xzf $1     ;;
            *.bz2)       bunzip2 $1     ;;
            *.rar)       unrar x $1     ;;
            *.gz)        gunzip $1      ;;
            *.tar)       tar xf $1      ;;
            *.zip)       unzip $1       ;;
            *)           echo "'$1' cannot be extracted" ;;
        esac
    fi
}

# Create directory and cd into it
mkcd() {
    mkdir -p "$1" && cd "$1"
}

# Git commit with conventional commits
gcm() {
    git commit -m "$1: $2"
}
# Usage: gcm feat "add new feature"
```

## 📚 Learning Resources

### Zsh
- [Zsh Documentation](https://zsh.sourceforge.io/Doc/)
- [Oh-My-Zsh Wiki](https://github.com/ohmyzsh/ohmyzsh/wiki)
- [Awesome Zsh Plugins](https://github.com/unixorn/awesome-zsh-plugins)

### Starship
- [Starship Documentation](https://starship.rs/)
- [Starship Config](https://starship.rs/config/)
- [Nerd Fonts](https://www.nerdfonts.com/) - For icons

### Modern CLI Tools
- [bat](https://github.com/sharkdp/bat)
- [exa](https://github.com/ogham/exa)
- [ripgrep](https://github.com/BurntSushi/ripgrep)
- [fd](https://github.com/sharkdp/fd)
- [fzf](https://github.com/junegunn/fzf)
- [btop](https://github.com/aristocratos/btop)

## 🎨 Fonts

For best icon support, install a Nerd Font:

```bash
# Download and install
mkdir -p ~/.local/share/fonts
cd ~/.local/share/fonts

# Get JetBrainsMono Nerd Font
wget https://github.com/ryanoasis/nerd-fonts/releases/download/v3.0.2/JetBrainsMono.zip
unzip JetBrainsMono.zip
rm JetBrainsMono.zip

# Refresh font cache
fc-cache -fv

# Set in terminal preferences
# Terminal > Preferences > Profile > Text > Font > JetBrainsMono Nerd Font
```

## 🔧 Troubleshooting

### Plugins not loading
```bash
# Ensure plugins are installed
ls ~/.oh-my-zsh/custom/plugins

# Reload Zsh
source ~/.zshrc

# Check for errors
zsh -xv
```

### Icons not showing
```bash
# Install Nerd Font (see above)
# Set in terminal emulator preferences
```

### Slow startup
```bash
# Profile startup time
time zsh -i -c exit

# Disable heavy plugins
# Edit ~/.zshrc and remove plugins from plugins=()

# Use lazy loading for nvm, rvm, etc.
```

### Command not found
```bash
# Ensure path includes modern tools
echo $PATH

# Add to ~/.zshrc if needed
export PATH="$HOME/.local/bin:$PATH"
```

---

**Result:** A modern, beautiful, and productive terminal! 🚀
