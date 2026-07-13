#!/data/data/com.termux/files/usr/bin/bash
#
# ============================================================
#  NIGHTFALL — uninstaller
#  Reverts Termux back to its default look & shell.
# ============================================================

set -e

C_RESET="\033[0m"
C_CYAN="\033[38;5;80m"
C_MAGENTA="\033[38;5;176m"
C_YELLOW="\033[38;5;222m"
C_GREEN="\033[38;5;150m"

step()  { echo -e "${C_CYAN}▸${C_RESET} $1"; }
ok()    { echo -e "${C_GREEN}✔${C_RESET} $1"; }
warn()  { echo -e "${C_YELLOW}!${C_RESET} $1"; }

echo -e "${C_MAGENTA}"
echo "============================================"
echo " Nightfall uninstaller"
echo "============================================"
echo -e "${C_RESET}"

read -p "This will remove Nightfall's colors, font, prompt, and switch you back to bash. Continue? [y/N] " confirm
if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
  echo "Cancelled."
  exit 0
fi

# ---------- 1. remove color scheme ----------
step "Removing custom color scheme..."
if [ -f "$HOME/.termux/colors.properties" ]; then
  rm -f "$HOME/.termux/colors.properties"
  ok "Removed ~/.termux/colors.properties (Termux will use its default colors)"
else
  warn "No custom colors.properties found"
fi

# ---------- 2. remove font ----------
step "Removing custom font..."
if [ -f "$HOME/.termux/font.ttf" ]; then
  rm -f "$HOME/.termux/font.ttf"
  ok "Removed ~/.termux/font.ttf (Termux will use its default font)"
else
  warn "No custom font.ttf found"
fi

termux-reload-settings 2>/dev/null || true

# ---------- 3. remove starship config ----------
step "Removing Starship config..."
if [ -f "$HOME/.config/starship.toml" ]; then
  rm -f "$HOME/.config/starship.toml"
  ok "Removed ~/.config/starship.toml"
else
  warn "No starship.toml found"
fi

# ---------- 4. remove fastfetch config ----------
step "Removing fastfetch config..."
if [ -d "$HOME/.config/fastfetch" ]; then
  rm -rf "$HOME/.config/fastfetch"
  ok "Removed ~/.config/fastfetch"
else
  warn "No fastfetch config found"
fi

# ---------- 5. reset .zshrc (only if it's Nightfall's) ----------
step "Resetting .zshrc..."
if [ -f "$HOME/.zshrc" ] && grep -q "Nightfall zsh config" "$HOME/.zshrc" 2>/dev/null; then
  rm -f "$HOME/.zshrc"
  ok "Removed Nightfall's ~/.zshrc"
else
  warn "~/.zshrc doesn't look like Nightfall's — leaving it untouched"
fi

# ---------- 6. switch shell back to bash ----------
step "Switching default shell back to bash..."
chsh -s bash || warn "Could not auto-switch shell — run 'chsh -s bash' manually"
ok "Default shell set to bash"

# ---------- 7. optional package removal ----------
echo ""
read -p "Also remove the packages installed for the theme (starship, fastfetch, lsd, bat, zsh, zsh-autosuggestions, zsh-syntax-highlighting)? [y/N] " rmpkgs
if [[ "$rmpkgs" =~ ^[Yy]$ ]]; then
  pkg uninstall -y starship fastfetch lsd bat zsh zsh-autosuggestions zsh-syntax-highlighting || true
  ok "Packages removed"
else
  warn "Keeping packages installed"
fi

echo ""
echo -e "${C_MAGENTA}============================================${C_RESET}"
echo -e "${C_CYAN} Nightfall removed. Restart Termux to see the default look.${C_RESET}"
echo -e "${C_MAGENTA}============================================${C_RESET}"
