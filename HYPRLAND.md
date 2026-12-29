# Hyprland setup plan

Machine: Intel laptop (Iris Xe), CachyOS, KDE Plasma as the main desktop,
Hyprland 0.57 alongside it (config is written in Lua).

Last updated: 2026-12-29

## The rules

- **Home Manager owns every config file**, plus normal apps.
- **pacman owns the parts tied to the system**: anything that checks your
  password, starts the session or runs as a system service. This includes
  Hyprland itself.
- **KDE must keep working as if Hyprland was not installed.** Hyprland's
  background programs only start in Hyprland.
- **Everything for Hyprland lives in `hyprland/`**, imported by one line in
  `home.nix`.

For a pacman-installed program, Home Manager can still manage the config by
setting `package = null`.

## Progress

- [x] Install the pacman packages
- [x] Update the Nix packages
- [x] Write the KDE separation (`hyprland/keep-out-of-kde.nix`)
- [ ] Run `home-manager switch`, log out and in, check KDE (see below)
- [ ] Basic Hyprland: monitors, input, shortcuts, look, autostart
- [ ] Desktop pieces, one at a time: waybar, swaync, rofi, wallpaper, lock, idle
- [ ] Theme, with all colours in one Nix file

Check KDE again after each step.

## Keeping KDE separate

Log in to Hyprland with **"Hyprland (uwsm-managed)"**, not plain "Hyprland".
The separation relies on a systemd target that only uwsm creates. In plain
Hyprland, swaync would not start.

### What was wrong

- **Notifications:** swaync and Plasma both register as the notification
  program. D-Bus kept swaync's entry and ignored Plasma's, so swaync was showing
  the notifications in KDE.
- **Bluetooth:** Blueman's autostart file has no desktop limit, so its tray icon
  would start in KDE next to KDE's own.

### What the config changes

All of these are files in the home folder. Nothing in `/usr` or `/etc` changes.

| File | Effect |
|---|---|
| `~/.local/share/dbus-1/services/org.freedesktop.Notifications.service` | D-Bus stops launching swaync and waits for the desktop's own notification program |
| `~/.config/systemd/user/swaync.service` | swaync starts with Hyprland only |
| `~/.config/autostart/blueman.desktop` | Blueman's tray icon is hidden from KDE |
| `~/.config/systemd/user/<name>.service.d/hyprland-only.conf` | Second lock for swaync, hypridle, hyprpaper and waybar: systemd skips them outside Hyprland |

`wayland.systemd.target` is also set to Hyprland's own target, so Wayland
services added through Home Manager later do not start in KDE.

### Shared on purpose

Dolphin, Konsole, the KDE password prompt, NetworkManager, the Bluetooth
service, PipeWire, fish and starship.

### Things to avoid

- `services.network-manager-applet.enable`: it ignores the target above and can
  pull waybar into KDE. Start `nm-applet` from Hyprland's autostart.
- Home Manager's `gtk`, `qt` and `home.pointerCursor` options: they restyle KDE
  apps too.
- Hyprland-only variables in `home.sessionVariables`: put them in the Hyprland
  config.
- Opening Blueman's manager in KDE: it can start its tray icon for that session.

### Check KDE

After switching, log out and back in to KDE, then run:

```bash
ps -u "$USER" -o args | grep -E '^[^ ]*(waybar|swaync|hyprpaper|hypridle|nm-applet)|blueman-applet$'
busctl --user status org.freedesktop.Notifications | grep Comm=
```

The first should print nothing. The second should say `Comm=plasmashell`.

### Undo

Comment out `./hyprland` in `home.nix` and run `home-manager switch` again.

## Software

### From pacman

| Job | Package | Status |
|---|---|---|
| Compositor | hyprland | installed |
| Session startup | uwsm | installed |
| Login screen | sddm | installed |
| Screen sharing, file pickers | xdg-desktop-portal-hyprland, xdg-desktop-portal-gtk | installed |
| Password prompts | polkit-kde-agent | installed |
| Lock screen | hyprlock | installed |
| Auto-lock and sleep | hypridle | installed |
| Bluetooth tray | blueman | installed |
| File manager | dolphin | installed |
| Launcher | rofi | installed |
| Notifications | swaync | installed |
| Shell and prompt | fish, starship | installed |
| Backup terminal | konsole | installed |
| Volume | pwvucontrol | installed |
| Colour picker | hyprpicker | installed |
| Clipboard commands | wl-clipboard | installed |

### From Nix

"In config" means it arrives with the next `home-manager switch`.

| Job | Package | Status |
|---|---|---|
| Terminal | wezterm | installed |
| Status bar | waybar | installed |
| Clipboard history | cliphist | installed |
| Wi-Fi tray | networkmanagerapplet | installed |
| Wallpaper | awww or hyprpaper | both installed, **pick one** |
| Brightness keys | brightnessctl | in config |
| Media keys | playerctl | in config |
| Screenshots in Hyprland | grim, slurp | in config |
| Night light | hyprsunset | to add (optional) |

`hyprlock` and `lxqt-policykit` are out of the Nix config and disappear with the
next switch.

## Notes

### Why Hyprland comes from pacman

The login screen looks for sessions in system folders, which Home Manager does
not write to. The graphics drivers, portal and uwsm also come from the system.

### Why hyprlock comes from pacman

The Nix build looks for its password helper at
`/run/wrappers/bin/unix_chkpwd`, which only exists on NixOS. On this system it
probably could not check the password, so the screen would not unlock.
Its config file will still be managed by Home Manager.

### Why Spectacle is not enough

Spectacle only includes capture support for KWin (Plasma) and X11, so it is not
expected to work in Hyprland. Keep it for Plasma, and use grim and slurp in
Hyprland.

### Security

- Test unlocking with hyprlock by hand before letting hypridle lock the screen.
- Lock the screen before sleep, not after waking.
- cliphist saves copied text to disk unencrypted, which can include passwords.
  Exclude password managers where possible and add a shortcut to clear it.
- Never put passwords or tokens in this repo. The Nix store is readable by every
  user on the machine.

### Problems in the old hyprland.conf

- `syaync` is a typo for `swaync`.
- `cliphist daemon` is not a command. Use `wl-paste --watch cliphist store`.
- It starts both hyprpaper and swww (now called awww).

## Reinstalling from scratch

1. Install CachyOS, then the system packages:

   ```bash
   sudo pacman -S --needed hyprland uwsm sddm xdg-desktop-portal-hyprland \
     xdg-desktop-portal-gtk polkit-kde-agent hyprlock hypridle blueman \
     dolphin rofi swaync fish starship konsole pwvucontrol hyprpicker \
     wl-clipboard
   ```

2. Install Nix and clone this repo to `~/.config/nix_home/My_nix_config`.
3. Apply everything else (use `nix run home-manager/release-26.05 -- switch ...`
   the first time, before the `home-manager` command exists):

   ```bash
   home-manager switch --flake ~/.config/nix_home/My_nix_config#divij_nix
   ```

## Still to decide

- [ ] Wallpaper: awww (animations, GIFs) or hyprpaper (simpler)
- [ ] Colour theme: sameemul-haque's dotfiles (copy in `~/.config/hypr/theme`),
      Catppuccin, Nord, Gruvbox, Tokyo Night, other
- [ ] Shortcuts: keep the old ones or start fresh
