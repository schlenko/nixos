{ ... }:

{
  # Docker itself is installed but does not run at boot.
  # Starting a compose stack via the docker CLI activates the
  # socket/daemon on demand; nothing is pulled or built at boot.
  virtualisation.docker = {
    enable = true;
    enableOnBoot = false;
  };

  # Persistent data + bind-mount targets used by the compose stacks in
  # ./compose. Only directories are managed here, no containers.
  #   10001   -> mssql user inside the SQL Server images
  #   999:999 -> mysql user inside the mysql image
  systemd.tmpfiles.rules = [
    "d /var/lib/docker/mssql 0750 10001 0 -"
    "d /var/lib/docker/mssql2022 0750 10001 0 -"
    "d /var/lib/docker/mysql 0750 999 999 -"
    "d /var/lib/docker/sql_import 0755 root root -"
    # group-readable: "docker compose" reads env_file as the invoking user,
    # and members of the docker group already have root-equivalent access
    # through the daemon socket
    "d /var/lib/docker/secrets 0750 root docker -"
  ];
}
