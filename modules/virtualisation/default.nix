# libvirt/QEMU virtual machines, declared in the config. NixOS only.
#   myConfig.virtualisation.enable = true;
#   myConfig.virtualisation.vms.windows = { iso = "/path/to.iso"; };
#
# A rebuild creates the VMs that do not exist yet, powered off; start them from
# virt-manager. Existing VMs and disks are never changed or deleted, so edit
# those in virt-manager (or `virsh undefine --nvram <name>` and rebuild to
# recreate one; its disk is kept).
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.virtualisation;
  inherit (lib) mkOption types escapeShellArg;

  vmService =
    name: vm:
    let
      disk = "/var/lib/libvirt/images/${name}.qcow2";
      args = [
        "--connect=qemu:///system"
        "--name=${name}"
        "--memory=${toString vm.memory}"
        "--vcpus=${toString vm.cpus}"
        "--osinfo=${vm.os}"
        "--machine=q35"
        "--boot=firmware=efi,firmware.feature0.name=secure-boot,firmware.feature0.enabled=${lib.boolToYesNo vm.secureBoot}"
        "--tpm=default"
        "--disk=path=${disk},format=qcow2,boot.order=1"
        "--network=network=default"
        "--graphics=spice"
        # Only describe the VM, booting the disk first; `virsh define` adds it.
        "--import"
        "--print-xml"
      ]
      # The empty disk is not bootable, so the first boot falls through to this.
      ++ lib.optional (vm.iso != null) "--disk=path=${vm.iso},device=cdrom,boot.order=2";
    in
    lib.nameValuePair "libvirt-vm-${name}" {
      description = "Declare the ${name} virtual machine";
      wantedBy = [ "multi-user.target" ];
      requires = [ "libvirtd.service" ];
      after = [
        "libvirtd.service"
        "libvirt-default-network.service"
      ];
      path = [
        config.virtualisation.libvirtd.package
        config.virtualisation.libvirtd.qemu.package
        pkgs.virt-manager # virt-install
      ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };
      script = ''
        export LIBVIRT_DEFAULT_URI=qemu:///system
        if ! virsh dominfo ${escapeShellArg name} >/dev/null 2>&1; then
          mkdir -p /var/lib/libvirt/images
          [ -e ${escapeShellArg disk} ] ||
            qemu-img create -f qcow2 ${escapeShellArg disk} ${toString vm.disk}G
          xml=$(mktemp)
          trap 'rm -f "$xml"' EXIT
          virt-install ${lib.escapeShellArgs args} >"$xml"
          virsh define "$xml"
        fi
        virsh autostart ${lib.optionalString (!vm.autostart) "--disable"} ${escapeShellArg name}
      '';
    };
in
{
  options.myConfig.virtualisation = {
    enable = lib.mkEnableOption "libvirt/QEMU virtual machines and virt-manager";

    vms = mkOption {
      default = { };
      description = "Virtual machines to create, by name.";
      type = types.attrsOf (
        types.submodule {
          options = {
            memory = mkOption {
              type = types.ints.positive;
              default = 4096;
              description = "Memory in MiB.";
            };
            cpus = mkOption {
              type = types.ints.positive;
              default = 4;
              description = "Virtual CPUs.";
            };
            disk = mkOption {
              type = types.ints.positive;
              default = 64;
              description = "Disk size in GiB. The file grows as it is used.";
            };
            iso = mkOption {
              type = types.nullOr types.str;
              default = null;
              description = "Install ISO, as a string so it is not copied into the Nix store.";
            };
            os = mkOption {
              type = types.str;
              default = "detect=on,require=off";
              example = "win11";
              description = "virt-install --osinfo value; see `virt-install --osinfo list`.";
            };
            secureBoot = mkOption {
              type = types.bool;
              default = false;
              description = "UEFI secure boot. Windows 11 wants it; many Linux ISOs do not boot with it.";
            };
            autostart = mkOption {
              type = types.bool;
              default = false;
              description = "Start the VM when the host boots.";
            };
          };
        }
      );
    };
  };

  config = lib.mkIf cfg.enable {
    virtualisation.libvirtd = {
      enable = true;
      qemu.swtpm.enable = true; # emulated TPM
    };
    virtualisation.spiceUSBRedirection.enable = true; # pass USB devices to a VM
    programs.virt-manager.enable = true;

    # DNS and DHCP for guests on libvirt's NAT network.
    networking.firewall.interfaces.virbr0.allowedUDPPorts = [
      53
      67
    ];

    systemd.services = {
      # libvirt defines its "default" NAT network but leaves it stopped.
      libvirt-default-network = {
        description = "Start libvirt's default network";
        wantedBy = [ "multi-user.target" ];
        requires = [ "libvirtd.service" ];
        after = [ "libvirtd.service" ];
        path = [
          config.virtualisation.libvirtd.package
          pkgs.gnugrep
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };
        script = ''
          export LIBVIRT_DEFAULT_URI=qemu:///system
          virsh net-autostart default
          virsh net-list --name | grep -qx default || virsh net-start default
        '';
      };
    }
    // lib.mapAttrs' vmService cfg.vms;
  };
}
