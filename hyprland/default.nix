# Everything that belongs to Hyprland lives in this folder.
# To switch it all off, comment out ./hyprland in home.nix.
{ ... }:
{
  imports = [
    ./keep-out-of-kde.nix
  ];
}
