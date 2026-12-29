# Stops Hyprland's background programs from running in KDE Plasma.
# Only user-level files are written; nothing in /usr or /etc is touched.
{ config, lib, ... }:
let
  # Only exists when logged in through "Hyprland (uwsm-managed)".
  # The usual default, graphical-session.target, is shared with KDE.
  hyprlandTarget = "wayland-session@hyprland.desktop.target";

  # Second lock: even if one of these is started some other way,
  # systemd skips it unless the desktop is Hyprland.
  hyprlandOnly = [
    "swaync"
    "hypridle"
    "hyprpaper"
    "waybar"
  ];
in
{
  # Home Manager's Wayland services (waybar, hyprpaper, hypridle...) use this.
  # Exception: services.network-manager-applet ignores it, so don't enable that;
  # start nm-applet from Hyprland's own autostart instead.
  wayland.systemd.target = hyprlandTarget;

  xdg.configFile = {
    # Same as /etc/xdg/autostart/blueman.desktop, but hidden from KDE,
    # which has its own Bluetooth tray.
    "autostart/blueman.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=Blueman Applet
      Comment=Blueman Bluetooth Manager
      Icon=blueman
      Exec=blueman-applet
      Terminal=false
      NotShowIn=KDE;
    '';
  }
  // lib.listToAttrs (
    map (
      name:
      lib.nameValuePair "systemd/user/${name}.service.d/hyprland-only.conf" {
        text = ''
          [Unit]
          ConditionEnvironment=XDG_CURRENT_DESKTOP=Hyprland
        '';
      }
    ) hyprlandOnly
  );

  # swaync and Plasma both offer to handle notifications, and swaync was winning
  # in KDE. This entry takes priority over both. It is a copy of Plasma's own,
  # which waits for a notification program instead of launching one.
  xdg.dataFile."dbus-1/services/org.freedesktop.Notifications.service".text = ''
    [D-BUS Service]
    Name=org.freedesktop.Notifications
    Exec=/usr/bin/plasma_waitforname org.freedesktop.Notifications
  '';

  # D-Bus no longer launches swaync, so Hyprland starts it directly.
  # This replaces pacman's swaync.service, which is tied to the shared target.
  systemd.user.services.swaync = {
    Unit = {
      Description = "Swaync notification daemon (Hyprland only)";
      PartOf = [ config.wayland.systemd.target ];
      After = [ config.wayland.systemd.target ];
      ConditionEnvironment = "WAYLAND_DISPLAY";
    };
    Service = {
      Type = "dbus";
      BusName = "org.freedesktop.Notifications";
      ExecStart = "/usr/bin/swaync";
      Restart = "on-failure";
    };
    Install.WantedBy = [ config.wayland.systemd.target ];
  };
}
