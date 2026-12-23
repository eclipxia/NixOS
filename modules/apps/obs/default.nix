# OBS Studio with a pick of popular plugins. NixOS only (imported from
# modules/nixos; nixpkgs has no macOS build).
#   myConfig.apps.obs.enable = true;
#   myConfig.apps.obs.plugins.obs-backgroundremoval.enable = true;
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
        if cfg.browserDocks then
          pkgs.symlinkJoin {
            name = "obs-studio-xcb-${pkgs.obs-studio.version}";
            paths = [ pkgs.obs-studio ];
            nativeBuildInputs = [ pkgs.makeWrapper ];
            postBuild = "wrapProgram $out/bin/obs --set QT_QPA_PLATFORM xcb";
            inherit (pkgs.obs-studio) meta version;
          }
        else
          pkgs.obs-studio;
      enableVirtualCamera = cfg.virtualCamera;
      plugins = map (name: pkgs.obs-studio-plugins.${name}) enabled ++ cfg.extraPlugins;
    };

    # The obs-gamecapture launcher and Vulkan layer have to be on the system too.
    environment.systemPackages = lib.optional cfg.plugins.obs-vkcapture.enable pkgs.obs-studio-plugins.obs-vkcapture;
  };
}
