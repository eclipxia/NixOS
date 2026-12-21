# .NET for C#. All selected SDKs and runtimes are combined into one `dotnet`,
# so `dotnet --list-sdks` shows every version and global.json picks per project.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.dev.csharp;
  dn = pkgs.dotnetCorePackages;
  versions = [
    "8.0"
    "9.0"
    "10.0"
  ];
  attr = kind: v: dn.${kind + "_" + lib.replaceStrings [ "." ] [ "_" ] v};
  versionList =
    description:
    lib.mkOption {
      type = lib.types.listOf (lib.types.enum versions);
      default = [ ];
      inherit description;
    };
  selected =
    map (attr "sdk") cfg.sdks
    ++ map (attr "runtime") cfg.runtimes
    ++ map (attr "aspnetcore") cfg.aspnetcore;
in
{
  options.myConfig.dev.csharp = {
    sdks = versionList "SDKs (compiler, `dotnet build`, `dotnet run`). An SDK includes its own runtime.";
    runtimes = versionList "Extra runtimes without an SDK, for running apps built elsewhere.";
    aspnetcore = versionList "Extra ASP.NET Core runtimes.";
    telemetryOptOut = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Set DOTNET_CLI_TELEMETRY_OPTOUT.";
    };
  };

  config = lib.mkIf (selected != [ ]) {
    environment = {
      systemPackages = [ (dn.combinePackages selected) ];
      variables = lib.mkIf cfg.telemetryOptOut {
        DOTNET_CLI_TELEMETRY_OPTOUT = "1";
      };
    };
  };
}
