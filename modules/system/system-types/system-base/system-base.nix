{ config, ... }:
{
  flake.modules.nixos.system-base =
    { pkgs, ... }:
    {
      imports = [
        config.flake.modules.generic.systemConstants
        config.flake.modules.generic.home-lab
      ];

      environment.systemPackages = with pkgs; [
        curl
        dig
        git
        lsof
        neovim
        nix-tree
        nix-output-monitor
        nh
        unzip
        tmux
        wget
        zip
      ];

      # Keep journals from growing unbounded; NixOS does not cap them by
      # default and a chatty host reached 3.9G before this was added.
      services.journald.settings.Journal.SystemMaxUse = "500M";
    };
}
