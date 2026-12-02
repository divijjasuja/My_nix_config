{config, lib, pkgs, ... }:
{
  home.file."import-test.txt".text = "it works";
  home.activation.linkDesktopApplications =
    lib.hm.dag.entryAfter [ "writeBoundary" "createXdgUserDirectories" ] ''
      appdir="${config.xdg.dataHome}/applications"
      manifest="${config.xdg.dataHome}/nix-desktop-files.manifest"
      new=$(mktemp)

      run mkdir -p "$appdir"

      # Copy/overwrite in place (no delete-first gap)
      for src in ${config.home.profileDirectory}/share/applications/*.desktop; do
        name=$(basename "$src")
        run install -m 755 "$src" "$appdir/$name"
        echo "$name" >> "$new"
      done

      # Remove only entries from apps you uninstalled
      if [ -f "$manifest" ]; then
        grep -vxF -f "$new" "$manifest" | while IFS= read -r f; do
          run rm -f "$appdir/$f"
        done || true
      fi
      run mv "$new" "$manifest"

      run ${pkgs.desktop-file-utils}/bin/update-desktop-database -q "$appdir"
    '';
  xdg.enable = true;
  xdg.mime.enable = true;
}