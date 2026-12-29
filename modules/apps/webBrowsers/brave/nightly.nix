# Brave Nightly is not in nixpkgs: this builds Brave's nightly .deb with the
# recipe nixpkgs uses for stable Brave. ./update-nightly.sh moves the pin.
{ pkgs }:
let
  pin = lib.importJSON ./nightly.json;
  inherit (pkgs) lib;
  recipe = import "${pkgs.path}/pkgs/applications/networking/browsers/brave/make-brave.nix" {
    pname = "brave-browser-nightly";
    inherit (pin) version;
    archives.x86_64-linux = {
      url = "https://github.com/brave/brave-browser/releases/download/v${pin.version}/brave-browser-nightly_${pin.version}_amd64.deb";
      inherit (pin) hash;
    };
    optStem = "brave-nightly";
    fileStem = "brave-browser-nightly";
    appIdStem = "com.brave.Browser.nightly";
    darwinStem = "Brave Browser Nightly";
    changelogFile = "CHANGELOG_DESKTOP.md";
    homepage = "https://brave.com/download-nightly/";
    innerBinary = "brave";
  };
in
(pkgs.callPackage recipe { }).overrideAttrs (old: {
  # Where the nightly .deb differs from the stable one the recipe expects.
  installPhase =
    builtins.replaceStrings
      [ "/usr/bin/brave-browser-stable" "/product_logo_\${icon}.png" ]
      [ "/usr/bin/brave-browser-nightly" "/product_logo_\${icon}_nightly.png" ]
      old.installPhase;
})
