{inputs, pkgs,...}:
{
  home.packages = [
    pkgs.git-lfs
    pkgs.nixd
    pkgs.nil
    pkgs.obs-studio
    pkgs.nextcloud-client

    # Hyprland required packages i use
    pkgs.hyprpaper # wallpaper but simpler (images)
    pkgs.awww # wallpaper with gif and animations, animated transitions
    pkgs.networkmanagerapplet # Network Manager applet
    pkgs.waybar # Status Bar
    pkgs.font-awesome
    pkgs.cliphist # clipboard
    pkgs.brightnessctl # brightness in hyprland
    pkgs.playerctl # media keys
    pkgs.grim # screenshot in hyprland
    pkgs.slurp
    # pkgs.lxqt.lxqt-policykit # Authentication # using original polkit comes with kde instead
    # pkgs.hyprlock # Lock Screen
    # pkgs.hyprmod # settings for hyprland

    # basic utilities
    # pkgs.fastfetch
    # pkgs.ntfs3g
    # pkgs.proton-vpn
    pkgs.uv
    # pkgs.rquickshare
    #pkgs.github-desktop
    pkgs.simple-scan

    # Media player/audio/image viewer
    pkgs.haruna
    pkgs.easyeffects
    # pkgs.gimp
    # pkgs.blender # Maybe Someday

    # Internet Browser
    pkgs.chromium
    # pkgs.vivaldi
    #pkgs.brave

    # Utilities
    pkgs.digikam
    pkgs.discord
    # pkgs.ollama # for fun
    # pkgs.lmstudio
    pkgs.kdePackages.okular
    pkgs.tree
    pkgs.anydesk
    # pkgs.thunderbird
    pkgs.ferdium
    pkgs.p7zip
    pkgs.claude-code

    # Editors/ide
    pkgs.zed-editor
    pkgs.vscode # flatpak implementation
    # pkgs.nano
    pkgs.android-studio
    # pkgs.thonny
    pkgs.texliveFull

    # Development Platform/Programming Languages
    (pkgs.symlinkJoin {
          name = "flutter-wrapped";
          paths = [ pkgs.flutter ];
          nativeBuildInputs = [ pkgs.makeWrapper ];
          postBuild = ''
            wrapProgram $out/bin/flutter \
              --set-default CHROME_EXECUTABLE ${pkgs.chromium}/bin/chromium
          '';
    })
    # pkgs.rustup
    # pkgs.cmake
    pkgs.glfw

    # Note Making
    pkgs.obsidian
    pkgs.drawio

    # System Monitoring/terminal
    pkgs.btop
    pkgs.lact
    pkgs.piper

    # Password Manager
    pkgs.proton-pass
    pkgs.ente-auth
    pkgs.bitwarden-desktop

    # Music
    # pkgs.spotify
    # # It is sometimes useful to fine-tune packages, for example, by applying
    # # overrides. You can do that directly here, just don't forget the
    # # parentheses. Maybe you want to install Nerd Fonts with a limited number of
    # # fonts?
    # (pkgs.nerdfonts.override { fonts = [ "FantasqueSansMono" ]; })

    # # You can also create simple shell scripts directly inside your
    # # configuration. For example, this adds a command 'my-hello' to your
    # # environment:
    # (pkgs.writeShellScriptBin "my-hello" ''
    #   echo "Hello, ${config.home.username}!"
    # '')
  ];
  programs.wezterm = {
    enable = true;
    package = inputs.wezterm.packages.${pkgs.stdenv.hostPlatform.system}.default;
  };
}