#!/data/data/com.termux/files/usr/bin/bash
#
# ============================================================
#  NIGHTFALL — a custom Termux theme installer  (remastered)
#  Dark navy palette, colorful ASCII greeting, starship prompt,
#  neon lock screen, spinners, and quality-of-life CLI upgrades.
# ============================================================

set -e

# make sure emoji / wide-unicode width math below works correctly
export LC_ALL="${LC_ALL:-C.UTF-8}"
export LANG="${LANG:-C.UTF-8}"

# ---------- palette ----------
C_RESET="\033[0m"
C_BOLD="\033[1m"
C_CYAN="\033[38;5;80m"
C_MAGENTA="\033[38;5;176m"
C_YELLOW="\033[38;5;222m"
C_GREEN="\033[38;5;150m"
C_ORANGE="\033[38;5;214m"
C_PINK="\033[38;5;201m"
C_RED="\033[38;5;204m"
C_DIM="\033[2m"

TOTAL_STEPS=8
STEP_N=0

step()  { STEP_N=$((STEP_N+1)); echo -e "${C_ORANGE}[${STEP_N}/${TOTAL_STEPS}]${C_RESET} ${C_CYAN}▸${C_RESET} $1"; }
ok()    { echo -e "   ${C_GREEN}✔${C_RESET} $1"; }
warn()  { echo -e "   ${C_YELLOW}!${C_RESET} $1"; }

# spinner for anything that runs in the background — keeps long
# operations (pkg update, git clone, curl) from looking like a freeze
spin() {
  local pid=$1 msg=$2
  local frames='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏'
  local i=0
  tput civis 2>/dev/null || true
  while kill -0 "$pid" 2>/dev/null; do
    i=$(( (i + 1) % ${#frames} ))
    printf "\r   ${C_MAGENTA}%s${C_RESET} %s" "${frames:$i:1}" "$msg"
    sleep 0.08
  done
  wait "$pid"
  local status=$?
  tput cnorm 2>/dev/null || true
  printf "\r\033[K"
  if [ $status -eq 0 ]; then
    ok "$msg"
  else
    warn "$msg — something went wrong, check the log: $NIGHTFALL_LOG"
  fi
  return $status
}

NIGHTFALL_LOG_DIR="${PREFIX:-$HOME/.termux}/tmp"
mkdir -p "$NIGHTFALL_LOG_DIR" 2>/dev/null || NIGHTFALL_LOG_DIR="$HOME/.termux"
NIGHTFALL_LOG="$NIGHTFALL_LOG_DIR/nightfall-last.log"

run_spun() {
  # run_spun "label" cmd args...
  local msg=$1; shift
  ("$@") >"$NIGHTFALL_LOG" 2>&1 &
  spin $! "$msg"
}

# ---------- display-width helper ----------
# Bash's ${#text} counts *characters*, but emoji (🔒 🔑 ✨...) render as
# 2 terminal columns wide even though they're 1 character. Using the
# raw character count to pad a box border makes the right-hand border
# land one column short for every emoji in the line. This measures the
# real on-screen width instead, so borders line up.
dwidth() {
  local str="$1" width=0 i char cp
  local len=${#str}
  for (( i = 0; i < len; i++ )); do
    char="${str:i:1}"
    cp=$(printf '%d' "'$char" 2>/dev/null) || cp=0
    if [ "$cp" -ge 127744 ] 2>/dev/null; then
      width=$((width + 2))
    else
      width=$((width + 1))
    fi
  done
  echo "$width"
}

center_line() {
  # center_line width text color [border_color]
  local width="$1" text="$2" color="$3" border="${4:-$C_ORANGE}"
  local tw pad_total pad_left pad_right
  tw=$(dwidth "$text")
  pad_total=$(( width - tw ))
  (( pad_total < 0 )) && pad_total=0
  pad_left=$(( pad_total / 2 ))
  pad_right=$(( pad_total - pad_left ))
  printf "${border}║${C_RESET}%*s${color}%s${C_RESET}%*s${border}║${C_RESET}\033[K\n" "$pad_left" "" "$text" "$pad_right" ""
}

banner() {
  clear
  local width=42
  local rule
  rule=$(printf '═%.0s' $(seq 1 "$width"))
  echo -e "${C_ORANGE}╔${rule}╗${C_RESET}\033[K"
  center_line "$width" "N I G H T F A L L" "${C_BOLD}${C_CYAN}"
  center_line "$width" "a dark terminal theme for Termux" "$C_DIM"
  echo -e "${C_ORANGE}╠${rule}╣${C_RESET}\033[K"
  center_line "$width" "by AldX  ·  remastered" "$C_PINK"
  echo -e "${C_ORANGE}╚${rule}╝${C_RESET}\033[K"
  echo ""
}

# rounded neon box for interactive prompts (setup-time only)
box_line() {
  local width="$1" text="$2" color="$3"
  local tw pad_total pad_left pad_right
  tw=$(dwidth "$text")
  pad_total=$(( width - tw ))
  (( pad_total < 0 )) && pad_total=0
  pad_left=$(( pad_total / 2 ))
  pad_right=$(( pad_total - pad_left ))
  printf "${C_MAGENTA}│${C_RESET}%*s${color}%s${C_RESET}%*s${C_MAGENTA}│${C_RESET}\033[K\n" "$pad_left" "" "$text" "$pad_right" ""
}
box_open()  { local w="$1"; printf "${C_MAGENTA}╭%s╮${C_RESET}\033[K\n" "$(printf '─%.0s' $(seq 1 "$w"))"; }
box_close() { local w="$1"; printf "${C_MAGENTA}╰%s╯${C_RESET}\033[K\n" "$(printf '─%.0s' $(seq 1 "$w"))"; }

# renders a box whose width auto-fits its longest line, so long
# sentences never overflow past the border (this was the bug in the
# final "Nightfall installed!" summary box)
render_box() {
  # render_box border_color line1 line2 ... where each line is "text|color" or "---" for a divider
  local border="$1"; shift
  local -a entries=("$@")
  local w=0 entry text tw
  for entry in "${entries[@]}"; do
    [ "$entry" = "---" ] && continue
    text="${entry%%|*}"
    tw=$(dwidth "$text")
    (( tw > w )) && w=$tw
  done
  w=$(( w + 4 ))
  (( w < 42 )) && w=42
  local rule
  rule=$(printf '═%.0s' $(seq 1 "$w"))
  echo -e "${border}╔${rule}╗${C_RESET}\033[K"
  for entry in "${entries[@]}"; do
    if [ "$entry" = "---" ]; then
      echo -e "${border}╠${rule}╣${C_RESET}\033[K"
    else
      text="${entry%%|*}"
      local color="${entry#*|}"
      center_line "$w" "$text" "$color" "$border"
    fi
  done
  echo -e "${border}╚${rule}╝${C_RESET}\033[K"
}

banner
sleep 0.3

# ---------- 1. packages ----------
step "Update & upgrade packages"
run_spun "Syncing Termux repositories" pkg update -y
run_spun "Upgrading installed packages" pkg upgrade -y
run_spun "Install zsh, git, curl, wget, lsd, bat, starship, figlet" \
  pkg install -y zsh git curl wget lsd bat starship figlet coreutils
ok "All packages ready"

# zsh-autosuggestions and zsh-syntax-highlighting aren't apt packages in
# Termux — they have to be cloned directly from their repos.
step "Fetch zsh plugins (autosuggestions, syntax-highlighting)"
mkdir -p "$HOME/.termux/zsh-plugins"
if [ ! -d "$HOME/.termux/zsh-plugins/zsh-autosuggestions" ]; then
  run_spun "Clone zsh-autosuggestions" git clone --depth=1 \
    https://github.com/zsh-users/zsh-autosuggestions \
    "$HOME/.termux/zsh-plugins/zsh-autosuggestions"
else
  ok "zsh-autosuggestions already installed"
fi
if [ ! -d "$HOME/.termux/zsh-plugins/zsh-syntax-highlighting" ]; then
  run_spun "Clone zsh-syntax-highlighting" git clone --depth=1 \
    https://github.com/zsh-users/zsh-syntax-highlighting \
    "$HOME/.termux/zsh-plugins/zsh-syntax-highlighting"
else
  ok "zsh-syntax-highlighting already installed"
fi

# ---------- custom greeting name ----------
step "Configure greeting name"
box_w=44
echo ""
box_open "$box_w"
box_line "$box_w" "✨  GREETING CUSTOMIZATION  ✨" "${C_BOLD}${C_CYAN}"
box_close "$box_w"
read -p "$(echo -e ${C_YELLOW}'  Name for the ASCII art (Enter = NIGHTFALL): '${C_RESET})" NIGHTFALL_NAME
NIGHTFALL_NAME=${NIGHTFALL_NAME:-NIGHTFALL}
mkdir -p "$HOME/.termux"
echo "$NIGHTFALL_NAME" > "$HOME/.termux/nightfall-name"
ok "Name saved: $NIGHTFALL_NAME"

# ---------- optional lock password ----------
step "Configure lock password"
echo ""
box_open "$box_w"
box_line "$box_w" "🔒  APP LOCK (OPTIONAL)  🔒" "${C_BOLD}${C_PINK}"
box_line "$box_w" "not real encryption, just a" "$C_DIM"
box_line "$box_w" "barrier against casual access" "$C_DIM"
box_close "$box_w"
read -p "$(echo -e ${C_YELLOW}'  Enable lock password? [y/N] '${C_RESET})" ENABLE_LOCK
if [[ "$ENABLE_LOCK" =~ ^[Yy]$ ]]; then
  while true; do
    read -s -p "$(echo -e ${C_CYAN}'  🔑 Create a password: '${C_RESET})" LOCK_PASS
    echo ""
    read -s -p "$(echo -e ${C_CYAN}'  🔑 Confirm password: '${C_RESET})" LOCK_PASS_CONFIRM
    echo ""
    if [ "$LOCK_PASS" = "$LOCK_PASS_CONFIRM" ] && [ -n "$LOCK_PASS" ]; then
      echo -n "$LOCK_PASS" | sha256sum | awk '{print $1}' > "$HOME/.termux/nightfall-lock"
      ok "Lock password enabled"
      break
    else
      warn "Passwords don't match or are empty, try again"
    fi
  done
else
  rm -f "$HOME/.termux/nightfall-lock"
  ok "Lock password not enabled"
fi

# ---------- color scheme ----------
step "Write Nightfall color scheme"
mkdir -p "$HOME/.termux"
cat > "$HOME/.termux/colors.properties" <<'EOF'
# Nightfall — near-black background, neutral text, orange-to-magenta ASCII accents
background=#20232f
foreground=#e6e6e6
cursor=#e6e6e6

color0=#20232f
color1=#f7768e
color2=#9ece6a
color3=#e0af68
color4=#7aa2f7
color5=#bb9af7
color6=#7dcfff
color7=#d8d8d8
color8=#414868
color9=#f7768e
color10=#9ece6a
color11=#e0af68
color12=#7aa2f7
color13=#bb9af7
color14=#7dcfff
color15=#f5f5f5
EOF
ok "Color scheme written to ~/.termux/colors.properties"

# ---------- fonts ----------
step "Download fonts (JetBrainsMono Nerd Font + ANSI Shadow banner font)"
FONT_URL="https://github.com/ryanoasis/nerd-fonts/raw/HEAD/patched-fonts/JetBrainsMono/Ligatures/Regular/JetBrainsMonoNerdFontMono-Regular.ttf"
if run_spun "Download JetBrainsMono Nerd Font" curl -fsSL "$FONT_URL" -o "$HOME/.termux/font.ttf"; then
  :
else
  warn "Font download failed — the theme still works, just without icons"
fi

mkdir -p "$HOME/.termux/figlet-fonts"
FIGLET_FONT_URL="https://raw.githubusercontent.com/xero/figlet-fonts/master/ANSI%20Shadow.flf"
if run_spun "Download ANSI Shadow banner font" curl -fsSL "$FIGLET_FONT_URL" -o "$HOME/.termux/figlet-fonts/ansi-shadow.flf"; then
  :
else
  warn "Banner font failed — greeting will fall back to figlet's built-in 'big' font"
fi

termux-reload-settings 2>/dev/null || true

# ---------- starship prompt ----------
step "Write Starship prompt configuration"
mkdir -p "$HOME/.config"
cat > "$HOME/.config/starship.toml" <<'EOF'
# Nightfall starship prompt — calm, no git info, no color blocks

format = "$directory$character"

[directory]
style = "fg:#7dcfff bold"
format = "[$path]($style) "
truncation_length = 3
truncate_to_repo = true

[character]
success_symbol = "[❯](bold #9ece6a)"
error_symbol = "[❯](bold #f7768e)"
vimcmd_symbol = "[❮](bold #9ece6a)"
EOF
ok "Starship config written to ~/.config/starship.toml"

# ---------- zshrc ----------
step "Write .zshrc"
cat > "$HOME/.zshrc" <<'EOF'
# ---- Nightfall zsh config (remastered) ----

# Hard-disable command tracing/verbose mode no matter what the parent
# shell had set — without this, any inherited `set -x` / `setopt xtrace`
# would print every command (including password variables) straight to
# the terminal, which is a bug we specifically don't want.
set +x
unsetopt XTRACE 2>/dev/null
unsetopt VERBOSE 2>/dev/null

# Multibyte-safe locale: the banner font below is made of Unicode
# box-drawing glyphs (█ ╗ ║ ...), and we color it one character at a
# time — without a UTF-8 locale that per-character slicing can split
# a glyph mid-byte and print garbage. Only set if not already set.
export LC_ALL="${LC_ALL:-C.UTF-8}"
export LANG="${LANG:-C.UTF-8}"

# ASCII greeting function (ANSI Shadow block font, horizontal orange-to-magenta gradient)
nightfall_greet() {
  local name
  name=$(cat "$HOME/.termux/nightfall-name" 2>/dev/null || echo "NIGHTFALL")
  local gradient=(214 208 202 196 197 198 199 200 201 165)
  local ncolors=${#gradient[@]}

  local fontdir="$HOME/.termux/figlet-fonts"
  local -a figlet_opts
  if [ -f "$fontdir/ansi-shadow.flf" ]; then
    figlet_opts=(-d "$fontdir" -f ansi-shadow -w 240)
  else
    figlet_opts=(-f big -w 240)
  fi

  local -a lines
  local line
  while IFS= read -r line; do
    lines+=("$line")
  done <<< "$(figlet "${figlet_opts[@]}" "$name" 2>/dev/null)"

  # figlet fonts (ANSI Shadow included) often emit one or more blank
  # rows padded onto the top and/or bottom of the glyph block, and the
  # amount isn't always equal on both sides. Left as-is, that makes the
  # gap between the rule line and the visible letters look lopsided.
  # Trim any fully-blank rows off both ends before measuring/printing.
  while (( ${#lines[@]} > 0 )); do
    if [[ -z "${lines[1]//[[:space:]]/}" ]]; then
      lines=("${lines[@]:1}")
    else
      break
    fi
  done
  while (( ${#lines[@]} > 0 )); do
    local last_idx=${#lines[@]}
    if [[ -z "${lines[$last_idx]//[[:space:]]/}" ]]; then
      lines=("${lines[@]:0:$((last_idx-1))}")
    else
      break
    fi
  done

  local maxlen=0
  for line in "${lines[@]}"; do
    (( ${#line} > maxlen )) && maxlen=${#line}
  done
  (( maxlen < 2 )) && maxlen=2

  # border spans the full terminal width, not the banner's own width
  local term_width="${COLUMNS:-$(tput cols 2>/dev/null)}"
  [ -z "$term_width" ] && term_width=$maxlen
  (( term_width < 4 )) && term_width=4

  # sit near the top of the screen instead of being pushed to the
  # vertical middle — just a couple of blank lines of breathing room
  echo ""

  local rule="◆"

  local j
  for (( j = 1; j <= term_width - 2; j++ )); do
    rule+="━"
  done
  rule+="◆"

  # print any string with its own left-to-right gradient (scales to its own length)
  print_gradient_line() {
    local text="$1"
    local tlen=${#text}
    (( tlen < 2 )) && tlen=2
    local gi gidx gcolor gch
    for (( gi = 1; gi <= tlen; gi++ )); do
      gch="${text[gi,gi]}"
      gidx=$(( (gi - 1) * (ncolors - 1) / (tlen - 1) + 1 ))
      gcolor=${gradient[$gidx]}
      printf "\033[38;5;%sm%s" "$gcolor" "$gch"
    done
    printf "\033[0m\n"
  }

  print_gradient_line "$rule"
  echo ""

  # center the art itself under the full-width rule — figlet always
  # renders flush-left, so without this the letters hug the left edge
  # while the rule stretches across the whole screen
  local left_pad=$(( (term_width - maxlen) / 2 ))
  (( left_pad < 0 )) && left_pad=0
  local pad_str=""
  local p
  for (( p = 0; p < left_pad; p++ )); do
    pad_str+=" "
  done

  local i idx color ch len
  for line in "${lines[@]}"; do
    len=${#line}
    printf "%s" "$pad_str"
    for (( i = 1; i <= len; i++ )); do
      ch="${line[i,i]}"
      idx=$(( (i - 1) * (ncolors - 1) / (maxlen - 1) + 1 ))
      color=${gradient[$idx]}
      printf "\033[38;5;%sm%s" "$color" "$ch"
    done
    printf "\033[0m\n"
  done

  echo ""
  print_gradient_line "$rule"

  local sub="» welcome back"
  local sub_pad=$(( (term_width - ${#sub}) / 2 ))
  (( sub_pad < 0 )) && sub_pad=0
  local sub_pad_str=""
  for (( p = 0; p < sub_pad; p++ )); do
    sub_pad_str+=" "
  done
  printf "%s" "$sub_pad_str"
  print_gradient_line "$sub"
}

# clear the screen first thing on every new shell
clear

# --- optional lock: neon box lock screen before anything else loads ---
# NOTE: this is a soft app-level lock, not real security — anyone with
# access to the phone could bypass it by editing this file or switching
# back to bash. It's just a "don't let it open casually" barrier.
if [ -f "$HOME/.termux/nightfall-lock" ]; then
  nightfall_lock() {
    # belt-and-suspenders: force tracing off for this function's whole
    # call stack (including the nested helpers below), no matter what
    # the surrounding shell state is — localoptions auto-reverts this
    # the moment the function returns.
    setopt localoptions no_xtrace no_verbose 2>/dev/null

    local STORED_HASH
    STORED_HASH=$(cat "$HOME/.termux/nightfall-lock")
    local name
    name=$(cat "$HOME/.termux/nightfall-name" 2>/dev/null || echo "NIGHTFALL")

    local term_width="${COLUMNS:-$(tput cols 2>/dev/null)}"
    [ -z "$term_width" ] && term_width=40
    (( term_width > 48 )) && term_width=48
    (( term_width < 28 )) && term_width=28
    local inner=$(( term_width - 2 ))
    local rule
    rule=$(printf '─%.0s' $(seq 1 "$inner"))

    # zsh counts most emoji as a single character, but terminals draw
    # them 2 columns wide — using ${#text} alone throws the padding off
    # by one for every emoji and breaks the box border. This adds up
    # real on-screen width instead.
    _dwidth() {
      local str="$1" w=0 i ch cp
      for (( i = 1; i <= ${#str}; i++ )); do
        ch="${str[i,i]}"
        cp=$(printf '%d' "'$ch" 2>/dev/null)
        if [ -n "$cp" ] && [ "$cp" -ge 127744 ] 2>/dev/null; then
          w=$(( w + 2 ))
        else
          w=$(( w + 1 ))
        fi
      done
      echo "$w"
    }

    _lock_line() {
      local text="$1" color="$2"
      local text_width
      text_width=$(_dwidth "$text")
      local pad_total=$(( inner - text_width ))
      (( pad_total < 0 )) && pad_total=0
      local pad_left=$(( pad_total / 2 ))
      local pad_right=$(( pad_total - pad_left ))
      printf "\033[38;5;208m│\033[0m%*s%b%s\033[0m%*s\033[38;5;208m│\033[0m\033[K\n" \
        "$pad_left" "" "$color" "$text" "$pad_right" ""
    }

    local attempt=0
    while true; do
      clear
      echo ""
      printf "\033[38;5;208m╭%s╮\033[0m\033[K\n" "$rule"
      _lock_line "" ""
      _lock_line "🔒 LOCKED" "\033[1;38;5;201m"
      _lock_line "$name" "\033[38;5;80m"
      _lock_line "" ""
      printf "\033[38;5;208m╰%s╯\033[0m\033[K\n" "$rule"
      echo ""
      if (( attempt > 0 )); then
        echo -e "  \033[38;5;204m✘ Wrong password  (attempt $attempt)\033[0m"
        echo ""
      fi

      local INPUT_PASS INPUT_HASH
      read -s "?  🔑 Password: " INPUT_PASS
      echo ""
      # plain, single-statement assignment — no debug output anywhere
      INPUT_HASH=$(printf '%s' "$INPUT_PASS" | sha256sum 2>/dev/null | awk '{print $1}')
      unset INPUT_PASS
      if [ "$INPUT_HASH" = "$STORED_HASH" ]; then
        unset INPUT_HASH
        echo -e "  \033[38;5;150m✔ Unlocked — welcome back\033[0m"
        sleep 0.35
        clear
        break
      else
        unset INPUT_HASH
        attempt=$((attempt + 1))
      fi
    done
  }
  nightfall_lock
fi

# plugins
source "$HOME/.termux/zsh-plugins/zsh-autosuggestions/zsh-autosuggestions.zsh" 2>/dev/null
source "$HOME/.termux/zsh-plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" 2>/dev/null

# modern CLI replacements
alias ls='lsd'
alias ll='lsd -la'
alias la='lsd -a'
alias tree='lsd --tree'
alias cat='bat --paging=never'

# quality of life
alias c='clear'
alias update='pkg update -y && pkg upgrade -y'
alias reload='source ~/.zshrc'

# prompt
eval "$(starship init zsh)"

# show the greeting banner
nightfall_greet
EOF
ok ".zshrc written"

# ---------- set zsh as default shell ----------
step "Set zsh as default shell"
chsh -s zsh || warn "Could not auto-switch shell — run 'chsh -s zsh' manually"
ok "Done"

echo ""
render_box "$C_GREEN" \
  "✨ Nightfall installed! ✨|${C_BOLD}${C_GREEN}" \
  "---" \
  "IMPORTANT: fully close Termux|$C_DIM" \
  "(swipe it away from recent apps),|$C_DIM" \
  "then reopen it so the new|$C_DIM" \
  "background & font actually apply.|$C_DIM" \
  "---" \
  "Nightfall theme by AldX · remastered|$C_PINK"