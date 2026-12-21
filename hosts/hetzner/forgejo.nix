# Forgejo (git server) behind Caddy. Git over SSH uses the system sshd on port 22.
let
  ip = "2.31.235.133";

  # Switch to a real domain once DNS points at the server: set this to
  # "git.example.com" and Caddy fetches a certificate on its own.
  domain = "git.eclipxia.dev";

  host = if domain == null then ip else domain;
  scheme = if domain == null then "http" else "https";
  siteAddress = if domain == null then ":80" else domain;
in
{
  services.forgejo = {
    enable = true;
    database.type = "sqlite3";
    lfs.enable = true;

    # Daily archive of repos and database under /var/lib/forgejo/dump.
    # Copy it off the server too; it does not protect against losing the disk.
    dump.enable = true;

    settings = {
      server = {
        DOMAIN = host;
        ROOT_URL = "${scheme}://${host}/";
        HTTP_ADDR = "127.0.0.1";
        HTTP_PORT = 3000;
        SSH_DOMAIN = host;
      };
      # Create the first admin from the CLI, then nobody can sign up.
      service.DISABLE_REGISTRATION = true;
    };
  };

  services.caddy = {
    enable = true;
    virtualHosts.${siteAddress}.extraConfig = ''
      reverse_proxy 127.0.0.1:3000
    '';
  };
}
