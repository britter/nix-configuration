_: {
  flake.modules.nixos.ssh-access =
    { config, ... }:
    {
      users.users.root.openssh.authorizedKeys.keys = [
        config.systemConstants.sshKeys.login.publicKey
      ];

      services.openssh = {
        enable = true;
        settings.PermitRootLogin = "prohibit-password";
        settings.PasswordAuthentication = false;
        settings.KbdInteractiveAuthentication = false;
      };
    };
}
