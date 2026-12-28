# Language runtimes and SDKs.
{
  myConfig.dev = {
    devenv.enable = true; # devenv + direnv; see devenv.sh
    secretspec.enable = true; # secretspec.dev
    java = {
      versions = [
        "17"
        "21"
        "25"
      ]; # any of "8" "11" "17" "21" "25", also linked at /etc/jdks/<v>
      gradle.enable = true;
    };
    csharp = {
      sdks = [
        "8.0"
        "10.0"
      ]; # any of "8.0" "9.0" "10.0"
    };
  };
}
