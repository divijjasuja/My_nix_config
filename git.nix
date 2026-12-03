{pkgs,...}:
{
  programs.git = {
    package = pkgs.git.override {withLibsecret = true;};
    enable = true;
    settings = {
      user.name = "divijjasuja";
      user.email = "divijjasuja@gmail.com";
      credential.helper = "libsecret";
      push.autoSetupRemote = true;
    };
    lfs.enable = true;
  };
}