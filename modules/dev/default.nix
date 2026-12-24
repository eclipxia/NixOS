# Language runtimes and SDKs, shared by NixOS and nix-darwin. Nothing is
# installed until a host asks for it:
#   myConfig.dev.java.versions = [ "17" "21" ];
#   myConfig.dev.csharp.sdks = [ "9.0" "10.0" ];
#   myConfig.dev.devenv.enable = true;
#   myConfig.dev.secretspec.enable = true;
{ ... }:
{
  imports = [
    ./java.nix
    ./csharp.nix
    ./devenv.nix
    ./secretspec.nix
  ];
}
