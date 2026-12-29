{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.apps.webBrowsers.brave;
in
{
  options.myConfig.apps.webBrowsers.brave = {
    enable = lib.mkEnableOption "brave";

    nightly.enable = lib.mkEnableOption "Brave Nightly, next to or instead of stable Brave";

    origin.enable = lib.mkEnableOption "Brave Origin, Brave without the AI, wallet, Rewards and VPN extras";

    extensions = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "eimadpbcbfnmbkopoojfekhnkhdbieeh" ]; # Dark Reader
      description = ''
        Chrome Web Store extension IDs, installed and kept installed through
        Brave's managed policy (programs.chromium only writes Chromium's
        policy directory, so Brave gets its own). They install the next time
        Brave starts, and need network access.
      '';
    };
  };

  config = lib.mkIf (cfg.enable || cfg.nightly.enable || cfg.origin.enable) {
    environment.systemPackages =
      lib.optional cfg.enable pkgs.brave
      ++ lib.optional cfg.origin.enable pkgs.brave-origin
      ++ lib.optional cfg.nightly.enable (import ./nightly.nix { inherit pkgs; });
    # Every Brave build reads this policy.
    environment.etc."brave/policies/managed/extensions.json" = lib.mkIf (cfg.extensions != [ ]) {
      text = builtins.toJSON {
        ExtensionInstallForcelist = map (
          id: "${id};https://clients2.google.com/service/update2/crx"
        ) cfg.extensions;
      };
    };
  };
}
