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
      filter.lfs.clean = "git-lfs clean -- %f";
      filter.lfs.smudge = "git-lfs smudge -- %f";
      filter.lfs.process = "git-lfs filter-process";
      filter.lfs.required = true;
    };
    # lfs.enable = true;
  };
}