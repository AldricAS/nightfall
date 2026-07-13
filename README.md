# 🌌 NIGHTFALL — Termux Theme (Remastered)

A dark terminal theme for **Termux**, featuring a colorful ASCII art greeting, a [Starship](https://starship.rs) prompt, an optional neon lock screen, and several CLI upgrades to improve your workflow. Created by **AldX**.

---

## 📜 License

This project is licensed under the **MIT License**.

---

## ✨ Features

* **Dark color palette** (`Nightfall`) — near-black navy background, neutral text, and orange-to-magenta accents.
* **Custom ASCII art greeting** — fully customizable name, featuring an orange-to-magenta gradient and a clean border that automatically adapts to your screen width.
* **Neon lock screen** (optional) — requires a password before the shell initializes. Note: This is **not actual encryption**, but a simple barrier to prevent unauthorized access to your Termux session.
* **Minimalist Starship prompt** — displays only the directory and a `❯` sign; keeps clutter to a minimum by hiding git/status info.
* **Zsh plugins**: Includes `zsh-autosuggestions` and `zsh-syntax-highlighting`.
* **Modern CLI tools**: `lsd` (replacing `ls`), `bat` (replacing `cat`), `starship`, and `figlet`.
* **Animated spinners** during installation for a smooth user experience.
* **Idempotent installation** — existing plugins are not re-cloned unnecessarily, making it safe to run multiple times.

---

## 📋 Requirements

* **Termux app** (Recommended: F-Droid or GitHub release, rather than the outdated Play Store version).
* Active internet connection (for `pkg update/upgrade`, cloning plugins, and downloading fonts).
* Storage permissions if the installer file is located in your Downloads folder (`termux-setup-storage`).

---

## 🚀 Installation

1. Set execution permissions and run the script:
```bash
bash install.sh

```


2. Follow the 8-step automated installation process (some steps may require user input):
* **[1/8]** Update/upgrade packages and install `zsh`, `git`, `curl`, `wget`, `lsd`, `bat`, `starship`, and `figlet`.
* **[2/8]** Clone `zsh-autosuggestions` and `zsh-syntax-highlighting` plugins.
* **[3/8]** ⌨️ **Input**: Name for the ASCII art greeting (default: `NIGHTFALL`).
* **[4/8]** ⌨️ **Input**: Enable/disable lock password (`y/N`). If enabled, you will be prompted to set and confirm a password.
* **[5/8]** Apply color scheme to `~/.termux/colors.properties`.
* **[6/8]** Download JetBrainsMono Nerd Font and the ANSI Shadow banner font.
* **[7/8]** Configure Starship via `~/.config/starship.toml`.
* **[8/8]** Configure `~/.zshrc` and set `zsh` as the default shell.


3. **IMPORTANT**: Once finished, **completely close Termux** (swipe from recent apps), then reopen it to ensure the font and background changes take effect.

---

## 📁 Files Created/Modified

| Path | Description |
| --- | --- |
| `~/.termux/colors.properties` | Nightfall color scheme |
| `~/.termux/font.ttf` | JetBrainsMono Nerd Font |
| `~/.termux/figlet-fonts/ansi-shadow.flf` | ASCII art banner font |
| `~/.termux/nightfall-name` | Name displayed in the greeting |
| `~/.termux/nightfall-lock` | SHA-256 hash of the lock password (if enabled) |
| `~/.termux/zsh-plugins/` | Zsh plugins |
| `~/.config/starship.toml` | Starship prompt configuration |
| `~/.zshrc` | Primary Zsh config + greeting/lock functions |

---

## 🎨 Customization

### Change the Name in ASCII Art

```bash
echo "NEWNAME" > ~/.termux/nightfall-name
reload   # Default alias for 'source ~/.zshrc'

```

### Change or Remove Lock Password

```bash
# Change password
echo -n "new_password" | sha256sum | awk '{print $1}' > ~/.termux/nightfall-lock

# Remove lock entirely
rm ~/.termux/nightfall-lock

```

### Change ASCII Art Gradient

Edit the `gradient` array within the `nightfall_greet()` function in `~/.zshrc` (uses 256-color ANSI codes).

### Modify Prompt

Edit `~/.config/starship.toml` — full documentation available at [starship.rs/config](https://starship.rs/config/).

---

## 🔧 Aliases & Shortcuts

| Alias | Function |
| --- | --- |
| `ls`, `ll`, `la`, `tree` | `lsd` with various options |
| `cat` | `bat` (without pager) |
| `c` | `clear` |
| `update` | `pkg update -y && pkg upgrade -y` |
| `reload` | Reloads `~/.zshrc` without restarting Termux |

---

## 🗑️ Uninstall / Revert to Bash

```bash
bash uninstall.sh

```

Then close and reopen Termux.

---

## 🩹 Troubleshooting

* **Font/colors not applied?** Completely close Termux via recent apps, then reopen.
* **Forgot lock password?** As it is a one-way SHA-256 hash, there is no recovery. Access via another method (like Termux:Widget or ADB) and run `rm ~/.termux/nightfall-lock`.
* **`chsh -s zsh` failed?** Run it manually (`chsh -s zsh`) or ensure `zsh` is installed (`pkg install zsh`).
* **Emoji/borders look misaligned?** Ensure your Termux font supports Unicode box-drawing characters (the default JetBrainsMono Nerd Font included should handle this).

---

## ⚠️ Security Disclaimer

The lock screen feature in this theme is **not encryption**. It is merely a check that prevents the interactive shell from loading if the password is not provided. Anyone with physical access to your device can bypass this by editing files or using other shells (ADB, etc.). Do not rely on this to protect sensitive data.

---

## 🙌 Credits

The **Nightfall** theme was created by **AldX**