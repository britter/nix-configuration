_: {
  flake.modules.homeManager.ssh =
    { config, ... }:
    {
      programs.ssh = {
        enable = true;
        # Disables default settings which used to be written by default but can cause problems
        # in some situations. This behavior will be removed at some point, which is when
        # this option setting can be removed without replacement.
        #
        # See https://github.com/nix-community/home-manager/pull/7655
        enableDefaultConfig = false;
        settings =
          let
            # the login credential's handle file from system-constants: the
            # file carries no secret, it just identifies the right key slot on
            # the yubikey. the file can be regenerated via `ssh-keygen -K`
            # while the yubikey is plugged in.
            privateKey = "${config.home.homeDirectory}/.ssh/${config.systemConstants.sshKeys.login.handleFile}";
          in
          {
            # every homelab host is reached as root with the login key.
            "*.${config.systemConstants.baseDomain}" = {
              IdentityFile = privateKey;
              IdentitiesOnly = true;
              User = "root";
            };
            "api.testlens.app" = {
              IdentityFile = privateKey;
              IdentitiesOnly = true;
              User = "root";
            };
            "github.com" = {
              IdentityFile = privateKey;
              IdentitiesOnly = true;
            };
            # inherited by all hosts: fix for ghostty until servers update
            # to ncurses 6.5+, see https://ghostty.org/docs/help/terminfo
            "*" = {
              SetEnv = {
                TERM = "xterm-256color";
              };
            };
          };
      };
    };
}
