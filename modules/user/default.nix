# Packages installed for the main user only, not system-wide.
#   myConfig.user.packages = [ pkgs.ripgrep ];
# Keep in environment.systemPackages: anything with polkit actions (gparted),
# and on macOS GUI apps, which only get linked into /Applications from there.
{
  config,
  lib,
  username,
  ...
}:
{
  options.myConfig.user.packages = lib.mkOption {
    type = lib.types.listOf lib.types.package;
    default = [ ];
    example = lib.literalExpression "[ pkgs.ripgrep ]";
    description = "Packages for the main user's profile.";
  };

  config.users.users.${username}.packages = config.myConfig.user.packages;
}
