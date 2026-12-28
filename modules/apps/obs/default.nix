# OBS Studio with a pick of popular plugins. NixOS only (imported from
# modules/nixos; nixpkgs has no macOS build).
#   myConfig.apps.obs.enable = true;
#   myConfig.apps.obs.plugins.obs-backgroundremoval.enable = true;
#   myConfig.apps.obs.initialConfig = ./obs; # a copy of ~/.config/obs-studio
#
# OBS rewrites its settings, so initialConfig is copied into place on first
# launch instead of being linked from the store. An existing config is never
# touched: to apply it over one, move ~/.config/obs-studio away and start OBS.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.apps.obs;

  # Named as in pkgs.obs-studio-plugins.
  plugins = {
    advanced-scene-switcher = "Advanced Scene Switcher (switch scenes and run macros automatically)";
    distroav = "DistroAV (NDI video over the network)";
    droidcam-obs = "DroidCam (use a phone as a camera)";
    input-overlay = "Input Overlay (show keyboard, mouse and gamepad input)";
    obs-backgroundremoval = "Background Removal (virtual green screen)";
    obs-composite-blur = "Composite Blur (blur filters)";
    obs-move-transition = "Move Transition (animate sources between scenes)";
    obs-multi-rtmp = "Multiple RTMP outputs (stream to several services at once)";
    obs-pipewire-audio-capture = "PipeWire Audio Capture (record single applications' audio)";
    obs-shaderfilter = "Shaderfilter (custom shader effects)";
    obs-source-record = "Source Record (record one source to its own file)";
    obs-vaapi = "VA-API encoding through GStreamer (AMD and Intel)";
    obs-vkcapture = "Game capture for Vulkan and OpenGL (launch with obs-gamecapture %command%)";
    wlrobs = "Screen capture for wlroots compositors such as sway and Hyprland";
  };

  # Without CUDA support nixpkgs' OBS cannot find the NVIDIA driver libraries, so
  # the NVENC encoders are missing. Turning it on rebuilds OBS from source.
  obs =
    if config.myConfig.graphics.nvidia.enable then
      pkgs.obs-studio.override { cudaSupport = true; }
    else
      pkgs.obs-studio;

  # "@HOME@" in a profile stands for the user's home directory.
  seed = pkgs.writeShellScript "obs-seed" ''
    export PATH=${
      lib.makeBinPath [
        pkgs.coreutils
        pkgs.gnused
      ]
    }
    dir="''${XDG_CONFIG_HOME:-$HOME/.config}/obs-studio"
    if [ ! -e "$dir/basic" ]; then
      mkdir -p "$dir"
      cp -r --no-preserve=mode ${cfg.initialConfig}/. "$dir"
      sed -i "s|@HOME@|$HOME|g" "$dir"/basic/profiles/*/basic.ini
    fi
  '';

  wrapperArgs =
    lib.optionals cfg.browserDocks [
      "--set"
      "QT_QPA_PLATFORM"
      "xcb"
    ]
    ++ lib.optionals (cfg.initialConfig != null) [
      "--run"
      "${seed}"
    ];

  enabled = lib.filter (name: cfg.plugins.${name}.enable) (lib.attrNames plugins);
in
{
  options.myConfig.apps.obs = {
    enable = lib.mkEnableOption "OBS Studio";

    virtualCamera = lib.mkEnableOption "the virtual camera (loads the v4l2loopback kernel module)";

    browserDocks = lib.mkEnableOption ''
      browser docks (Docks > Custom Browser Docks, e.g. Twitch chat). OBS hides
      them when it runs natively on Wayland, so this starts OBS under XWayland
      (needs xwayland-satellite, Xwayland or similar)
    '';

    plugins = lib.mapAttrs (_: description: {
      enable = lib.mkEnableOption description;
    }) plugins;

    initialConfig = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = "Profiles, scenes and settings for a machine that has no OBS config yet.";
    };

    extraPlugins = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      example = lib.literalExpression "[ pkgs.obs-studio-plugins.waveform ]";
      description = "Other plugins to load.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.obs-studio = {
      enable = true;
      package =
        if wrapperArgs == [ ] then
          obs
        else
          pkgs.symlinkJoin {
            name = "obs-studio-wrapped-${obs.version}";
            paths = [ obs ];
            nativeBuildInputs = [ pkgs.makeWrapper ];
            postBuild = "wrapProgram $out/bin/obs ${lib.escapeShellArgs wrapperArgs}";
            inherit (obs) meta version;
          };
      enableVirtualCamera = cfg.virtualCamera;
      plugins = map (name: pkgs.obs-studio-plugins.${name}) enabled ++ cfg.extraPlugins;
    };

    # The obs-gamecapture launcher and Vulkan layer have to be on the system too.
    environment.systemPackages = lib.optional cfg.plugins.obs-vkcapture.enable pkgs.obs-studio-plugins.obs-vkcapture;
  };
}
