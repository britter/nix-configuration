_: {
  flake.modules.homeManager.librewolf =
    { pkgs, ... }:
    {
      # The firefox-family target cannot discover profiles on its own, so it
      # themes nothing until they are listed here.
      stylix.targets.librewolf.profileNames = [ "bene" ];

      programs.librewolf = {
        enable = true;
        settings = {
          "privacy.sanitize.sanitizeOnShutdown" = false;
          "browser.startup.page" = 1;
          "browser.startup.homepage" = "https://home.ritter.family/";
        };
        # see https://mozilla.github.io/policy-templates/
        policies = {
          DisableFirefoxStudies = true;
          DisablePocket = true;
          DisableTelemetry = true;
          DisableFirefoxAccounts = false;
          DisplayBookmarksToolbar = "newtab";
          OfferToSaveLogins = false;
          OfferToSaveLoginsDefault = false;
          PasswordManagerEnabled = false;
          FirefoxHome = {
            Search = true;
            Pocket = false;
            Snippets = false;
            TopSites = false;
            Highlights = false;
          };
        };
        profiles.bene = {
          extensions.packages = with pkgs.nur.repos.rycee.firefox-addons; [
            bitwarden
            clearurls
            consent-o-matic
            decentraleyes
            duckduckgo-privacy-essentials
            ghostery
            privacy-badger
            refined-github
            ublock-origin
          ];
          bookmarks = {
            force = true;
            settings = [
              {
                name = "Bookmarks Toolbar";
                toolbar = true;
                bookmarks = [
                  {
                    name = "Google Mail";
                    url = "https://mail.google.com";
                  }
                  {
                    name = "Google Calendar";
                    url = "https://calendar.google.com";
                  }
                  {
                    name = "GitHub";
                    url = "https://github.com/notifications";
                  }
                  {
                    name = "Codeberg";
                    url = "https://codeberg.org";
                  }
                  {
                    name = "Mastodon";
                    url = "https://chaos.social";
                  }
                  {
                    name = "Matrix";
                    url = "https://matrix.yatrix.org";
                  }
                  {
                    name = "WoW";
                    bookmarks = [
                      {
                        name = "Mage Guide";
                        url = "https://www.wowhead.com/forever/guide/classes/mage/frost/overview-pve-dps";
                      }
                      {
                        name = "Pala Guide";
                        url = "https://www.wowhead.com/forever/guide/classes/paladin/retribution/overview-pve-dps";
                      }
                    ];
                  }
                ];
              }
            ];
          };
          search = {
            force = true;
            default = "kagi";
            engines = {
              kagi = {
                name = "Kagi Search";
                icon = pkgs.fetchurl {
                  url = "https://kagi.com/asset/419dc16/kagi_assets/logos/yellow_3.svg";
                  hash = "sha256-d24VRrszgUp7hlVezL/zN4f98hc/H3rMLsvgtcecya0=";
                };
                urls = [
                  {
                    template = "https://kagi.com/search";
                    params = [
                      {
                        name = "q";
                        value = "{searchTerms}";
                      }
                    ];
                  }
                ];
              };
              "Kagi Translate" = {
                urls = [
                  {
                    template = "https://translate.kagi.com/";
                    params = [
                      {
                        name = "from";
                        value = "en_us";
                      }
                      {
                        name = "to";
                        value = "de";
                      }
                      {
                        name = "quality";
                        value = "standard";
                      }
                      {
                        name = "text";
                        value = "{searchTerms}";
                      }
                    ];
                  }
                ];
                icon = pkgs.fetchurl {
                  url = "https://kagi.com/asset/419dc16/kagi_assets/logos/yellow_3.svg";
                  hash = "sha256-d24VRrszgUp7hlVezL/zN4f98hc/H3rMLsvgtcecya0=";
                };
                definedAliases = [ "@en" ];
              };
              "Nix Packages" = {
                urls = [
                  {
                    template = "https://search.nixos.org/packages";
                    params = [
                      {
                        name = "channel";
                        value = "unstable";
                      }
                      {
                        name = "query";
                        value = "{searchTerms}";
                      }
                    ];
                  }
                ];
                icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                definedAliases = [ "@np" ];
              };
              "NixOS Options" = {
                urls = [
                  {
                    template = "https://search.nixos.org/options";
                    params = [
                      {
                        name = "channel";
                        value = "unstable";
                      }
                      {
                        name = "query";
                        value = "{searchTerms}";
                      }
                    ];
                  }
                ];
                icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                definedAliases = [ "@no" ];
              };
              "Home Manager Options" = {
                urls = [
                  {
                    template = "https://home-manager-options.extranix.com";
                    params = [
                      {
                        name = "release";
                        value = "master";
                      }
                      {
                        name = "query";
                        value = "{searchTerms}";
                      }
                    ];
                  }
                ];
                icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                definedAliases = [ "@hm" ];
              };
              "NixVim" = {
                urls = [
                  {
                    template = "https://nix-community.github.io/nixvim";
                    params = [
                      {
                        name = "search";
                        value = "{searchTerms}";
                      }
                    ];
                  }
                ];
                icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                definedAliases = [ "@nv" ];
              };
              "Noogle" = {
                urls = [
                  {
                    template = "https://noogle.dev/q";
                    params = [
                      {
                        name = "term";
                        value = "{searchTerms}";
                      }
                    ];
                  }
                ];
                icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                definedAliases = [ "@ng" ];
              };
              "NixOS Wiki" = {
                urls = [ { template = "https://wiki.nixos.org/w/index.php?search={searchTerms}"; } ];
                icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                definedAliases = [ "@nw" ];
              };
              "wikipedia".metaData.alias = "@wiki";
              "google".metaData.hidden = true;
              "amazondotcom-us".metaData.hidden = true;
              "bing".metaData.hidden = true;
              "ebay".metaData.hidden = true;
            };
          };
        };
      };

      xdg = {
        mimeApps = {
          enable = true;
          defaultApplications = {
            "text/html" = [ "librewolf.desktop" ];
            "application/xhtml+xml" = [ "librewolf.desktop" ];
            "x-scheme-handler/http" = [ "librewolf.desktop" ];
            "x-scheme-handler/https" = [ "librewolf.desktop" ];
            "x-scheme-handler/about" = [ "librewolf.desktop" ];
            "x-scheme-handler/unknown" = [ "librewolf.desktop" ];
          };
        };
      };
    };
}
