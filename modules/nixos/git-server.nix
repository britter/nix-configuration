_: {
  flake.modules.nixos.git-server =
    {
      pkgs,
      config,
      ...
    }:
    {
      users.users.git = {
        isSystemUser = true;
        group = "git";
        description = "git user";
        home = "/srv/git";
        shell = "${pkgs.git}/bin/git-shell";
        openssh.authorizedKeys.keys = [
          config.systemConstants.sshKeys.login.publicKey
        ];
        useDefaultShell = true;
      };
      users.groups.git = { };
    };
}
