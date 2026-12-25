<div align="center">
<div align="center">
<img src="assets/logo.png" width="150" alt="Raix Shell Logo">

</div>

# ❄️ Raix Shell

</div>

<div align="center">

**A modern, customizable desktop shell for Hyprland.**

Built with Quickshell, QML and a dark glass-inspired design.

![Linux](https://img.shields.io/badge/Platform-Linux-FCC624?style=for-the-badge&logo=linux&logoColor=black)
![NixOS](https://img.shields.io/badge/NixOS-5277C3?style=for-the-badge&logo=nixos&logoColor=white)
![Hyprland](https://img.shields.io/badge/Hyprland-89b4fa?style=for-the-badge)
![QML](https://img.shields.io/badge/QML-41CD52?style=for-the-badge&logo=qt&logoColor=white)

![GitHub stars](https://img.shields.io/github/stars/raiyan323/Raix-Shell?style=flat-square)
![GitHub forks](https://img.shields.io/github/forks/raiyan323/Raix-Shell?style=flat-square)
![Last commit](https://img.shields.io/github/last-commit/raiyan323/Raix-Shell?style=flat-square)

</div>

---

## ✨ About

Raix Shell is a modular desktop shell built using Quickshell and Qt Quick (QML), designed for the Hyprland Wayland compositor.

It combines a minimal dark interface with customizable widgets, smooth animations, floating panels and a unified settings system.

Developed primarily on NixOS.

## 🚀 Features

- Floating, customizable top bar
- Windows 11-inspired application launcher
- Application search with keyword matching
- Pinned applications
- Desktop dock with running application indicators
- Workspace indicators and switching
- CPU, RAM and temperature monitoring
- Audio and system controls
- Clipboard history manager
- Custom lock screen
- Wallpaper Studio with Awww integration
- Centralized settings panel
- JSON-based live configuration
- Custom fonts, colors, borders and transparency

## 📸 Screenshots

_Coming soon._

## 📂 Project Structure

```text
Raix-Shell/
├── dock/
├── hyprland/
├── raix-bar/
├── raix-clipboard/
├── raix-lock/
├── raix-settings/
├── raix-wallpaper/
├── raix/
└── README.md
```

| Module           | Description            |
| ---------------- | ---------------------- |
| `dock`           | Application dock       |
| `hyprland`       | Hyprland configuration |
| `raix-bar`       | Desktop status bar     |
| `raix-clipboard` | Clipboard history      |
| `raix-lock`      | Custom lock screen     |
| `raix-settings`  | Shell settings panel   |
| `raix-wallpaper` | Wallpaper Studio       |
| `raix`           | Application launcher   |

## 📦 Installation

### 1. Requirements

- Linux
- Hyprland
- Quickshell
- Qt 6
- JetBrainsMono Nerd Font
- Inter font
- Cliphist
- WL-Clipboard
- Awww
- Bash

Optional:

- Raix Icons
- WezTerm

### 2. Clone the repository

```bash
git clone https://github.com/raiyan323/Raix-Shell.git
cd Raix-Shell
```

### 3. Install the shell

Run the following commands from inside the cloned repository:

```bash
mkdir -p ~/.config/quickshell

cp -r dock ~/.config/quickshell/
cp -r raix ~/.config/quickshell/
cp -r raix-bar ~/.config/quickshell/
cp -r raix-clipboard ~/.config/quickshell/
cp -r raix-lock ~/.config/quickshell/
cp -r raix-settings ~/.config/quickshell/
cp -r raix-wallpaper ~/.config/quickshell/
```

Back up any existing configurations before copying.

### 4. Create configuration directories

```bash
mkdir -p ~/.config/quickshell/raix-settings
mkdir -p ~/Pictures/wallpapers
```

## 🖥️ How to Use

### Start the top bar

```bash
qs -c raix-bar
```

### Start the application launcher

```bash
qs -c raix
```

Toggle the launcher:

```bash
qs -c raix ipc call raix toggle
```

### Start the dock

```bash
qs -c dock
```

### Start the clipboard manager

```bash
qs -c raix-clipboard
```

Toggle the clipboard popup:

```bash
qs -c raix-clipboard ipc call clipboard toggle
```

### Open settings

```bash
qs -c raix-settings
```

You can also open settings directly from the top bar.

### Open Wallpaper Studio

Start the Awww daemon first:

```bash
awww-daemon &
```

Then open Wallpaper Studio:

```bash
qs -c raix-wallpaper
```

Place your wallpapers inside:

```text
~/Pictures/wallpapers/
```

### Lock the desktop

```bash
qs -c raix-lock
```

The lock screen requires a correctly configured PAM service named `raix-lock`. Configure and verify authentication before relying on it to secure your session.

## ⌨️ Hyprland Keybindings

Add these to your Hyprland configuration:

```ini
# Application launcher
bind = SUPER, SPACE, exec, qs -c raix ipc call raix toggle

# Clipboard manager
bind = SUPER ALT, V, exec, qs -c raix-clipboard ipc call clipboard toggle

# Wallpaper Studio
bind = SUPER, W, exec, qs -c raix-wallpaper

# Shell settings
bind = SUPER, S, exec, qs -c raix-settings

# Lock screen
bind = SUPER, L, exec, qs -c raix-lock
```

For native Lua-based Hyprland configurations, translate these bindings into the corresponding Lua syntax.

## 🔄 Autostart

Add the following to your Hyprland configuration to launch the shell automatically:

```ini
exec-once = awww-daemon
exec-once = wl-paste --watch cliphist store

exec-once = qs -c raix-bar
exec-once = qs -c dock
exec-once = qs -c raix
exec-once = qs -c raix-clipboard
```

Do not start duplicate clipboard watchers if you already have one running.

## ⚙️ Configuration

Raix Shell uses JSON configuration files for live customization.

Configuration directory:

```text
~/.config/quickshell/raix-settings/
```

| File             | Purpose                    |
| ---------------- | -------------------------- |
| `bar.json`       | Top bar appearance         |
| `launcher.json`  | Application launcher       |
| `system.json`    | System popup appearance    |
| `clipboard.json` | Clipboard popup appearance |

### Example bar configuration

```json
{
  "barColor": "#171b22",
  "barOpacity": 0.85,
  "fontColor": "#e4e8ef",
  "fontSize": 14,
  "fontFamily": "JetBrainsMono Nerd Font",
  "barRadius": 18,
  "barHeight": 36,
  "topMargin": 2,
  "sideMargin": 14,
  "borderColor": "#454d59",
  "borderWidth": 1
}
```

Changes are automatically detected by the corresponding components.

## 🎨 Customization

Customize the shell using the built-in settings panel.

- Background colors
- Opacity
- Border colors and thickness
- Corner radius
- Font family and size
- Widget dimensions
- Launcher columns
- Panel spacing
- Clipboard appearance

## 🐧 NixOS

Raix Shell is developed on NixOS with Hyprland.

Example dependencies for `configuration.nix`:

```nix
environment.systemPackages = with pkgs; [
  quickshell
  cliphist
  wl-clipboard
  wezterm
  inter
];
```

Install Awww and JetBrainsMono Nerd Font through your package configuration as well.

## 🛠️ Troubleshooting

### Quickshell is not starting

Check whether Quickshell is installed:

```bash
qs --version
```

Run the component from a terminal to see its logs:

```bash
qs -c raix-bar
```

### Icons are missing

Install JetBrainsMono Nerd Font and verify the font is available:

```bash
fc-list | grep -i "JetBrainsMono"
```

### Clipboard history is empty

Start the clipboard watcher:

```bash
wl-paste --watch cliphist store
```

### Wallpapers are not loading

Make sure the wallpaper directory exists and the Awww daemon is running.

```bash
awww query
```

## 🧰 Built With

- [Quickshell](https://quickshell.org/)
- [Qt Quick](https://doc.qt.io/qt-6/qtquick-index.html)
- [Hyprland](https://hyprland.org/)
- [NixOS](https://nixos.org/)
- [Cliphist](https://github.com/sentriz/cliphist)

## 🤝 Contributing

Contributions are welcome!

1. Fork the repository.
2. Create a new branch.
3. Commit your changes.
4. Push your branch.
5. Open a pull request.

## 👤 Author

**[raiyan323](https://github.com/raiyan323)**

## ⭐ Support

If you enjoy Raix Shell, consider giving the repository a star.

---

<div align="center">

**Raix Shell**

Made with ❤️ using Quickshell and QML.

</div>
