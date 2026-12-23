# age-encrypted secrets (agenix). Encrypted files live in ./secrets at the repo
# root and are decrypted to /run/agenix/<name> at activation.
#   myConfig.security.secrets.enable = true;
#   myConfig.security.secrets.files.wifi.file = ../../secrets/wifi.age;
# Create/edit one with:  cd secrets && agenix -e wifi.age
{
  config,
  lib,
  inputs,
  pkgs,
  username,
  ...
}:
let
  cfg = config.myConfig.security.secrets;
in
{
  imports = [ inputs.agenix.nixosModules.default ];

  options.myConfig.security.secrets = {
    enable = lib.mkEnableOption "agenix secrets";

    identityPaths = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ "/home/${username}/.ssh/id_ed25519" ];
      description = ''
        Private keys used to decrypt at activation. Each must match a
        recipient in secrets/secrets.nix.
      '';
    };

    files = lib.mkOption {
      type = lib.types.attrsOf lib.types.attrs;
      default = { };
      example = lib.literalExpression ''{ wifi.file = ../../secrets/wifi.age; }'';
      description = "Passed to age.secrets: name -> { file, owner, group, mode, path }.";
    };
  };

  config = lib.mkIf cfg.enable {
    age = {
      inherit (cfg) identityPaths;
      secrets = cfg.files;
    };
    environment.systemPackages = [ inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default ];
  };
}
