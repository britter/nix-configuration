# PAM U2F: sudo prefers the YubiKey (touch only) and falls back to the
# password when no key is present (control = "sufficient").
#
# The u2f_keys mapping holds only public material — username, key handle,
# and public key. The private key is generated inside the YubiKey and never
# leaves it, so the file is safe to keep in this public repository.
#
# Enrollment: run `pamu2fcfg` (touch the key when it blinks) and paste its
# single line of output below, e.g.
#   bene:<key-handle>,<public-key>,es256,+presence
# A second (backup) key is appended with a colon separator. Until a mapping
# exists, the file is empty and pam_u2f simply defers to the password.
_: {
  flake.modules.nixos.pam-u2f =
    { pkgs, ... }:
    {
      security.pam.services.sudo.u2f = {
        enable = true;
        control = "sufficient";
      };

      security.pam.u2f.settings = {
        # "Please touch the device" prompt.
        cue = true;
        authfile = pkgs.writeText "u2f_keys" ''
          bene:nv7As6D4JO3HtJh/BKxKcooSPu3SpVm1dLnYaAEGMvG5PA//0ILiY4ZCwHgesLj8LQGLnJc91qruIozpnmCYXA==,pwFBPvnT1OvCTi4UAe8cgF0rIb4Gi1KNdM4QbwhBvNaWiKDdDcSYpuLmtnWwASAKT1oxk7O8dg/TgoULyJTtCw==,es256,+presence
        '';
      };
    };
}
