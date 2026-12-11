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
            sshKey = name: "${config.home.homeDirectory}/.ssh/${name}";
            privateKey = sshKey config.systemConstants.sshKeys.login.handleFile;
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
            "cl.snix.dev" = {
              # Gerrit does not support ssh-*-sk keytypes, so use legacy key here.
              IdentityFile = sshKey config.systemConstants.sshKeys.legacy.handleFile;
              IdentitiesOnly = true;
            };
            "*.nix-community.org" = {
              # Community builders are reached as britter with the file-based
              # key; the YubiKey touch policy doesn't work with nix over ssh.
              IdentityFile = sshKey config.systemConstants.sshKeys.legacy.handleFile;
              IdentitiesOnly = true;
              User = "britter";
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
