# DaVinci Resolve, the video editor. NixOS only (nixpkgs has x86_64 Linux only).
#   myConfig.apps.davinci-resolve.enable = true;
#   myConfig.apps.davinci-resolve.studio = true; # paid version, needs a licence
#
# The first build downloads a few GB from Blackmagic. It needs a GPU driver from
# myConfig.graphics, and XWayland on Wayland compositors.
# The free Linux version cannot open H.264/H.265 footage, and neither version
# decodes AAC audio; convert such clips first, for example:
#   ffmpeg -i in.mp4 -c:v dnxhd -profile:v dnxhr_hq -pix_fmt yuv422p -c:a pcm_s16le out.mov
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.apps.davinci-resolve;

  package = if cfg.studio then pkgs.davinci-resolve-studio else pkgs.davinci-resolve;
in
{
  options.myConfig.apps.davinci-resolve = {
    enable = lib.mkEnableOption "DaVinci Resolve";

    studio = lib.mkEnableOption "DaVinci Resolve Studio instead of the free version";
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ package ];

    # Access to Blackmagic panels, the Speed Editor and the Editor Keyboard.
    services.udev.packages = [ package ];

    # Resolve computes on the GPU. NVIDIA's driver brings CUDA and OpenCL itself;
    # AMD and Intel need an OpenCL runtime.
    hardware.graphics.extraPackages =
      lib.optional config.myConfig.graphics.amd.enable pkgs.rocmPackages.clr.icd
      ++ lib.optional config.myConfig.graphics.intel.enable pkgs.intel-compute-runtime;
  };
}
