{ lib, ... }:
{
  flake.modules.homeManager.curseforge =
    { pkgs, ... }:
    let
      # CurseForge only publishes a rolling `latest` AppImage, so keep the
      # image outside the Nix store and download it on first use. XDG data is
      # the right home for user-level application payloads like this.
      curseforge = pkgs.writeShellScriptBin "curseforge" ''
        set -euo pipefail

        export PATH="${
          lib.makeBinPath [
            pkgs.coreutils
            pkgs.curl
          ]
        }''${PATH:+:$PATH}"

        data_home="''${XDG_DATA_HOME:-''${HOME}/.local/share}"
        app_dir="$data_home/curseforge"
        appimage="$app_dir/curseforge-latest-linux.AppImage"
        url="https://curseforge.overwolf.com/downloads/curseforge-latest-linux.AppImage"

        usage() {
          cat <<'EOF'
        Usage: curseforge [--update] [ARGS...]

        Run the latest CurseForge AppImage. On first use the image is downloaded
        to $XDG_DATA_HOME/curseforge/curseforge-latest-linux.AppImage.

        Options:
          --update    Download the latest image again before starting it
          -h, --help  Show this help

        ARGS are passed through to CurseForge.
        EOF
        }

        update=false
        while [ $# -gt 0 ]; do
          case "$1" in
            --update)
              update=true
              shift
              ;;
            -h | --help)
              usage
              exit 0
              ;;
            --)
              shift
              break
              ;;
            *)
              break
              ;;
          esac
        done

        mkdir -p "$app_dir"

        if [ "$update" = true ] || [ ! -x "$appimage" ]; then
          tmp="$(mktemp "$app_dir/.curseforge.XXXXXX")"
          trap 'rm -f "$tmp"' EXIT

          echo "Downloading CurseForge AppImage..." >&2
          curl \
            --fail \
            --location \
            --retry 3 \
            --show-error \
            --output "$tmp" \
            "$url"

          chmod +x "$tmp"
          mv -f "$tmp" "$appimage"
          trap - EXIT
        fi

        exec ${lib.getExe pkgs.appimage-run} "$appimage" "$@"
      '';
    in
    {
      home.packages = [ curseforge ];

      xdg.desktopEntries.curseforge = {
        name = "CurseForge";
        genericName = "Game mod manager";
        comment = "Browse and install mods for World of Warcraft and other games";
        exec = lib.getExe curseforge;
        icon = "applications-games";
        categories = [
          "Game"
          "Utility"
        ];
        terminal = false;
      };
    };
}
