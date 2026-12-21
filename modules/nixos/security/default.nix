# NixOS-only security modules. Everything is off until a host enables it:
#   myConfig.security.firewall.enable = true;
{
  imports = [
    ./firewall
    ./antivirus
    ./apparmor
    ./logs
    ./networkMonitoring
  ];
}
