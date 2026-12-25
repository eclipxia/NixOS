# Language runtimes and SDKs.
{
  myConfig.dev = {
    devenv.enable = false; # devenv + direnv; see devenv.sh
    secretspec.enable = false; # secretspec.dev
    java = {
      versions = [ ]; # any of "8" "11" "17" "21" "25", also linked at /etc/jdks/<v>
      # default = "21"; # on PATH and JAVA_HOME; null = newest of versions
      gradle.enable = false;
      maven.enable = false;
    };
    csharp = {
      sdks = [ ]; # any of "8.0" "9.0" "10.0"
      runtimes = [ ]; # extra runtimes without an SDK
      aspnetcore = [ ];
      telemetryOptOut = true; # DOTNET_CLI_TELEMETRY_OPTOUT
    };
  };
}
