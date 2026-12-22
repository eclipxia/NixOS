# Anthropic's official Linux build (beta), repackaged from their apt repository.
# It runs in an FHS environment because the app downloads its own binaries
# (Claude Code for the Code tab) that expect a normal Linux filesystem.
#
# Updating: take Version and SHA256 from
# https://downloads.claude.ai/claude-desktop/apt/stable/dists/stable/main/binary-amd64/Packages
# (`nix hash convert --hash-algo sha256 <SHA256>`).
{
  lib,
  stdenvNoCC,
  fetchurl,
  dpkg,
  buildFHSEnv,
}:
let
  pname = "claude-desktop";
  version = "19.39161.7";

  unpacked = stdenvNoCC.mkDerivation {
    pname = "${pname}-unpacked";
    inherit version;
    src = fetchurl {
      url = "https://downloads.claude.ai/claude-desktop/apt/stable/pool/main/c/claude-desktop/claude-desktop_${version}_amd64.deb";
      hash = "sha256-4W42fbkU4pdvYxxobY+usFcvwfeDgtEPM1Jog3MMbbo=";
    };
    nativeBuildInputs = [ dpkg ];
    # Not `dpkg-deb -x`: it fails on the setuid chrome-sandbox.
    unpackCmd = "dpkg-deb --fsys-tarfile $curSrc | tar -x --no-same-permissions";
    sourceRoot = "usr";
    dontStrip = true;
    dontPatchELF = true;
    installPhase = ''
      mkdir -p $out
      cp -r lib share $out/
      # Can't be setuid from the store; Chromium uses user namespaces instead.
      rm $out/lib/claude-desktop/chrome-sandbox
    '';
  };
in
buildFHSEnv {
  inherit pname version;

  targetPkgs =
    pkgs: with pkgs; [
      alsa-lib
      at-spi2-atk
      at-spi2-core
      atk
      bubblewrap
      cairo
      cups
      dbus
      expat
      glib
      gtk3
      libdrm
      libgbm
      libGL
      libnotify
      libsecret
      libuuid
      libx11
      libxcb
      libxcomposite
      libxdamage
      libxext
      libxfixes
      libxkbcommon
      libxrandr
      libxtst
      nspr
      nss
      openssh
      pango
      pipewire
      socat
      systemd
      vulkan-loader
      wayland
      xdg-utils
      git
    ];

  runScript = "${unpacked}/lib/claude-desktop/claude-desktop";

  extraInstallCommands = ''
    mkdir -p $out/share
    cp -r ${unpacked}/share/applications ${unpacked}/share/icons $out/share/
    chmod -R u+w $out/share/applications
    sed -i "s|^Exec=[^ ]*|Exec=$out/bin/claude-desktop|" $out/share/applications/*.desktop
  '';

  passthru = { inherit unpacked; };

  meta = {
    description = "Claude desktop app";
    homepage = "https://claude.ai";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "claude-desktop";
  };
}
