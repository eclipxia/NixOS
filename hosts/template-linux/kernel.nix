# Which kernel to boot (see modules/nixos/kernel/variants/ for every choice).
{
  myConfig.kernel = {
    variant = "default"; # default | lts | latest | zen | xanmod | xanmod-latest | testing | pinned | custom
    pinnedVersion = "6.12"; # only for variant = "pinned"

    params = [ ]; # e.g. [ "quiet" "mitigations=off" ]
    blacklist = [ ]; # e.g. [ "nouveau" ]
    initrdModules = [ ]; # e.g. [ "amdgpu" ] for a GPU in early boot
    loadModules = [ ];
    sysctl = { }; # e.g. { "vm.swappiness" = 10; }
    redistributableFirmware = null; # true for Wi-Fi/GPU/Bluetooth blobs on most laptops
  };
}
