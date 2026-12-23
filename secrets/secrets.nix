# Read by the agenix CLI only (not part of the system build): lists which keys
# can decrypt each file. After adding a name here, create it with
#   cd secrets && agenix -e <name>.age
let
  eclipxia = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJd5g9ugaSbL8KAzJb4BX5aeM8CBhw6W3JCSg6Fu169k";
  users = [ eclipxia ];
in
{
  # "wifi.age".publicKeys = users;
}
