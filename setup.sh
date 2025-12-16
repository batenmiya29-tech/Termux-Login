#!/data/data/com.termux/files/usr/bin/bash

#═══════════════════════════════════════════════════════════════════════════════
#                         NATION OF SAVIORS - SETUP
#                            Created By NEMESIS
#═══════════════════════════════════════════════════════════════════════════════

# ─────────────────────────────────────────────────────────────────────────────
#                              COLOR DEFINITIONS
# ─────────────────────────────────────────────────────────────────────────────
R='\e[1;31m'        # Red
G='\e[1;32m'        # Green
Y='\e[1;33m'        # Yellow
B='\e[1;34m'        # Blue
P='\e[1;35m'        # Purple
C='\e[1;36m'        # Cyan
W='\e[1;37m'        # White
GOLD='\e[38;5;220m' # Gold
N='\e[0m'           # Reset

# ─────────────────────────────────────────────────────────────────────────────
#                              VARIABLES
# ─────────────────────────────────────────────────────────────────────────────
TOOL_DIR="$HOME/Termux-Login"
SUCCESS_COUNT=0
FAIL_COUNT=0

# ─────────────────────────────────────────────────────────────────────────────
#                              FUNCTIONS
# ─────────────────────────────────────────────────────────────────────────────

# Print banner
print_banner() {
    clear
    echo -e "${C}"
    cat << "BANNER"
    
    ╔═══════════════════════════════════════════════════════════════╗
    ║                                                               ║
    ║   ███╗   ██╗ █████╗ ████████╗██╗ ██████╗ ███╗   ██╗           ║
    ║   ████╗  ██║██╔══██╗╚══██╔══╝██║██╔═══██╗████╗  ██║           ║
    ║   ██╔██╗ ██║███████║   ██║   ██║██║   ██║██╔██╗ ██║           ║
    ║   ██║╚██╗██║██╔══██║   ██║   ██║██║   ██║██║╚██╗██║           ║
    ║   ██║ ╚████║██║  ██║   ██║   ██║╚██████╔╝██║ ╚████║           ║
    ║   ╚═╝  ╚═══╝╚═╝  ╚═╝   ╚═╝   ╚═╝ ╚═════╝ ╚═╝  ╚═══╝           ║
    ║                                                               ║
    ║              ⚙️  SETUP & INSTALLATION  ⚙️                      ║
    ║                                                               ║
    ╚═══════════════════════════════════════════════════════════════╝
BANNER
    echo -e "${N}"
}

# Print section header
print_header() {
    echo
    echo -e "${G}    ╔═══════════════════════════════════════════════════════════╗${N}"
    echo -e "${G}    ║${Y}  $1${G}$(printf '%*s' $((55 - ${#1})) '')║${N}"
    echo -e "${G}    ╚═══════════════════════════════════════════════════════════╝${N}"
    echo
}

# Print status message
print_status() {
    echo -e "    ${G}[${C}*${G}]${W} $1${N}"
}

# Print success message
print_success() {
    echo -e "    ${G}[${G}✓${G}]${G} $1${N}"
    ((SUCCESS_COUNT++))
}

# Print error message
print_error() {
    echo -e "    ${R}[${R}✗${R}]${R} $1${N}"
    ((FAIL_COUNT++))
}

# Print warning message
print_warning() {
    echo -e "    ${Y}[${Y}!${Y}]${Y} $1${N}"
}

# Install package with status
install_pkg() {
    local pkg_name=$1
    local pkg_type=${2:-pkg}  # pkg or pip
    
    echo -ne "    ${G}[${Y}~${G}]${W} Installing ${C}$pkg_name${W}...${N}"
    
    if [[ "$pkg_type" == "pkg" ]]; then
        if pkg install "$pkg_name" -y > /dev/null 2>&1; then
            echo -e "\r    ${G}[${G}✓${G}]${W} Installed ${C}$pkg_name${W}                    ${N}"
            ((SUCCESS_COUNT++))
            return 0
        else
            echo -e "\r    ${R}[${R}✗${R}]${W} Failed to install ${C}$pkg_name${W}           ${N}"
            ((FAIL_COUNT++))
            return 1
        fi
    elif [[ "$pkg_type" == "pip" ]]; then
        if pip install "$pkg_name" > /dev/null 2>&1; then
            echo -e "\r    ${G}[${G}✓${G}]${W} Installed ${C}$pkg_name${W}                    ${N}"
            ((SUCCESS_COUNT++))
            return 0
        else
            echo -e "\r    ${R}[${R}✗${R}]${W} Failed to install ${C}$pkg_name${W}           ${N}"
            ((FAIL_COUNT++))
            return 1
        fi
    elif [[ "$pkg_type" == "gem" ]]; then
        if gem install "$pkg_name" > /dev/null 2>&1; then
            echo -e "\r    ${G}[${G}✓${G}]${W} Installed ${C}$pkg_name${W}                    ${N}"
            ((SUCCESS_COUNT++))
            return 0
        else
            echo -e "\r    ${R}[${R}✗${R}]${W} Failed to install ${C}$pkg_name${W}           ${N}"
            ((FAIL_COUNT++))
            return 1
        fi
    fi
}

# Progress bar
show_progress() {
    local current=$1
    local total=$2
    local width=40
    local percent=$((current * 100 / total))
    local filled=$((current * width / total))
    local empty=$((width - filled))
    
    printf "\r    ${G}[${C}"
    for ((i=0; i<filled; i++)); do printf "█"; done
    for ((i=0; i<empty; i++)); do printf "░"; done
    printf "${G}]${W} %3d%%${N}" $percent
}

# ─────────────────────────────────────────────────────────────────────────────
#                              MAIN SETUP
# ─────────────────────────────────────────────────────────────────────────────

# Clear screen and show banner
print_banner

# Check if running in Termux
if [[ ! -d "/data/data/com.termux" ]]; then
    print_error "This script must be run in Termux!"
    exit 1
fi

# ═══════════════════════════════════════════════════════════════════════════
#                         STORAGE PERMISSION
# ═══════════════════════════════════════════════════════════════════════════
print_header "📁 Setting Up Storage Permission"

print_status "Requesting storage access..."
termux-setup-storage
sleep 2
print_success "Storage permission requested"

# ═══════════════════════════════════════════════════════════════════════════
#                         UPDATE REPOSITORIES
# ═══════════════════════════════════════════════════════════════════════════
print_header "🔄 Updating Package Repositories"

print_status "Updating package lists..."
if pkg update -y > /dev/null 2>&1; then
    print_success "Package lists updated"
else
    print_warning "Update had some issues, continuing..."
fi

print_status "Upgrading installed packages..."
if pkg upgrade -y > /dev/null 2>&1; then
    print_success "Packages upgraded"
else
    print_warning "Upgrade had some issues, continuing..."
fi

# ═══════════════════════════════════════════════════════════════════════════
#                         INSTALL PACKAGES
# ═══════════════════════════════════════════════════════════════════════════
print_header "📦 Installing Required Packages"

# Package list
PKG_PACKAGES=(
    "python"
    "pv"
    "cmatrix"
    "figlet"
    "ruby"
    "mpv"
    "termux-api"
    "toilet"
    "cowsay"
    "git"
)

# Install pkg packages
echo -e "    ${W}Installing system packages...${N}"
echo
for pkg in "${PKG_PACKAGES[@]}"; do
    install_pkg "$pkg" "pkg"
done

echo
echo -e "    ${W}Installing Python packages...${N}"
echo

# Python packages (removed 'random' as it's built-in)
PIP_PACKAGES=(
    "requests"
    "colorama"
)

for pkg in "${PIP_PACKAGES[@]}"; do
    install_pkg "$pkg" "pip"
done

echo
echo -e "    ${W}Installing Ruby gems...${N}"
echo

# Ruby gems
install_pkg "lolcat" "gem"

# ═══════════════════════════════════════════════════════════════════════════
#                         SETUP DIRECTORIES
# ═══════════════════════════════════════════════════════════════════════════
print_header "📂 Setting Up Directories"

# Check if Termux-Login directory exists
if [[ ! -d "$TOOL_DIR" ]]; then
    print_error "Termux-Login directory not found!"
    print_status "Please make sure you cloned the repository first."
    exit 1
fi

cd "$TOOL_DIR" || exit 1
print_success "Changed to Termux-Login directory"

# Create Song directory
if [[ ! -d "$TOOL_DIR/Song" ]]; then
    mkdir -p "$TOOL_DIR/Song"
    print_success "Created Song directory"
else
    print_warning "Song directory already exists"
fi

# Create NETWORK directory
if [[ ! -d "$TOOL_DIR/NETWORK" ]]; then
    mkdir -p "$TOOL_DIR/NETWORK"
    print_success "Created NETWORK directory"
else
    print_warning "NETWORK directory already exists"
fi

# ═══════════════════════════════════════════════════════════════════════════
#                         MOVE FILES
# ═══════════════════════════════════════════════════════════════════════════
print_header "📋 Organizing Files"

# Move sound files to Song directory
SOUND_FILES=("Access-Granted.mp3" "Jarvis2.mp3" "JARVIS.mp3" "sound_effect.py")
for file in "${SOUND_FILES[@]}"; do
    if [[ -f "$TOOL_DIR/$file" ]]; then
        mv "$TOOL_DIR/$file" "$TOOL_DIR/Song/" 2>/dev/null
        print_success "Moved $file to Song/"
    fi
done

# Move network.py to NETWORK directory
if [[ -f "$TOOL_DIR/network.py" ]]; then
    mv "$TOOL_DIR/network.py" "$TOOL_DIR/NETWORK/"
    print_success "Moved network.py to NETWORK/"
fi

# ═══════════════════════════════════════════════════════════════════════════
#                         SET PERMISSIONS
# ═══════════════════════════════════════════════════════════════════════════
print_header "🔐 Setting Permissions"

# Make scripts executable
SCRIPTS=("login.sh" "delete.sh" "setup.sh" "banner.sh")
for script in "${SCRIPTS[@]}"; do
    if [[ -f "$TOOL_DIR/$script" ]]; then
        chmod +x "$TOOL_DIR/$script"
        print_success "Made $script executable"
    fi
done

# Also for files in subdirectories
if [[ -f "$TOOL_DIR/Song/sound_effect.py" ]]; then
    chmod +x "$TOOL_DIR/Song/sound_effect.py"
    print_success "Made sound_effect.py executable"
fi

if [[ -f "$TOOL_DIR/NETWORK/network.py" ]]; then
    chmod +x "$TOOL_DIR/NETWORK/network.py"
    print_success "Made network.py executable"
fi

# ═══════════════════════════════════════════════════════════════════════════
#                         COPY LOGIN SCRIPT
# ═══════════════════════════════════════════════════════════════════════════
print_header "⚙️  Configuring Login System"

if [[ -f "$TOOL_DIR/login.sh" ]]; then
    cp "$TOOL_DIR/login.sh" "$PREFIX/etc/"
    print_success "Copied login.sh to system directory"
else
    print_error "login.sh not found!"
fi

# ═══════════════════════════════════════════════════════════════════════════
#                         INSTALLATION COMPLETE
# ═══════════════════════════════════════════════════════════════════════════
echo
echo -e "${G}    ╔═══════════════════════════════════════════════════════════╗${N}"
echo -e "${G}    ║                                                           ║${N}"
echo -e "${G}    ║        ${GOLD}✨ INSTALLATION COMPLETED SUCCESSFULLY ✨${G}         ║${N}"
echo -e "${G}    ║                                                           ║${N}"
echo -e "${G}    ╚═══════════════════════════════════════════════════════════╝${N}"
echo

# Stats
echo -e "${G}    ┌───────────────────────────────────────────────────────────┐${N}"
echo -e "${G}    │${C}                    📊 INSTALLATION STATS                  ${G}│${N}"
echo -e "${G}    ├───────────────────────────────────────────────────────────┤${N}"
echo -e "${G}    │                                                           │${N}"
echo -e "${G}    │${W}       Successful installations  ${G}: ${G}$SUCCESS_COUNT${G}                      │${N}"
echo -e "${G}    │${W}       Failed installations      ${G}: ${R}$FAIL_COUNT${G}                       │${N}"
echo -e "${G}    │                                                           │${N}"
echo -e "${G}    └───────────────────────────────────────────────────────────┘${N}"

echo
echo -e "${C}    ═══════════════════════════════════════════════════════════${N}"
echo -e "${W}                 ░▒▓█ ${GOLD}NATION OF SAVIORS${W} █▓▒░${N}"
echo -e "${W}                     ${C}Powered By ${Y}NEMESIS${N}"
echo -e "${C}    ═══════════════════════════════════════════════════════════${N}"
echo

# Ask to run login script
echo -e "    ${Y}Starting login setup in 3 seconds...${N}"
sleep 3

# Run login script
cd "$TOOL_DIR" || exit 1
bash login.sh
