_: {
  flake.modules.generic.systemConstants =
    { lib, ... }:
    {
      options.systemConstants = lib.mkOption {
        type = lib.types.attrsOf lib.types.unspecified;
        default = { };
        description = ''
          System-wide constants — values that are the same on every
          host in the fleet and don't fit any existing aspect.
        '';
      };
      config.systemConstants = {
        adminEmail = "beneritter@gmail.com";
        baseDomain = "ritter.family";
        # The YubiKey SSH credentials (D16 — two credentials per key):
        # login = server access + forge auth, signing = git signatures.
        # Handle-file names are within ~/.ssh; centralized so a rotation
        # changes one place.
        sshKeys = {
          login = {
            # The handle file carries no secret — public key + key handle that
            # identify the credential on the YubiKey; re-derivable via
            # `ssh-keygen -K`. The private half never leaves the key.
            handleFile = "id_ed25519_sk_primary_login";
            # The public half, authorized on servers and registered as an
            # authentication key on the forges.
            publicKey = "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIMia4/q9Uo/dnfa4FpJGBQhY/4JOc0ESg1tQbI7IprVeAAAABHNzaDo= login-primary";
          };
          signing = {
            handleFile = "id_ed25519_sk_primary_signing";
            # No publicKey here: the signing public half is registered as a
            # *signing* key on the forges only — it ships with every commit.
          };
          # Plain file-based key, one per machine: used where the YubiKey
          # doesn't fit — keytypes it doesn't speak (Gerrit) and hosts where
          # a touch per connection is a non-starter (nix community builders).
          legacy = {
            handleFile = "id_ed25519";
          };
        };
        configRepo = "https://github.com/britter/nix-configuration.git";
      };
    };
}
