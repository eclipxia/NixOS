# Which kernel to boot (see modules/kernel/variants/ for every choice).
{
  myConfig.kernel = {
    variant = "default"; # default | lts | latest | zen | xanmod | xanmod-latest | testing | pinned | custom
    pinnedVersion = "6.12"; # only for variant = "pinned"

    params = [ ]; # e.g. [ "quiet" "mitigations=off" ]
    blacklist = [ ]; # e.g. [ "nouveau" ]
    initrdModules = [ ]; # e.g. [ "amdgpu" ] for a GPU in early boot
    loadModules = [ ];
    extraModulePackages = [ ]; # e.g. [ config.boot.kernelPackages.v4l2loopback ]
    # custom = pkgs.linuxPackagesFor (pkgs.linux_6_12.override { ... }); # for variant = "custom"
    sysctl = { }; # e.g. { "vm.swappiness" = 10; }
    redistributableFirmware = null; # true for Wi-Fi/GPU/Bluetooth blobs on most laptops
  };
}
