{ inputs, ... }:
{
  perSystem =
    { pkgs, ... }:
    let
      firefoxMod = import ../homeModules/desktop/firefox.nix { inherit inputs; };
      hm = inputs.home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [
          firefoxMod.flake.homeModules.firefox
          {
            home.username = "test";
            home.homeDirectory = "/home/test";
            home.stateVersion = "25.11";
          }
        ];
      };
      mimeapps = hm.config.xdg.configFile."mimeapps.list".source;
    in
    {
      checks.firefox-default-browser = pkgs.runCommand "firefox-default-browser" { } ''
        awk '
          /^\[/ { section = $0 }
          section == "[Default Applications]" && $0 == "x-scheme-handler/https=firefox.desktop" { https = 1 }
          section == "[Default Applications]" && $0 == "x-scheme-handler/http=firefox.desktop" { http = 1 }
          section == "[Default Applications]" && $0 == "text/html=firefox.desktop" { html = 1 }
          section == "[Default Applications]" && $0 == "x-scheme-handler/about=firefox.desktop" { about = 1 }
          section == "[Default Applications]" && $0 == "x-scheme-handler/unknown=firefox.desktop" { unknown = 1 }
          END { exit !(https && http && html && about && unknown) }
        ' ${mimeapps}
        touch $out
      '';
    };
}
