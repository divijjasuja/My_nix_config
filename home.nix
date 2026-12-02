{ inputs, config, lib, pkgs, ... }:

{
  # home.activation.linkDesktopApplications =
  #   lib.hm.dag.entryAfter [ "writeBoundary" "createXdgUserDirectories" ] ''
  #     appdir="${config.xdg.dataHome}/applications"
  #     manifest="${config.xdg.dataHome}/nix-desktop-files.manifest"
  #     new=$(mktemp)

  #     run mkdir -p "$appdir"

  #     # Copy/overwrite in place (no delete-first gap)
  #     for src in ${config.home.profileDirectory}/share/applications/*.desktop; do
  #       name=$(basename "$src")
  #       run install -m 755 "$src" "$appdir/$name"
  #       echo "$name" >> "$new"
  #     done

  #     # Remove only entries from apps you uninstalled
  #     if [ -f "$manifest" ]; then
  #       grep -vxF -f "$new" "$manifest" | while IFS= read -r f; do
  #         run rm -f "$appdir/$f"
  #       done || true
  #     fi
  #     run mv "$new" "$manifest"

  #     run ${pkgs.desktop-file-utils}/bin/update-desktop-database -q "$appdir"
  #   '';
  # xdg.enable = true;
  # xdg.mime.enable = true;
  imports = [./desktop-fix.nix];

  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "divij";
  home.homeDirectory = "/home/divij";

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "26.05"; # Please read the comment before changing.

  # The home.packages option allows you to install Nix packages into your
  # environment.

  nixpkgs.config.allowUnfree = true;

  home.packages = [
    pkgs.nixd
    pkgs.nil
    pkgs.obs-studio
    pkgs.nextcloud-client

    # Hyprland required packages i use
    pkgs.hyprpaper
    pkgs.awww #both for wallpaper
    pkgs.networkmanagerapplet # Network Manager applet
    pkgs.waybar # Status Bar
    pkgs.font-awesome
    pkgs.cliphist # clipboard
    pkgs.lxqt.lxqt-policykit # Authentication
    pkgs.hyprlock # Lock Screen
    # pkgs.hyprmod # settings for hyprland

    # basic utilities
    # pkgs.fastfetch
    pkgs.ntfs3g
    pkgs.proton-vpn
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
    pkgs.vivaldi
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

    # Editors/ide
    pkgs.zed-editor
    pkgs.vscode # flatpak implementation
    pkgs.nano
    pkgs.android-studio
    pkgs.thonny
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
    pkgs.cmake
    pkgs.glfw

    # Note Making
    pkgs.obsidian
    pkgs.drawio

    # System Monitoring/terminal
    # pkgs.wezterm # trying official wezterm docs way of doing things for flake
    pkgs.btop
    #pkgs.gparted
    pkgs.lact
    pkgs.piper

    # Password Manager
    pkgs.proton-pass
    pkgs.ente-auth
    pkgs.bitwarden-desktop

    # Music
    pkgs.spotify

    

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

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    # # Building this configuration will create a copy of 'dotfiles/screenrc' in
    # # the Nix store. Activating the configuration will then make '~/.screenrc' a
    # # symlink to the Nix store copy.
    # ".screenrc".source = dotfiles/screenrc;

    # # You can also set the file content immediately.
    # ".gradle/gradle.properties".text = ''
    #   org.gradle.console=verbose
    #   org.gradle.daemon.idletimeout=3600000
    # '';
  };

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/divij/etc/profile.d/hm-session-vars.sh
  #
  home.sessionVariables = {
    # EDITOR = "emacs";
    GTK_USE_PORTAL=1;
  };
  targets.genericLinux.enable = true;

  # Optional explicitly (but not needed)
  targets.genericLinux.gpu.enable = true;

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  programs.wezterm = {
    enable = true;
    package = inputs.wezterm.packages.${pkgs.stdenv.hostPlatform.system}.default;
  };

}
