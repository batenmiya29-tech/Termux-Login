#!/usr/bin/bash

#═══════════════════════════════════════════════════════════════════════════════
#                         NATION OF SAVIORS - LOGIN SYSTEM
#                              Created By NEMESIS
#═══════════════════════════════════════════════════════════════════════════════

# Colors
R='\e[1;31m'
G='\e[1;32m'
Y='\e[1;33m'
C='\e[1;36m'
W='\e[1;37m'
O='\e[38;5;208m'
GOLD='\e[38;5;220m'
N='\e[0m'

# Configuration
TOOL_DIR="$HOME/Termux-Login"
SOUND_DIR="$TOOL_DIR/Song"
CONFIG_DIR="$HOME/.termux_login"
CREDENTIALS_FILE="$CONFIG_DIR/.credentials"
MAX_ATTEMPTS=3

# ═══════════════════════════════════════════════════════════════════════════
#                    🔊 CUSTOM AUDIO FILES CONFIGURATION
# ═══════════════════════════════════════════════════════════════════════════
SOUND_LOGIN_SUCCESS="Bangla.mp3"      # ✅ Plays on successful login
SOUND_STARTUP="Bangla2.mp3"           # 🚀 Plays on Termux startup  
SOUND_ACCESS_DENIED="Firse.mp3"       # ❌ Plays on wrong password

mkdir -p "$CONFIG_DIR"

# Audio player detection
detect_player() {
    if command -v mpv &> /dev/null; then
        echo "mpv --no-video --really-quiet"
    elif command -v play-audio &> /dev/null; then
        echo "play-audio"
    elif command -v termux-media-player &> /dev/null; then
        echo "termux-media-player play"
    else
        echo ""
    fi
}

AUDIO_PLAYER=$(detect_player)

# Play sound function
play_sound() {
    local sound="$1"
    [[ -z "$AUDIO_PLAYER" ]] && return
    local full_path=""
    [[ -f "$SOUND_DIR/$sound" ]] && full_path="$SOUND_DIR/$sound"
    [[ -f "$TOOL_DIR/Song/$sound" ]] && full_path="$TOOL_DIR/Song/$sound"
    [[ -n "$full_path" ]] && $AUDIO_PLAYER "$full_path" 2>/dev/null &
}

# Spinner animation
spinner() {
    local chars="⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏"
    for ((i=0; i<$1; i++)); do
        for ((j=0; j<${#chars}; j++)); do
            echo -ne "\r    ${G}[${Y}${chars:$j:1}${G}]${W} $2${N}  "
            sleep 0.08
        done
    done
}

# Loading bar
loading_bar() {
    local width=30
    for ((i=0; i<=width; i++)); do
        printf "\r    ${G}[${C}"
        for ((j=0; j<i; j++)); do printf "█"; done
        for ((j=i; j<width; j++)); do printf "░"; done
        printf "${G}]${W} %3d%% ${Y}$1${N}" $((i * 100 / width))
        sleep 0.02
    done
    echo
}

# Hash password
hash_password() {
    echo -n "$1" | base64 | rev
}

clear

# Play startup sound
play_sound "$SOUND_STARTUP"

# Run banner
[[ -f "$TOOL_DIR/banner.sh" ]] && bash "$TOOL_DIR/banner.sh"

echo
echo -e "${G}    ┌───────────────────────────────────────────────────────────┐${N}"
echo -e "${G}    │${W}            🔐 Create Your Login Credentials              ${G}│${N}"
echo -e "${G}    └───────────────────────────────────────────────────────────┘${N}"
echo

# Username input
while true; do
    echo -ne "    ${G}[${Y}?${G}]${W} Enter ${Y}Username${W} (min 4 chars) : ${C}"
    read username
    [[ ${#username} -ge 4 ]] && break
    echo -e "    ${R}[✗]${W} Username must be at least 4 characters!${N}"
done

# Password input
while true; do
    echo -ne "    ${G}[${Y}?${G}]${W} Enter ${Y}Password${W} (min 6 chars) : ${C}"
    read -s password
    echo
    if [[ ${#password} -ge 6 ]]; then
        echo -ne "    ${G}[${Y}?${G}]${W} Confirm ${Y}Password${W}            : ${C}"
        read -s password_confirm
        echo
        [[ "$password" == "$password_confirm" ]] && break
        echo -e "    ${R}[✗]${W} Passwords do not match!${N}"
    else
        echo -e "    ${R}[✗]${W} Password must be at least 6 characters!${N}"
    fi
done

echo
echo -ne "    ${G}[${Y}?${G}]${W} Enter Your ${O}Nickname${W}          : ${Y}"
read names
echo -e "${N}"

# Save credentials
hashed_password=$(hash_password "$password")
echo "$username:$hashed_password:$names" > "$CREDENTIALS_FILE"
chmod 600 "$CREDENTIALS_FILE"

loading_bar "Saving credentials"
loading_bar "Configuring system"
spinner 15 "Finalizing setup"
echo -e "\r    ${G}[${G}✓${G}]${W} Setup complete!                    ${N}"
sleep 1

# Configure bash.bashrc
cd "$HOME/../usr/etc" || cd "$PREFIX/etc" || exit 1
[[ -f motd ]] && mv motd motd.bak 2>/dev/null
[[ -f bash.bashrc ]] && cp bash.bashrc bash.bashrc.bak 2>/dev/null

cat > bash.bashrc << 'BASHRC'
#!/usr/bin/bash
trap '' 2

R='\e[1;31m'; G='\e[1;32m'; Y='\e[1;33m'; C='\e[1;36m'; W='\e[1;37m'; GOLD='\e[38;5;220m'; N='\e[0m'

CONFIG_DIR="$HOME/.termux_login"
CREDENTIALS_FILE="$CONFIG_DIR/.credentials"
TOOL_DIR="$HOME/Termux-Login"
SOUND_DIR="$TOOL_DIR/Song"
MAX_ATTEMPTS=3
attempts=0

# 🔊 AUDIO FILES
SOUND_LOGIN_SUCCESS="Bangla.mp3"
SOUND_STARTUP="Bangla2.mp3"
SOUND_ACCESS_DENIED="Firse.mp3"

detect_player() {
    command -v mpv &>/dev/null && echo "mpv --no-video --really-quiet" && return
    command -v play-audio &>/dev/null && echo "play-audio" && return
    command -v termux-media-player &>/dev/null && echo "termux-media-player play" && return
    echo ""
}
AUDIO_PLAYER=$(detect_player)

play_sound() {
    [[ -z "$AUDIO_PLAYER" ]] && return
    [[ -f "$SOUND_DIR/$1" ]] && $AUDIO_PLAYER "$SOUND_DIR/$1" 2>/dev/null &
}

spinner() {
    local chars="⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏"
    for ((i=0; i<$1; i++)); do
        for ((j=0; j<${#chars}; j++)); do
            echo -ne "\r    ${G}[${Y}${chars:$j:1}${G}]${W} $2${N}  "
            sleep 0.08
        done
    done
}

clear

# 🔊 STARTUP SOUND
play_sound "$SOUND_STARTUP"

echo -e "${C}
    ╔═══════════════════════════════════════════════════════════════════════╗
    ║                                                                       ║
    ║   ███╗   ██╗ █████╗ ████████╗██╗ ██████╗ ███╗   ██╗                   ║
    ║   ████╗  ██║██╔══██╗╚══██╔══╝██║██╔═══██╗████╗  ██║                   ║
    ║   ██╔██╗ ██║███████║   ██║   ██║██║   ██║██╔██╗ ██║                   ║
    ║   ██║╚██╗██║██╔══██║   ██║   ██║██║   ██║██║╚██╗██║                   ║
    ║   ██║ ╚████║██║  ██║   ██║   ██║╚██████╔╝██║ ╚████║                   ║
    ║   ╚═╝  ╚═══╝╚═╝  ╚═╝   ╚═╝   ╚═╝ ╚═════╝ ╚═╝  ╚═══╝                   ║
    ║                                                                       ║
    ║          ░▒▓█ OF SAVIORS █▓▒░  🔐 SECURE LOGIN                        ║
    ╚═══════════════════════════════════════════════════════════════════════╝
${N}"

echo -e "${G}    ┌───────────────────────────────────────────────────────────┐${N}"
echo -e "${G}    │${W}            🔐 Please Login To Continue                   ${G}│${N}"
echo -e "${G}    └───────────────────────────────────────────────────────────┘${N}"
echo

while [[ $attempts -lt $MAX_ATTEMPTS ]]; do
    echo -e "    ${Y}Attempts remaining: ${W}$((MAX_ATTEMPTS - attempts))${N}"
    echo
    echo -ne "    ${G}[${R}◉${G}]${W} USERNAME ${G}➤ ${Y}"
    read user
    echo -ne "    ${G}[${R}◉${G}]${W} PASSWORD ${G}➤ ${Y}"
    read -s pass
    echo; echo
    
    hashed_input=$(echo -n "$pass" | base64 | rev)
    
    if [[ -f "$CREDENTIALS_FILE" ]]; then
        stored_user=$(cut -d: -f1 "$CREDENTIALS_FILE")
        stored_pass=$(cut -d: -f2 "$CREDENTIALS_FILE")
        stored_name=$(cut -d: -f3 "$CREDENTIALS_FILE")
        
        if [[ "$user" == "$stored_user" && "$hashed_input" == "$stored_pass" ]]; then
            spinner 15 "Verifying credentials..."
            echo -e "\r    ${G}[✓]${W} Credentials verified!                  ${N}"
            sleep 0.5
            spinner 10 "Loading session..."
            echo -e "\r    ${G}[✓]${W} Session loaded!                        ${N}"
            sleep 0.5
            clear
            
            # 🔊 LOGIN SUCCESS SOUND
            play_sound "$SOUND_LOGIN_SUCCESS"
            
            echo -e "${G}
    ╔═══════════════════════════════════════════════════════════════════════╗
    ║                                                                       ║
    ║      █████╗  ██████╗ ██████╗███████╗███████╗███████╗                  ║
    ║     ██╔══██╗██╔════╝██╔════╝██╔════╝██╔════╝██╔════╝                  ║
    ║     ███████║██║     ██║     █████╗  ███████╗███████╗                  ║
    ║     ██╔══██║██║     ██║     ██╔══╝  ╚════██║╚════██║                  ║
    ║     ██║  ██║╚██████╗╚██████╗███████╗███████║███████║                  ║
    ║     ╚═╝  ╚═╝ ╚═════╝ ╚═════╝╚══════╝╚══════╝╚══════╝                  ║
    ║                                                                       ║
    ║      ██████╗ ██████╗  █████╗ ███╗   ██╗████████╗███████╗██████╗       ║
    ║     ██╔════╝ ██╔══██╗██╔══██╗████╗  ██║╚══██╔══╝██╔════╝██╔══██╗      ║
    ║     ██║  ███╗██████╔╝███████║██╔██╗ ██║   ██║   █████╗  ██║  ██║      ║
    ║     ██║   ██║██╔══██╗██╔══██║██║╚██╗██║   ██║   ██╔══╝  ██║  ██║      ║
    ║     ╚██████╔╝██║  ██║██║  ██║██║ ╚████║   ██║   ███████╗██████╔╝      ║
    ║      ╚═════╝ ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═══╝   ╚═╝   ╚══════╝╚═════╝       ║
    ║                                                                       ║
    ║                    ✨ WELCOME BACK ✨                                 ║
    ╚═══════════════════════════════════════════════════════════════════════╝
${N}"
            sleep 2
            clear
            
            echo -e "${C}
    ╔═══════════════════════════════════════════════════════════════════════╗
    ║   ███╗   ██╗ █████╗ ████████╗██╗ ██████╗ ███╗   ██╗                   ║
    ║   ████╗  ██║██╔══██╗╚══██╔══╝██║██╔═══██╗████╗  ██║                   ║
    ║   ██╔██╗ ██║███████║   ██║   ██║██║   ██║██╔██╗ ██║                   ║
    ║   ██║╚██╗██║██╔══██║   ██║   ██║██║   ██║██║╚██╗██║                   ║
    ║   ██║ ╚████║██║  ██║   ██║   ██║╚██████╔╝██║ ╚████║                   ║
    ║   ╚═╝  ╚═══╝╚═╝  ╚═╝   ╚═╝   ╚═╝ ╚═════╝ ╚═╝  ╚═══╝                   ║
    ║                        OF SAVIORS                                     ║
    ║                   ✨ Powered By NEMESIS ✨                            ║
    ╚═══════════════════════════════════════════════════════════════════════╝
${N}"
            echo -e "${G}    ┌───────────────────────────────────────────────────────────┐${N}"
            echo -e "${G}    │${C}                    📊 SYSTEM INFO                        ${G}│${N}"
            echo -e "${G}    ├───────────────────────────────────────────────────────────┤${N}"
            echo -e "${G}    │${W}       Date      ${G}:${Y}  $(date '+%A, %d %B %Y')${G}              │${N}"
            echo -e "${G}    │${W}       Time      ${G}:${Y}  $(date '+%I:%M:%S %p')${G}                        │${N}"
            echo -e "${G}    │${W}       User      ${G}:${C}  $stored_name${G}                              │${N}"
            echo -e "${G}    └───────────────────────────────────────────────────────────┘${N}"
            
            [[ -f "$TOOL_DIR/NETWORK/network.py" ]] && python "$TOOL_DIR/NETWORK/network.py" 2>/dev/null
            
            echo -e "${C}    ═══════════════════════════════════════════════════════════${N}"
            echo
            
BASHRC

cat >> bash.bashrc << BASHRC_END
            PS1='\[\e[1;32m\]┌─[\[\e[1;37m\]\T\[\e[1;32m\]]─────[\[\e[1;33m\]$names\[\e[1;32m\]]───[\[\e[38;5;209m\]\#\[\e[1;32m\]]
│
└─[\[\e[1;33m\]\W\[\e[1;32m\]]────►\[\e[1;33m\] '
            cd "\$HOME"
            trap 2
            return
        fi
    fi
    
    ((attempts++))
    
    # 🔊 ACCESS DENIED SOUND
    play_sound "\$SOUND_ACCESS_DENIED"
    
    echo -e "${R}
    ╔═══════════════════════════════════════════════════════════════════════╗
    ║                    ⛔ ACCESS DENIED ⛔                                ║
    ║                                                                       ║
    ║              Wrong Username or Password!                              ║
    ║              Please try again...                                      ║
    ╚═══════════════════════════════════════════════════════════════════════╝
${N}"
    sleep 2
    
    if [[ \$attempts -ge \$MAX_ATTEMPTS ]]; then
        echo -e "${R}    [✗] Maximum attempts reached!${N}"
        sleep 1
        cmatrix -L 2>/dev/null || cmatrix 2>/dev/null || sleep 5
        clear
        exit 1
    fi
    clear
    
    play_sound "\$SOUND_STARTUP"
    
    echo -e "${C}
    ╔═══════════════════════════════════════════════════════════════════════╗
    ║   ███╗   ██╗ █████╗ ████████╗██╗ ██████╗ ███╗   ██╗                   ║
    ║   ████╗  ██║██╔══██╗╚══██╔══╝██║██╔═══██╗████╗  ██║                   ║
    ║   ██╔██╗ ██║███████║   ██║   ██║██║   ██║██╔██╗ ██║                   ║
    ║   ██║╚██╗██║██╔══██║   ██║   ██║██║   ██║██║╚██╗██║                   ║
    ║   ██║ ╚████║██║  ██║   ██║   ██║╚██████╔╝██║ ╚████║                   ║
    ║   ╚═╝  ╚═══╝╚═╝  ╚═╝   ╚═╝   ╚═╝ ╚═════╝ ╚═╝  ╚═══╝                   ║
    ║          ░▒▓█ OF SAVIORS █▓▒░  🔐 SECURE LOGIN                        ║
    ╚═══════════════════════════════════════════════════════════════════════╝
${N}"
    echo -e "${G}    ┌───────────────────────────────────────────────────────────┐${N}"
    echo -e "${G}    │${W}            🔐 Please Login To Continue                   ${G}│${N}"
    echo -e "${G}    └───────────────────────────────────────────────────────────┘${N}"
    echo
done
trap 2
BASHRC_END

echo
echo -e "${G}    ╔═══════════════════════════════════════════════════════════╗${N}"
echo -e "${G}    ║${W}           ✨ SETUP COMPLETED SUCCESSFULLY ✨              ${G}║${N}"
echo -e "${G}    ╚═══════════════════════════════════════════════════════════╝${N}"
echo

play_sound "$SOUND_LOGIN_SUCCESS"

echo -e "${G}    ┌───────────────────────────────────────────────────────────┐${N}"
echo -e "${G}    │${W}       Your Termux Login System is now ${G}ACTIVE${W}!           ${G}│${N}"
echo -e "${G}    │${Y}       Please ${R}EXIT${Y} Termux and ${G}LOGIN${Y} again.               ${G}│${N}"
echo -e "${G}    └───────────────────────────────────────────────────────────┘${N}"
echo
echo -e "${Y}    ┌───────────────────────────────────────────────────────────┐${N}"
echo -e "${Y}    │${W}                   🔊 YOUR AUDIO FILES:                    ${Y}│${N}"
echo -e "${Y}    ├───────────────────────────────────────────────────────────┤${N}"
echo -e "${Y}    │${W}   ✅ Login Success  ${G}: ${C}Bangla.mp3                       ${Y}│${N}"
echo -e "${Y}    │${W}   🚀 Startup Sound  ${G}: ${C}Bangla2.mp3                      ${Y}│${N}"
echo -e "${Y}    │${W}   ❌ Access Denied  ${G}: ${C}Firse.mp3                        ${Y}│${N}"
echo -e "${Y}    └───────────────────────────────────────────────────────────┘${N}"
echo
echo -e "${C}    ═══════════════════════════════════════════════════════════${N}"
echo -e "${W}                 ░▒▓█ ${GOLD}NATION OF SAVIORS${W} █▓▒░${N}"
echo -e "${W}                     ${C}Powered By ${Y}NEMESIS${N}"
echo -e "${C}    ═══════════════════════════════════════════════════════════${N}"
echo
