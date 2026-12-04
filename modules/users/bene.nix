{
  inputs,
  config,
  ...
}:
let
  username = "bene";
  fullName = "Benedikt Ritter";
  email = "beneritter@gmail.com";
  avatar = ./avatar.png;
  hmConfig = config.flake.modules.homeManager;
  # Pulled in here so `config.systemConstants` exists in every
  # home-manager evaluation: NixOS hosts and the standalone
  # homeConfigurations both build on the aspect below.
  constantsModule = config.flake.modules.generic.systemConstants;
in
{
  flake.modules.nixos.${username} =
    { pkgs, ... }:
    {
      imports = [ inputs.home-manager.nixosModules.home-manager ];

      users.users.${username} = {
        isNormalUser = true;
        # Pin the uid instead of letting NixOS allocate one at activation
        # time (which is only recorded in /var/lib/nixos, invisible to the
        # config). A stable, declared uid makes `home.uid` usable in
        # home-manager modules, e.g. for /run/user/<uid> sandbox paths.
        uid = 1000;
        description = fullName;
        extraGroups = [
          "networkmanager"
          "wheel"
        ];
        shell = pkgs.fish;
      };
      programs.fish.enable = true;

      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        users.${username}.imports = [ config.flake.modules.homeManager.${username} ];
      };
    };

  flake.modules.homeManager.${username} =
    { lib, config, ... }:
    {
      imports = [
        constantsModule
      ]
      ++ (with hmConfig; [
        user-base
        ssh-home-lab
        nvim
        theme
      ]);

      home.username = lib.mkDefault username;
      home.homeDirectory = lib.mkDefault "/home/${username}";
      home.stateVersion = "23.05";
      home.file.".face".source = avatar;

      user = {
        inherit fullName email;
        signingKey = "${config.home.homeDirectory}/.ssh/${config.systemConstants.sshKeys.signing.handleFile}";
      };
    };

  flake.homeConfigurations = config.flake.lib.mkHomeManager "x86_64-linux" username;
}
