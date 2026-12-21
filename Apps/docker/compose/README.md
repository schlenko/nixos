# Database containers

Nothing here is started, pulled or built at boot. `Apps/docker/docker.nix` only
installs Docker (`enableOnBoot = false`) and creates the data directories via
tmpfiles. Each stack is activated manually with `docker compose`.

The user `t` is in the `docker` group, so no `sudo` is needed.

## Stacks

| Directory   | Host port       | Data directory              | Secrets file                             |
|-------------|-----------------|-----------------------------|------------------------------------------|
| `mssql2017` | `127.0.0.1:1433`| `/var/lib/docker/mssql`     | `/var/lib/docker/secrets/mssql.env`      |
| `mssql2022` | `127.0.0.1:1434`| `/var/lib/docker/mssql2022` | `/var/lib/docker/secrets/mssql2022.env`  |
| `mysql`     | `127.0.0.1:3306`| `/var/lib/docker/mysql`     | `/var/lib/docker/secrets/mysql.env`      |

`/var/lib/docker/sql_import` is mounted into every container at `/sql_import`.

## One-time setup per stack

Create the secrets file (not in Git):

```sh
sudo nano /var/lib/docker/secrets/mssql.env     # MSSQL_SA_PASSWORD=...
sudo chown root:docker /var/lib/docker/secrets/mssql.env
sudo chmod 640 /var/lib/docker/secrets/mssql.env
```

`docker compose` reads `env_file` as the invoking user, so the files must be
readable by the `docker` group (otherwise run the commands below with `sudo`).

Variables expected:

- `mssql.env`, `mssql2022.env`: `MSSQL_SA_PASSWORD=YourStrongPasswordHere`
- `mysql.env`: `MYSQL_ROOT_PASSWORD=...` (plus any `MYSQL_DATABASE` / `MYSQL_USER` / `MYSQL_PASSWORD`)

The password is only applied when the data directory is initialized. Changing it
later does not change the password of an existing database.

## Usage

```sh
cd /etc/nixos/Apps/docker/compose/mssql2017

docker compose up -d        # start (pulls the image on first run)
docker compose logs -f      # follow logs
docker compose ps           # status
docker compose stop         # stop, keep the container
docker compose down         # stop and remove the container (data persists)
```

`mssql2022` is built from the local `Dockerfile` (SQL Server 2022 Developer +
Full-Text Search). `docker compose up -d` builds it on first use; afterwards the
layer cache is reused. To rebuild after editing the Dockerfile:

```sh
cd /etc/nixos/Apps/docker/compose/mssql2022
docker compose build --pull
docker compose up -d
```

To update the pulled images:

```sh
docker compose pull && docker compose up -d
```

## Connecting

- SQL Server 2017: `localhost,1433`, user `sa`
- SQL Server 2022: `localhost,1434`, user `sa`
- MySQL: `localhost:3306`, user `root`

Use separate least-privilege logins for applications.

`RestoreDatabase.sql` is a template for restoring a `.bak` dropped into
`/var/lib/docker/sql_import`.
