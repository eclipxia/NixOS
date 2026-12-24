# SecretSpec (https://secretspec.dev): projects declare the secrets they need in
# a committed secretspec.toml, and each machine picks the provider (keyring,
# 1Password, Proton Pass, ...). Run a command with them: `secretspec run -- cmd`.
#   myConfig.dev.secretspec.enable = true;
{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.myConfig.dev.secretspec.enable = lib.mkEnableOption "the secretspec CLI";

  config = lib.mkIf config.myConfig.dev.secretspec.enable {
    environment.systemPackages = [ pkgs.secretspec ];
  };
}
