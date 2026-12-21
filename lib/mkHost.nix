# Builds a nixosSystem or darwinSystem from the same description.
#   mkHost { hostname = "..."; system = "x86_64-linux"; username = "..."; }
{ inputs }:
{
  hostname,
  system,
  username,
}:
let
  inherit (inputs.nixpkgs) lib;
  isDarwin = lib.hasSuffix "-darwin" system;

  builder = if isDarwin then inputs.nix-darwin.lib.darwinSystem else lib.nixosSystem;
in
builder {
  inherit system;
  specialArgs = { inherit inputs hostname username; };
  modules = [
    (if isDarwin then inputs.nvf.darwinModules.default else inputs.nvf.nixosModules.default)
    ../modules/common
    (if isDarwin then ../modules/darwin else ../modules/nixos)
    ../hosts/${hostname}
    {
      networking.hostName = hostname;
    }
  ];
}
