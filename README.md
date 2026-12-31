# Palworld Dedicated Server Docker

> [!IMPORTANT]
>
> ## Fully compatible with Palworld 1.0 release
>
> Please check
> [issue](https://github.com/thijsvanloef/palworld-server-docker/issues/834)
> to see if there are any known issues with the 1.0 release of Palworld.

[![Release](https://img.shields.io/github/v/release/thijsvanloef/palworld-server-docker)](https://github.com/thijsvanloef/palworld-server-docker/releases)
[![Docker Pulls](https://img.shields.io/docker/pulls/thijsvanloef/palworld-server-docker)](https://hub.docker.com/r/thijsvanloef/palworld-server-docker)
[![Docker Stars](https://img.shields.io/docker/stars/thijsvanloef/palworld-server-docker)](https://hub.docker.com/r/thijsvanloef/palworld-server-docker)
[![Image Size](https://img.shields.io/docker/image-size/thijsvanloef/palworld-server-docker/latest)](https://hub.docker.com/r/thijsvanloef/palworld-server-docker/tags)
[![Discord](https://img.shields.io/discord/1200397673329594459?logo=discord&label=Discord&link=https%3A%2F%2Fdiscord.gg%2FUxBxStPAAE)](https://discord.com/invite/UxBxStPAAE)

[![CodeFactor](https://www.codefactor.io/repository/github/thijsvanloef/palworld-server-docker/badge)](https://www.codefactor.io/repository/github/thijsvanloef/palworld-server-docker)
[![Release](https://github.com/thijsvanloef/palworld-server-docker/actions/workflows/release.yml/badge.svg)](https://github.com/thijsvanloef/palworld-server-docker/actions/workflows/release.yml)
[![Linting](https://github.com/thijsvanloef/palworld-server-docker/actions/workflows/linting.yml/badge.svg)](https://github.com/thijsvanloef/palworld-server-docker/actions/workflows/linting.yml)
[![Security](https://github.com/thijsvanloef/palworld-server-docker/actions/workflows/security.yml/badge.svg)](https://github.com/thijsvanloef/palworld-server-docker/actions/workflows/security.yml)

[![Docker Hub](https://img.shields.io/badge/Docker_Hub-palworld-blue?logo=docker)](https://hub.docker.com/r/thijsvanloef/palworld-server-docker)
[![GHCR](https://img.shields.io/badge/GHCR-palworld-blue?logo=docker)](https://github.com/thijsvanloef/palworld-server-docker/pkgs/container/palworld-server-docker)
[![Artifact Hub](https://img.shields.io/endpoint?url=https://artifacthub.io/badge/repository/palworld-server-chart)](https://artifacthub.io/packages/search?repo=palworld-server-chart)

[Chat with the community on Discord](https://discord.gg/UxBxStPAAE)

This is a Docker container to help you get started with hosting your own
[Palworld](https://store.steampowered.com/app/1623730/Palworld/) dedicated server.

This Docker container has been tested and will work on the following OS:

* Linux (Ubuntu/Debian)
* Windows 10,11
* MacOS (including Apple Silicon M1/M2/M3).
* Raspberry Pi 4/5

This container has also been tested and will work on both `x64` and `ARM64` based CPU architecture.

> [!IMPORTANT]
> Get up and running in no time with the [Quickstart Guide](https://palworld-server-docker.loef.dev/)!

## Sponsors

| Company                                                                                                                                                                                                                                                                                                                       | About                                                                                                                                                                                                                                            |
|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| <!-- markdownlint-disable-line --><a href="https://indifferentbroccoli.com/palworld-server-hosting"><img src="https://github.com/thijsvanloef/palworld-server-docker/assets/58031337/f091b205-d6be-49fe-a508-4a23087023a1" width="150px" alt="Indifferent Broccoli" /></a><p align="center">indifferent broccoli \(\:\|\)</p> | Thank you to our sponsor indifferent broccoli. If you decide to rent a Palworld server, rather than host yourself, try indifferent broccoli's [Palword server hosting](https://indifferentbroccoli.com/palworld-server-hosting) 2-day free trial |

### Massive shoutout to the following individual sponsors

<p align="left"><!-- markdownlint-disable-line --><!-- markdownlint-disable-next-line -->
<!-- sponsors --><a href="https://github.com/AshishT112203"><img src="https://github.com/AshishT112203.png" width="50px" alt="AshishT112203" /></a>&nbsp;&nbsp;<a href="https://github.com/indifferentbroc"><img src="https://github.com/indifferentbroc.png" width="50px" alt="indifferentbroc" /></a>&nbsp;&nbsp;<!-- sponsors -->
</p>

## Official Documentation

[![Documentation](https://github.com/thijsvanloef/palworld-server-docker/assets/58031337/b92d76d1-5efb-438d-9ffd-5385544a831b)](https://palworld-server-docker.loef.dev/)

## Server Requirements

| Resource | Minimum | Recommended                              |
|----------|---------|------------------------------------------|
| CPU      | 4 cores | 4+ cores                                 |
| RAM      | 16GB    | Recommend over 32GB for stable operation |
| Storage  | 8GB     | 20GB                                     |

## How to use

Keep in mind that you'll need to change the [environment variables](#environment-variables).

### Image tags

Use image tags by runtime target:

* `thijsvanloef/palworld-server-docker:latest` - Linux runtime (amd64/arm64)
* `thijsvanloef/palworld-server-docker:wine` - Windows runtime on Wine (amd64 only)

> [!NOTE]
> Please note that the `wine` tag version includes Wine itself, resulting in a larger image size.

Versioned tags follow the same pattern:

* `vX.Y.Z` for Linux
* `vX.Y.Z-wine` for Wine (Windows)

### Docker Compose

This repository includes an example [compose.yaml](/compose.yaml) file you can use to set up your server.

```yml
---
services:
  palworld:
    image: thijsvanloef/palworld-server-docker:latest
    restart: unless-stopped
    container_name: palworld-server
    stop_grace_period: 30s  # Set to however long you are willing to wait for the container to gracefully stop
    ports:
      - 8211:8211/udp
      - 27015:27015/udp  # Required if you want your server to show up in the community servers tab
      # - 8212:8212/tcp  # REST API enabled port, enabled by default. DO NOT PORT FORWARD THIS.
    environment:
      PUID: 1000
      PGID: 1000
      PORT: 8211  # Optional but recommended
      PLAYERS: 16  # Optional but recommended
      SERVER_PASSWORD: "worldofpals"  # Optional but recommended
      REST_API_ENABLED: true
      REST_API_PORT: 8212
      TZ: "UTC"
      ADMIN_PASSWORD: "adminPasswordHere"
      COMMUNITY: false  # Enable this if you want your server to show up in the community servers tab, USE WITH SERVER_PASSWORD!
      # PUBLIC_PORT: 8211 # If enabling community server and using a different public port you must change this
      SERVER_NAME: "palworld-server-docker by Thijs van Loef"
      SERVER_DESCRIPTION: "palworld-server-docker by Thijs van Loef"
      CROSSPLAY_PLATFORMS: "(Steam,Xbox,PS5,Mac)"
      LOG_LEVEL: "INFO"  # DEBUG/INFO/WARN/ERROR. Please be aware that DEBUG will log all command arguments, including secrets, to the logs. Share with caution.
    volumes:
      - ./palworld:/palworld/
```

As an alternative, you can copy the [.env.example](.env.example) file to a new file called **.env** file.
Modify it to your needs, check out the [environment variables](#environment-variables) section to check the correct
values. Modify your [compose.yaml](compose.yaml) to this:

```yml
services:
   palworld:
      image: thijsvanloef/palworld-server-docker:latest
      restart: unless-stopped
      container_name: palworld-server
      stop_grace_period: 30s # Set to however long you are willing to wait for the container to gracefully stop
      ports:
        - 8211:8211/udp
        - 27015:27015/udp
        # - 8212:8212/tcp  # Port for REST API if REST_API_ENABLED: true
      env_file:
         -  .env
      volumes:
         - ./palworld:/palworld/
```

The root compose file now includes two files:

* [compose.yaml](compose.yaml) as the default Linux service.
* [wine.yaml](wine.yaml) extended for Wine from the [compose.yaml](compose.yaml).

### Docker Run

Change every <> to your own configuration

```bash
docker run -d \
    --name palworld-server \
    -p 8211:8211/udp \
    -p 27015:27015/udp \
    -v ./palworld:/palworld/ \
    -e PUID=1000 \
    -e PGID=1000 \
    -e PORT=8211 \
    -e PLAYERS=16 \
    -e REST_API_ENABLED=true \
    -e REST_API_PORT=8212 \
    -e TZ=UTC \
    -e ADMIN_PASSWORD="adminPasswordHere" \
    -e SERVER_PASSWORD="worldofpals" \
    -e COMMUNITY=false \
    -e SERVER_NAME="palworld-server-docker by Thijs van Loef" \
    -e SERVER_DESCRIPTION="palworld-server-docker by Thijs van Loef" \
    -e CROSSPLAY_PLATFORMS="(Steam,Xbox,PS5,Mac)" \
    --restart unless-stopped \
    --stop-timeout 30 \
    thijsvanloef/palworld-server-docker:latest
```

As an alternative, you can copy the [.env.example](.env.example) file to a new file called **.env** file.
Modify it to your needs, check out the [environment variables](#environment-variables) section to check the
correct values. Change your docker run command to this:

```bash
docker run -d \
    --name palworld-server \
    -p 8211:8211/udp \
    -p 27015:27015/udp \
    -v ./palworld:/palworld/ \
    --env-file .env \
    --restart unless-stopped \
    --stop-timeout 30 \
    thijsvanloef/palworld-server-docker:latest
```

### Kubernetes

All files you will need to deploy this container to kubernetes are located in the [kubernetes folder](kubernetes/).

Follow the steps in the [README.md here](kubernetes/readme.md) to deploy it.

### Running without root

This is only for advanced users

It is possible to run this container and
[override the default user](https://docs.docker.com/engine/reference/run/#user) which is root in this image.

Because you are specifiying the user and group `PUID` and `PGID` are ignored.

If you want to find your UID: `id -u`
If you want to find your GID: `id -g`

You must set user to `NUMBERICAL_UID:NUMBERICAL_GID`

Below we assume your UID is 1000 and your GID is 1001

* In docker run add `--user 1000:1001 \` above the last line.
* In docker compose add `user: 1000:1001` above ports.

If you wish to run it with a different UID/GID than your own you will need to change the ownership of the directory that
is being bind: `chown UID:GID palworld/`
or by changing the permissions for all other: `chmod o=rwx palworld/`

#### Using helm chart

The official helm chart can be found in a seperate repository, [palworld-server-chart](https://github.com/Twinki14/palworld-server-chart)

### Environment variables

You can use the following values to change the settings of the server on boot.
It is highly recommended you set the following environment values before starting the server:

* PLAYERS
* PORT
* PUID
* PGID

| Variable                                   | Info                                                                                                                                                                                                | Default Values                                                                                     | Allowed Values                                                                                                    | Added in Version |
|--------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------|------------------|
| TZ                                         | Timezone used for time stamping backup server                                                                                                                                                       | UTC                                                                                                | See [TZ Identifiers](https://en.wikipedia.org/wiki/List_of_tz_database_time_zones#Time_Zone_abbreviations)        | 0.1.0            |
| PLAYERS*                                   | Max amount of players that are able to join the server                                                                                                                                              | 16                                                                                                 | 1-32                                                                                                              | 0.1.0            |
| PORT*                                      | UDP port that the server will expose                                                                                                                                                                | 8211                                                                                               | 1024-65535                                                                                                        | 0.1.0            |
| PUID*                                      | The uid of the user the server should run as                                                                                                                                                        | 1000                                                                                               | !0                                                                                                                | 0.6.0            |
| PGID*                                      | The gid of the group the server should run as                                                                                                                                                       | 1000                                                                                               | !0                                                                                                                | 0.6.0            |
| MULTITHREADING `DEPRECATED`**              | Deprecated compatibility flag. Use ENABLE_PERF_THREADING_ARGS and WORKER_THREADS_SERVER instead.                                                                                                    | false                                                                                              | true/false                                                                                                        | 0.1.0            |
| ENABLE_PERF_THREADING_ARGS                 | Enables performance-related threading startup arguments (`-useperfthreads -NoAsyncLoadingThread -UseMultithreadForDS`).                                                                             | false                                                                                              | true/false                                                                                                        | 2.1.0            |
| WORKER_THREADS_SERVER                      | Sets `-NumberOfWorkerThreadsServer`. Leave empty to use the game's default. When using deprecated MULTITHREADING=true, this defaults to all CPUs.                                                   |                                                                                                    | Positive integer                                                                                                  | 2.1.0            |
| NOSTEAM                                    | Adds `-nosteam` to server startup arguments when set to true. Useful for some migration/troubleshooting flows between server setups. Official Palworld docs currently do not document this argument.| false                                                                                              | true/false                                                                                                        | 2.8.0            |
| MOD_ENABLED                                | Enables Mod                                                                                                                                                                                         | true                                                                                               | true/false                                                                                                        | 2.8.0            |
| MOD_UPDATE_ON_BOOT                         | Update/Install the mods the docker container starts                                                                                                                                                 | true                                                                                               | true/false                                                                                                        | 2.8.0            |
| MOD_UPDATE_CRON_EXPRESSION                 | Setting affects frequency of automatic mod updates.                                                                                                                                                 |                                                                                                    | Needs a Cron-Expression - See [Configuring Automatic Backups with Cron](#configuring-automatic-backups-with-cron) | 2.8.0            |
| MOD_IDS                                    | Comma-separated Steam Workshop mod IDs to download and deploy.                                                                                                                                      |                                                                                                    | Comma-separated numeric IDs                                                                                       | 2.8.0            |
| MOD_URL_UE4SS                              | Sets the URL for the UE4SS Palworld package zip used by default.                                                                                                                                    | Leave blank to automatically use the latest [UE4SS-Palworld.zip](https://github.com/Okaetsu/RE-UE4SS/releases/latest) | .zip URL                                                                                                          | 2.8.0            |
| MOD_ID_PALSCHEMA                           | Sets the workshop ID for the PalSchema used by default.                                                                                                                                             | `3625280368`                                                                                       | Workshop ID                                                                                                       | 2.8.0            |
| MOD_USE_PALDEFENDER                        | Use "PalDefender" mod.                                                                                                                                                                              | false                                                                                              | true/false                                                                                                        | 2.8.0            |
| MOD_DEBUG                                  | Enables Mod debug logging                                                                                                                                                                           | false                                                                                              | true/false                                                                                                        | 2.8.0            |
| PALWORLD_ALLOW_NEGATIVE_DELTA_TIME         | Enables Palworld's built-in recovery for negative DeltaTime through an Engine ini override. This opt-in mitigation does not correct or synchronize the host or VM clock.                            | false                                                                                              | true/false                                                                                                        | 2.7.0            |
| COMMUNITY                                  | Whether or not the server shows up in the community server browser (USE WITH SERVER_PASSWORD)                                                                                                       | false                                                                                              | true/false                                                                                                        | 0.1.0            |
| PUBLIC_IP                                  | You can manually specify the global IP address of the network on which the server running. If not specified, it will be detected automatically. If it does not work well, try manual configuration. |                                                                                                    | x.x.x.x                                                                                                           | 0.1.0            |
| PUBLIC_PORT                                | You can manually specify the port number of the network on which the server running. If not specified, it will be detected automatically. If it does not work well, try manual configuration.       |                                                                                                    | 1024-65535                                                                                                        | 0.1.0            |
| SERVER_NAME                                | A name for your server                                                                                                                                                                              |                                                                                                    | "string"                                                                                                          | 0.1.0            |
| SERVER_DESCRIPTION                         | Your server Description                                                                                                                                                                             |                                                                                                    | "string"                                                                                                          | 0.1.0            |
| SERVER_PASSWORD                            | Secure your community server with a password                                                                                                                                                        |                                                                                                    | "string"                                                                                                          | 0.1.0            |
| ADMIN_PASSWORD                             | Secure administration access in the server with a password                                                                                                                                          |                                                                                                    | "string"                                                                                                          | 0.4.0            |
| UPDATE_ON_BOOT**                           | Update/Install the server when the docker container starts | true                                                                                               | true/false                                                                                                        | 0.3.0            |
| SETUP_ONLY                                 | Install/update the server (and mods, if enabled) and generate its config, then exit without starting it. Use with restart policy `no` | false                                                                                              | true/false                                                                                                        | 2.9.0            |
| RCON_ENABLED***                            | Enable RCON for the Palworld server                                                                                                                                                                 | false                                                                                              | true/false                                                                                                        | 0.1.0            |
| RCON_PORT                                  | RCON port to connect to                                                                                                                                                                             | 25575                                                                                              | 1024-65535                                                                                                        | 0.1.0            |
| REST_API_ENABLED                           | Enable REST API for the palworld server                                                                                                                                                             | true                                                                                               | true/false                                                                                                        | 0.35.0           |
| REST_API_PORT                              | REST API port to connect to                                                                                                                                                                         | 8212                                                                                               | 1024-65535                                                                                                        | 0.35.0           |
| API_PROXY_ENABLED                          | Enable the cached REST API proxy service. Requires AUTO_PAUSE_ENABLED, REST_API_ENABLED, and ADMIN_PASSWORD.                                                                                          | false                                                                                              | true/false                                                                                                        |                  |
| API_PROXY_PORT                             | Port for the cached REST API proxy; keep it separate from REST_API_PORT.                                                                                                                             | 8213                                                                                               | 1-65535                                                                                                           |                  |
| ENABLE_GAMEDATA_API                        | Enable the Palworld game data API by adding `-enable-gamedata-api` at server start.                                                                                                                 | false                                                                                              | true/false                                                                                                        | 2.1.0            |
| QUERY_PORT                                 | Query port used to communicate with Steam servers                                                                                                                                                   | 27015                                                                                              | 1024-65535                                                                                                        | 0.1.0            |
| ALLOW_CONNECT_PLATFORM `DEPRECATED`        | Specify if you are hosting a dedicated server for Steam or Xbox players                                                                                                                             | Steam                                                                                              | Steam/Xbox                                                                                                        | 0.38.0           |
| BACKUP_CRON_EXPRESSION                     | Setting affects frequency of automatic backups.                                                                                                                                                     | 0 0 \* \* \*                                                                                       | Needs a Cron-Expression - See [Configuring Automatic Backups with Cron](#configuring-automatic-backups-with-cron) | 0.19.0           |
| BACKUP_ENABLED                             | Enables automatic backups                                                                                                                                                                           | true                                                                                               | true/false                                                                                                        | 0.19.0           |
| USE_BACKUP_SAVE_DATA                       | Enables native automatic backups                                                                                                                                                                    | true                                                                                               | true/false                                                                                                        | 0.35.0           |
| DELETE_OLD_BACKUPS                         | Delete backups after a certain number of days                                                                                                                                                       | false                                                                                              | true/false                                                                                                        | 0.19.0           |
| OLD_BACKUP_DAYS                            | How many days to keep backups                                                                                                                                                                       | 30                                                                                                 | any positive integer                                                                                              | 0.19.0           |
| AUTO_UPDATE_CRON_EXPRESSION                | Setting affects frequency of automatic updates.                                                                                                                                                     | 0 \* \* \* \*                                                                                      | Needs a Cron-Expression - See [Configuring Automatic Backups with Cron](#configuring-automatic-backups-with-cron) | 0.20.0           |
| AUTO_UPDATE_ENABLED                        | Enables automatic updates                                                                                                                                                                           | false                                                                                              | true/false                                                                                                        | 0.20.0           |
| AUTO_UPDATE_WARN_MINUTES                   | How long to wait to update the server, after the player were informed. (This will be ignored, if no Players are connected)                                                                          | 30                                                                                                 | Integer                                                                                                           | 0.20.0           |
| AUTO_REBOOT_CRON_EXPRESSION                | Setting affects frequency of automatic updates.                                                                                                                                                     | 0 0 \* \* \*                                                                                       | Needs a Cron-Expression - See [Configuring Automatic Backups with Cron](#configuring-automatic-reboots-with-cron) | 0.21.0           |
| AUTO_REBOOT_ENABLED                        | Enables automatic reboots                                                                                                                                                                           | false                                                                                              | true/false                                                                                                        | 0.21.0           |
| AUTO_REBOOT_WARN_MINUTES                   | How long to wait to reboot the server, after the player were informed.                                                                                                                              | 5                                                                                                  | Integer                                                                                                           | 0.21.0           |
| AUTO_REBOOT_EVEN_IF_PLAYERS_ONLINE         | Restart the Server even if there are players online.                                                                                                                                                | false                                                                                              | true/false                                                                                                        | 0.21.0           |
| AUTO_PAUSE_ENABLED                         | Enables automatic pause (with ENABLE_PLAYER_LOGGING=true and REST_API_ENABLED=true required.)                                                                                                       | false                                                                                              | true/false                                                                                                        | 1.4.0            |
| AUTO_PAUSE_TIMEOUT_EST                     | default 180 (seconds) describes the time between the last client disconnect and the pausing of the process (read as timeout established)                                                            | 180                                                                                                | Integer                                                                                                           | 1.4.0            |
| AUTO_PAUSE_LOG                             | Enable auto-pause logging                                                                                                                                                                           | true                                                                                               | true/false                                                                                                        | 1.4.0            |
| AUTO_PAUSE_DEBUG                           | Enable auto-pause debug logging                                                                                                                                                                     | false                                                                                              | true/false                                                                                                        | 1.4.0            |
| TARGET_MANIFEST_ID                         | Locks game version to corespond with Manifest ID from Steam Download, use with STEAM_USERNAME/STEAM_PASSWORD Depot.                                                                                 |                                                                                                    | See [Manifest ID Table](#locking-specific-game-version)                                                           | 0.27.0           |
| STEAM_USERNAME                             | Steam username for downloading the server with a TARGET_MANIFEST_ID.                                                                                                                                |                                                                                                    | "string"                                                                                                          | 1.2.2            |
| STEAM_PASSWORD                             | Steam password for downloading the server with a TARGET_MANIFEST_ID.                                                                                                                                |                                                                                                    | "string"                                                                                                          | 1.2.2            |
| INSTALL_BETA_INSIDER                       | Installs the latest Beta version of the Palworld dedicated server                                                                                                                                   | false                                                                                              | true/false                                                                                                        | 0.38.0           |
| DISCORD_WEBHOOK_URL                        | Discord webhook url found after creating a webhook on a discord server.                                                                                                                             |                                                                                                    | `https://discord.com/api/webhooks/<webhook_id>`                                                                   | 0.22.0           |
| DISCORD_SUPPRESS_NOTIFICATIONS             | Enables/Disables `@silent` messages for the server messages.                                                                                                                                        | false                                                                                              | boolean                                                                                                           | 0.34.0           |
| DISCORD_CONNECT_TIMEOUT                    | Discord command initial connection timeout                                                                                                                                                          | 30                                                                                                 | !0                                                                                                                | 0.22.0           |
| DISCORD_MAX_TIMEOUT                        | Discord total hook timeout                                                                                                                                                                          | 30                                                                                                 | !0                                                                                                                | 0.22.0           |
| DISCORD_PRE_UPDATE_BOOT_MESSAGE            | Discord message sent when server begins updating                                                                                                                                                    | Server is updating...                                                                              | "string"                                                                                                          | 0.31.0           |
| DISCORD_PRE_UPDATE_BOOT_MESSAGE_ENABLED    | If the Discord message is enabled for this message                                                                                                                                                  | true                                                                                               | boolean                                                                                                           | 0.31.0           |
| DISCORD_PRE_UPDATE_BOOT_MESSAGE_URL        | Discord Webhook URL for this message (if left empty will use DISCORD_WEBHOOK_URL)                                                                                                                   |                                                                                                    | "string"                                                                                                          | 0.31.0           |
| DISCORD_POST_UPDATE_BOOT_MESSAGE           | Discord message sent when server completes updating                                                                                                                                                 | Server update complete!                                                                            | "string"                                                                                                          | 0.31.0           |
| DISCORD_POST_UPDATE_BOOT_MESSAGE_ENABLED   | If the Discord message is enabled for this message                                                                                                                                                  | true                                                                                               | boolean                                                                                                           | 0.31.0           |
| DISCORD_POST_UPDATE_BOOT_MESSAGE_URL       | Discord Webhook URL for this message (if left empty will use DISCORD_WEBHOOK_URL)                                                                                                                   |                                                                                                    | "string"                                                                                                          | 0.31.0           |
| DISCORD_PRE_START_MESSAGE                  | Discord message sent when server begins to start                                                                                                                                                    | Server has been started!                                                                           | "string"                                                                                                          | 0.31.0           |
| DISCORD_PRE_START_MESSAGE_ENABLED          | If the Discord message is enabled for this message                                                                                                                                                  | true                                                                                               | boolean                                                                                                           | 0.31.0           |
| DISCORD_PRE_START_MESSAGE_URL              | Discord Webhook URL for this message (if left empty will use DISCORD_WEBHOOK_URL)                                                                                                                   |                                                                                                    | "string"                                                                                                          | 0.31.0           |
| DISCORD_PRE_SHUTDOWN_MESSAGE               | Discord message sent when server begins to shutdown                                                                                                                                                 | Server is shutting down...                                                                         | "string"                                                                                                          | 0.31.0           |
| DISCORD_PRE_SHUTDOWN_MESSAGE_ENABLED       | If the Discord message is enabled for this message                                                                                                                                                  | true                                                                                               | boolean                                                                                                           | 0.31.0           |
| DISCORD_PRE_SHUTDOWN_MESSAGE_URL           | Discord Webhook URL for this message (if left empty will use DISCORD_WEBHOOK_URL)                                                                                                                   |                                                                                                    | "string"                                                                                                          | 0.31.0           |
| DISCORD_POST_SHUTDOWN_MESSAGE              | Discord message sent when server has stopped                                                                                                                                                        | Server is stopped!                                                                                 | "string"                                                                                                          | 0.31.0           |
| DISCORD_POST_SHUTDOWN_MESSAGE_ENABLED      | If the Discord message is enabled for this message                                                                                                                                                  | true                                                                                               | boolean                                                                                                           | 0.31.0           |
| DISCORD_POST_SHUTDOWN_MESSAGE_URL          | Discord Webhook URL for this message (if left empty will use DISCORD_WEBHOOK_URL)                                                                                                                   |                                                                                                    | "string"                                                                                                          | 0.31.0           |
| DISCORD_PLAYER_JOIN_MESSAGE                | Discord message sent when player joins the server                                                                                                                                                   | `player_name` has joined Palworld!                                                                 | "string"                                                                                                          | 0.31.0           |
| DISCORD_PLAYER_JOIN_MESSAGE_ENABLED        | If the Discord message is enabled for this message                                                                                                                                                  | true                                                                                               | boolean                                                                                                           | 0.31.0           |
| DISCORD_PLAYER_JOIN_MESSAGE_URL            | Discord Webhook URL for this message (if left empty will use DISCORD_WEBHOOK_URL)                                                                                                                   |                                                                                                    | "string"                                                                                                          | 0.31.0           |
| DISCORD_PLAYER_LEAVE_MESSAGE               | Discord message sent when player leaves the server                                                                                                                                                  | `player_name` has left Palworld.                                                                   | "string"                                                                                                          | 0.31.0           |
| DISCORD_PLAYER_LEAVE_MESSAGE_ENABLED       | If the Discord message is enabled for this message                                                                                                                                                  | true                                                                                               | boolean                                                                                                           | 0.31.0           |
| DISCORD_PLAYER_LEAVE_MESSAGE_URL           | Discord Webhook URL for this message (if left empty will use DISCORD_WEBHOOK_URL)                                                                                                                   |                                                                                                    | "string"                                                                                                          | 0.31.0           |
| DISCORD_PRE_BACKUP_MESSAGE                 | Discord message when starting to create a backup                                                                                                                                                    | Creating backup...                                                                                 | "string"                                                                                                          | 0.31.0           |
| DISCORD_PRE_BACKUP_MESSAGE_ENABLED         | If the Discord message is enabled for this message                                                                                                                                                  | true                                                                                               | boolean                                                                                                           | 0.31.0           |
| DISCORD_PRE_BACKUP_MESSAGE_URL             | Discord Webhook URL for this message (if left empty will use DISCORD_WEBHOOK_URL)                                                                                                                   |                                                                                                    | "string"                                                                                                          | 0.31.0           |
| DISCORD_POST_BACKUP_MESSAGE                | Discord message when a backup has been made                                                                                                                                                         | Backup created at `file_path`                                                                      | "string"                                                                                                          | 0.31.0           |
| DISCORD_POST_BACKUP_MESSAGE_ENABLED        | If the Discord message is enabled for this message                                                                                                                                                  | true                                                                                               | boolean                                                                                                           | 0.31.0           |
| DISCORD_POST_BACKUP_MESSAGE_URL            | Discord Webhook URL for this message (if left empty will use DISCORD_WEBHOOK_URL)                                                                                                                   |                                                                                                    | "string"                                                                                                          | 0.31.0           |
| DISCORD_PRE_BACKUP_DELETE_MESSAGE          | Discord message when starting to remove older backups                                                                                                                                               | Removing backups older than `old_backup_days` days                                                 | "string"                                                                                                          | 0.31.0           |
| DISCORD_PRE_BACKUP_DELETE_MESSAGE_ENABLED  | If the Discord message is enabled for this message                                                                                                                                                  | true                                                                                               | boolean                                                                                                           | 0.31.0           |
| DISCORD_PRE_BACKUP_DELETE_MESSAGE_URL      | Discord Webhook URL for this message (if left empty will use DISCORD_WEBHOOK_URL)                                                                                                                   |                                                                                                    | "string"                                                                                                          | 0.31.0           |
| DISCORD_POST_BACKUP_DELETE_MESSAGE         | Discord message when successfully removed older backups                                                                                                                                             | Removed backups older than `old_backup_days` days                                                  | "string"                                                                                                          | 0.31.0           |
| DISCORD_POST_BACKUP_DELETE_MESSAGE_ENABLED | If the Discord message is enabled for this message                                                                                                                                                  | true                                                                                               | boolean                                                                                                           | 0.31.0           |
| DISCORD_POST_BACKUP_DELETE_MESSAGE_URL     | Discord Webhook URL for this message (if left empty will use DISCORD_WEBHOOK_URL)                                                                                                                   |                                                                                                    | "string"                                                                                                          | 0.31.0           |
| DISCORD_ERR_BACKUP_DELETE_MESSAGE          | Discord message when there has been an error removing older backups                                                                                                                                 | Unable to delete old backups, OLD_BACKUP_DAYS is not an integer. OLD_BACKUP_DAYS=`old_backup_days` | "string"                                                                                                          | 0.31.0           |
| DISCORD_ERR_BACKUP_DELETE_MESSAGE_ENABLED  | If the Discord message is enabled for this message                                                                                                                                                  | true                                                                                               | boolean                                                                                                           | 0.31.0           |
| DISCORD_ERR_BACKUP_DELETE_MESSAGE_URL      | Discord Webhook URL for this message (if left empty will use DISCORD_WEBHOOK_URL)                                                                                                                   |                                                                                                    | "string"                                                                                                          | 0.31.0           |
| DISABLE_GENERATE_SETTINGS                  | Whether to automatically generate the PalWorldSettings.ini                                                                                                                                          | false                                                                                              | true/false                                                                                                        | 0.24.0           |
| DISABLE_GENERATE_ENGINE                    | Whether to automatically generate the Engine.ini                                                                                                                                                    | true                                                                                               | true/false                                                                                                        | 0.30.0           |
| ENABLE_PLAYER_LOGGING                      | Enables Logging and announcing when players join and leave (with REST_API_ENABLED=true required.)                                                                                                   | true                                                                                               | true/false                                                                                                        | 0.31.0           |
| PLAYER_LOGGING_POLL_PERIOD                 | Polling period (in seconds) to check for players who have joined or left                                                                                                                            | 5                                                                                                  | !0                                                                                                                | 0.31.0           |
| USE_DEPOT_DOWNLOADER                       | Uses DepotDownloader to download game server files instead of steamcmd. This will help hosts incompatible with steamcmd (e.g. M-series Mac)                                                         | false                                                                                              | true/false                                                                                                        | 0.39.0           |
| LOG_FILTER_ENABLED                         | Enable filter to reduce duplicated log lines                                                                                                                                                        | true                                                                                               | true/false                                                                                                        | 2.0.1            |
| LOG_LEVEL                                  | Minimum container log level to emit (`DEBUG` < `INFO` < `WARN` < `ERROR`; `SUCCESS`/`ACTION` are treated as `INFO`)                                                                                 | INFO                                                                                               | DEBUG/INFO/WARN/ERROR/OFF                                                                                         | 2.1.0            |
| LOG_FORMAT_TYPE                            | Configure log format type                                                                                                                                                                           | default                                                                                            | json/logfmt/colored/plain/default                                                                                 | 2.0.1            |

*highly recommended to set

** Make sure you know what you are doing when running this option enabled

*** Required for docker stop to save and gracefully close the server

### ARM64-exclusive environment variables

ARM64 hosts can use the following variables to tweak their server setup. This includes
known relevant Box64 configurations one can modify for better server stability/performance.

For the Box64 configurations, please see the their official documentation for more info.

> [!TIP]
> Set `ARM64_DEVICE` to the most appropriate setting for your device. `generic` is expected
> to work on all devices but better stability can be found with specifying your device.
> For more specific device compatibility, create an issue on the
> [base image repo](https://github.com/sonroyaalmerol/steamcmd-arm64).

| Variable                   | Info                                                                                                                                                     | Default Values   | Allowed Values               | Added in Version |
|----------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------|------------------|------------------------------|------------------|
| BOX64_DYNAREC_STRONGMEM    | [[Box64 config](https://github.com/ptitSeb/box64/blob/main/docs/USAGE.md#box64_dynarec_strongmem-)] Enable/Disable simulation of Strong Memory model     | 1                | 0, 1, 2, 3                   | 0.23.0           |
| BOX64_DYNAREC_BIGBLOCK     | [[Box64 config](https://github.com/ptitSeb/box64/blob/main/docs/USAGE.md#box64_dynarec_bigblock-)] Enables/Disables Box64's Dynarec building BigBlock.   | 1                | 0, 1, 2, 3                   | 0.23.0           |
| BOX64_DYNAREC_SAFEFLAGS    | [[Box64 config](https://github.com/ptitSeb/box64/blob/main/docs/USAGE.md#box64_dynarec_safeflags-)] Handling of flags on CALL/RET opcodes                | 1                | 0, 1, 2                      | 0.23.0           |
| BOX64_DYNAREC_FASTROUND    | [[Box64 config](https://github.com/ptitSeb/box64/blob/main/docs/USAGE.md#box64_dynarec_fastround-)] Enable/Disable generation of precise x86 rounding    | 1                | 0, 1                         | 0.23.0           |
| BOX64_DYNAREC_FASTNAN      | [[Box64 config](https://github.com/ptitSeb/box64/blob/main/docs/USAGE.md#box64_dynarec_fastnan-)] Enable/Disable generation of -NAN                      | 1                | 0, 1                         | 0.23.0           |
| BOX64_DYNAREC_X87DOUBLE    | [[Box64 config](https://github.com/ptitSeb/box64/blob/main/docs/USAGE.md#box64_dynarec_x87double-)] Force the use of Double for x87 emulation            | 0                | 0, 1                         | 0.23.0           |
| ARM64_DEVICE               | Specify Box64 build to be used based on host device. This setting is only applicable for ARM64 hosts.                                                    | generic          | generic, m1, rpi5, adlink    | 0.39.0           |

### Game Ports

| Port  | Info                |
|-------|---------------------|
| 8211  | Game Port (UDP)     |
| 8212  | REST API Port (TCP) |
| 27015 | Query Port (UDP)    |
| 25575 | RCON Port (TCP)     |

### Using MOD

> [!NOTE]
> It is available only with the `thijsvanloef/palworld-server-docker:wine` image.

`MOD_ENABLED=true` is set by default, so the MOD is enabled.

#### Install Steam Workshop mods by ID

By specifying Steam Workshop IDs in `MOD_IDS` or `/palworld/Mods/workshop-mods.txt`,
you can use the mods while keeping them synchronized with the latest versions.

For subscribed Steam Workshop items, save Steam session (`/palworld/.steam`) with `STEAM_USERNAME`.

The helper script at [examples/mods/save-login-credential.sh](examples/mods/save-login-credential.sh)
performs one-time interactive login and stores the login user marker in the session volume.

#### Essential system mods

The following mods are automatically installed, as they are components required by many mods.

You need subscribe to following mods.

* [UE4SS Palworld](https://steamcommunity.com/workshop/filedetails/?id=3625223587) ([GitHub](https://github.com/Okaetsu/RE-UE4SS))

* [PalSchema](https://steamcommunity.com/workshop/filedetails/?id=3625280368) ([GitHub](https://github.com/Okaetsu/PalSchema))

#### Optionally installable mods

The following mods can be installed using the `MOD_USE_*` environment variables.

|Environment vars   |Default |Mod              |
|-------------------|--------|-----------------|
|MOD_USE_PALDEFENDER|false   |PalDefender ([GitHub](https://github.com/Ultimeit/PalDefender)) ([Nexusmods](https://www.nexusmods.com/palworld/mods/451)) |

#### Install mods manually

If there are any mods you wish to install manually, please place them in the `/palworld/Mods/NativeMods/<mod-name>` folder.

#### Mod Example

For a complete Wine + Workshop + UE4SS + PalSchema + PalDefender (optional) example, see [examples/mods/compose.yaml](examples/mods/compose.yaml).

## Using RCON

RCON is enabled by default for the palworld-server-docker image.
Opening the RCON CLI is quite easy:

```bash
docker exec -it palworld-server rcon-cli "<command> <value>"
```

For example, you can broadcast a message to everyone in the server with the following command:

```bash
docker exec -it palworld-server rcon-cli "Broadcast Hello everyone"
```

This will open a CLI that uses RCON to write commands to the Palworld Server.

### List of server commands

| Command                          | Info                                                |
|----------------------------------|-----------------------------------------------------|
| Shutdown {Seconds} {MessageText} | The server is shut down after the number of Seconds |
| DoExit                           | Force stop the server.                              |
| Broadcast                        | Send message to all player in the server            |
| KickPlayer {SteamID}             | Kick player from the server..                       |
| BanPlayer {SteamID}              | BAN player from the server.                         |
| TeleportToPlayer {SteamID}       | Teleport to current location of target player.      |
| TeleportToMe {SteamID}           | Target player teleport to your current location     |
| ShowPlayers                      | Show information on all connected players.          |
| Info                             | Show server information.                            |
| Save                             | Save the world data.                                |
| UnBanPlayer {SteamID}            | Unban player {SteamID} from the server.             |

For a full list of commands go to: [https://tech.palworldgame.com/settings-and-operation/commands](https://tech.palworldgame.com/settings-and-operation/commands)

## Using REST API

REST API is enabled by default.

compose.override.yml

```yaml
services:
  palworld:
    environment:
      REST_API_ENABLED: true
```

The palworld-server-docker image provides rcon-cli as well as rest-cli.

```bash
$ docker exec -it palworld-server rest-cli
Usage: rest-cli <api> [options]
api:
  announce <json> ... announce message.
  ban <json>      ... ban player.
  info            ... show server informations.
  kick <json>     ... kick player.
  metrics         ... show server metrics.
  players         ... show online players.
  save            ... save the world.
  settings        ... show server settings.
  shutdown <json> ... shutdown server.
  stop            ... force stop server.
  unban <json>    ... unban player.
options:
  '{...}'         ... json.
  -               ... json from stdin.
  --no-flush-log  ... do not flush log after API call.
  -h, --help      ... help.
```

For example, you can broadcast a message to everyone in the server with the following command:

CLI parameter style:

```bash
docker exec -i palworld-server rest-cli announce "Broadcast Hello everyone"
```

JSON parameter style:

```bash
docker exec -i palworld-server rest-cli announce '{"message":"Broadcast Hello everyone"}'
```

JSON pipe style:

```bash
echo '{"message":"Broadcast Hello everyone"}' | docker exec -i palworld-server rest-cli announce -
```

rest-cli allows you to call REST APIs directly without exposing ports outside the container.

### List of REST APIs

| API                              | Info                        |
|----------------------------------|-----------------------------|
| info                             | Get the server information. |
| players                          | Get player list.            |
| settings                         | Get the server settings.    |
| metrics                          | Get the server metrics.     |
| announce                         | Announce message.           |
| kick {SteamID}                   | Kick player.                |
| ban {SteamID}                    | Ban player.                 |
| unban {SteamID}                  | Unban player.               |
| save                             | Save the world.             |
| shutdown {Seconds} {MessageText} | Shutdown the server         |
| stop                             | Force stop the server.      |

For an official documents go to: [https://tech.palworldgame.com/category/rest-api](https://tech.palworldgame.com/category/rest-api)

## Creating a backup

To create a backup of the game's save at the current point in time, use the command:

```bash
docker exec palworld-server backup
```

This will create a backup at `/palworld/backups/`

The server will run a save before the backup if rcon is enabled.

## Restore from a backup

To restore from a backup, use the command:

```bash
docker exec -it palworld-server restore
```

The `RCON_ENABLED` environment variable must be set to `true` to use this command.
> [!IMPORTANT]
> If docker restart is not set to policy `always` or `unless-stopped` then the server will shutdown and will need to be
> manually restarted.
>
> The example docker run command and docker compose file in [How to Use](#how-to-use) already uses the needed policy

## Manually restore from a backup

Locate the backup you want to restore in `/palworld/backups/` and decompress it.
Need to stop the server before task.

```bash
docker compose down
```

Delete the old saved data folder located at `palworld/Pal/Saved/SaveGames/0/<old_hash_value>`.

Copy the contents of the newly decompressed saved data folder `Saved/SaveGames/0/<new_hash_value>` to `palworld/Pal/Saved/SaveGames/0/<new_hash_value>`.

Replace the DedicatedServerName inside `palworld/Pal/Saved/Config/LinuxServer/GameUserSettings.ini` with the new folder name.

```ini
DedicatedServerName=<new_hash_value>  # Replace it with your folder name.
```

Restart the game. (If you are using Docker Compose)

```bash
docker compose up -d
```

## Configuring Automatic Backups with Cron

The server is automatically backed up everynight at midnight according to the timezone set with TZ

Set BACKUP_ENABLED enable or disable automatic backups (Default is enabled)

BACKUP_CRON_EXPRESSION is a cron expression, in a Cron-Expression you define an interval for when to run jobs.

> [!TIP]
> This image uses Supercronic for crons
> see [supercronic](https://github.com/aptible/supercronic#crontab-format)
> or
> [Crontab Generator](https://crontab-generator.org).

Set BACKUP_CRON_EXPRESSION to change the default schedule.
Example Usage: If BACKUP_CRON_EXPRESSION to `0 2 * * *`, the backup script will run every day at 2:00 AM.

## Configuring Automatic Updates with Cron

To be able to use automatic Updates with this Server the following environment variables **have** to be set to `true`:

* RCON_ENABLED
* UPDATE_ON_BOOT

> [!IMPORTANT]
>
> If docker restart is not set to policy `always` or `unless-stopped` then the server will shutdown and will need to be
> manually restarted.
>
> The example docker run command and docker compose file in [How to Use](#how-to-use) already use the needed policy

Set AUTO_UPDATE_ENABLED enable or disable automatic updates (Default is disabled)

AUTO_UPDATE_CRON_EXPRESSION is a cron expression, in a Cron-Expression you define an interval for when to run jobs.

> [!TIP]
> This image uses Supercronic for crons
> see [supercronic](https://github.com/aptible/supercronic#crontab-format)
> or
> [Crontab Generator](https://crontab-generator.org).

Set AUTO_UPDATE_CRON_EXPRESSION to change the default schedule.

## Configuring Automatic Reboots with Cron

To be able to use automatic reboots with this server RCON_ENABLED enabled.

> [!IMPORTANT]
>
> If docker restart is not set to policy `always` or `unless-stopped` then the server will shutdown and will need to be
> manually restarted.
>
> The example docker run command and docker compose file in [How to Use](#how-to-use) already use the needed policy

Set AUTO_REBOOT_ENABLED enable or disable automatic reboots (Default is disabled)

AUTO_REBOOT_CRON_EXPRESSION is a cron expression, in a Cron-Expression you define an interval for when to run jobs.

> [!TIP]
> This image uses Supercronic for crons
> see [supercronic](https://github.com/aptible/supercronic#crontab-format)
> or
> [Crontab Generator](https://crontab-generator.org).

Set AUTO_REBOOT_CRON_EXPRESSION to change the set the schedule, default is everynight at midnight according to the
timezone set with TZ

## Configuring Automatic Pause

The AUTO_PAUSE feature puts the PalServer process to sleep when there are no online players.

It saves data before going to sleep.

It wakes up when it detects a client connection.

When in paused state, the world time stops.

This feature can be enabled by setting the environment variable `AUTO_PAUSE_ENABLED` to "true".

> [!INFO]
> This feature requires `ENABLE_PLAYER_LOGGING=true` and `REST_API_ENABLED=true` to be set.

| Variable               | Info                                                                                                                                                                  | Default Values | Allowed Values |
|------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------|----------------|----------------|
| AUTO_PAUSE_ENABLED     | Enables automatic pause (Puts the server to sleep to save power when there are no online players). Requires `ENABLE_PLAYER_LOGGING=true` and `REST_API_ENABLED=true`. | false          | true/false     |
| AUTO_PAUSE_TIMEOUT_EST | default 180 (seconds) describes the time between the last client disconnect and the pausing of the process (read as timeout established)                              | 180            | Integer        |
| AUTO_PAUSE_LOG         | Enable auto-pause logging                                                                                                                                             | true           | true/false     |
| AUTO_PAUSE_DEBUG       | Enable auto-pause debug logging                                                                                                                                       | false          | true/false     |
| AUTO_PAUSE_KNOCKD_IF   | Knockd interfaces: `any` listens on all interfaces.                                                                                                                   | any            | any/"eth0 lo"  |
| AUTO_PAUSE_METHODS     | Packet monitor backends in priority order; invalid or empty values use the default.                                                                                   | knockd,nflog   | knockd nflog   |
| API_PROXY_ENABLED      | Enable the cached REST API proxy service. Requires REST API, AUTO_PAUSE, and a non-empty ADMIN_PASSWORD.                                                               | false          | true/false     |
| API_PROXY_PORT         | Separate port for the cached REST API proxy.                                                                                                                          | 8213           | 1-65535        |

The current server state is atomically written to `/palworld/.status` as JSON:

```json
{"status":"starting","progress":10}
```

`status` is one of `starting`, `updating`, `running`, `stopping`, `stopped`, or `paused`.
`progress` is an integer from 0 to 100. When `API_PROXY_ENABLED=true`, the authenticated
`/proxy/v1/api/status` endpoint returns the current status.

If you want timestamps in the container logs for auto-pause events, either run `docker logs -t palworld-server`
or set `LOG_FORMAT_TYPE=plain` or `LOG_FORMAT_TYPE=colored`.

`AUTO_PAUSE_LOG` messages go through the shared container logger, so
`LOG_FILTER_ENABLED` and `LOG_FORMAT_TYPE` apply to them too.

> [!NOTE]
> When using **Podman**, you must add the `--cap-add=NET_RAW` option to the `run` or `create` command.
> AUTO_PAUSE tries the backends in `AUTO_PAUSE_METHODS` order at startup.
> By default it tries knockd first, then NFLOG. If none can start, startup fails.
> Add the following capability only when you want to use NFLOG monitoring:
> `--cap-add=NET_ADMIN`
> Alternatively, add the following `cap_add:` to your `compose.yaml`:
>
> ```yaml
> services:
>   palworld:
>     cap_add:
>       - NET_RAW
>       - NET_ADMIN
> ```

### Resume manually

A file called `.paused` is created in `/palworld` directory when the server is paused and removed when the server is resumed.

Other services may check for this file's existence before waking the server.

Alternatively, resume with the following command:

```shell
docker exec -it palworld-server autopause resume
```

### Service control manually

A `.autopause-disabled` file can be created in the `/palworld` directory to make the server skip autopausing,
for as long as the file is present.

Alternatively, you can control with the following command:

```shell
docker exec -it palworld-server autopause stop
docker exec -it palworld-server autopause continue
```

This `autopause stop` command is also used during automatic reboots, automatic updates, and container stops.
It is also used to shutdown command via REST API/RCON.

### Check status

Show the current auto-pause state with:

```shell
docker exec -it palworld-server autopause status
```

The comma-separated output can include these states:

* `enabled`: `AUTO_PAUSE_ENABLED` is enabled and Player Logging is enabled.
* `disabled`: auto-pause or Player Logging is disabled.
* `paused`: the `/palworld/.paused` file exists.
* `sleeping`: the PalServer process is stopped.
* `force_disabled`: the `/palworld/.autopause-disabled` file exists.

Multiple states can be reported at the same time. Pass an optional `grep -E` regular
expression to make the command return `0` when the output matches and `1` when it does not:

```shell
docker exec -it palworld-server autopause status 'paused|sleeping'
```

Without a filter, the command returns `0`.

### With Community Server

If the environment variable `COMMUNITY` is true, A proxy server is started within the container to
maintain registration on the community server list.

The proxy server captures communication with `api.palworldgames.com`.

The auto-pause service will replay captured data in the paused state.

If using a different public port (Other than 8211) for the community server you must set `PUBLIC_PORT` to the public port being used.

## Editing Server Settings

### With Environment Variables

> [!IMPORTANT]
>
> These Environment Variables/Settings are subject to change since the game is still in beta.
> Check out the [official webpage for the supported parameters.](https://tech.palworldgame.com/optimize-game-balance)

Converting server settings to environment variables follow the same principles (with some exceptions):

* all capital letters
* split words by inserting an underscore
* remove the single letter if the setting starts with one (like 'b')

For example:

* Difficulty -> DIFFICULTY
* PalSpawnNumRate -> PAL_SPAWN_NUM_RATE
* bIsPvP -> IS_PVP

| Variable                                  | Description                                                                                                                                                      | Default Value                                                                                | Allowed Value                          |
|-------------------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------|----------------------------------------|
| DIFFICULTY                                | Game Difficulty                                                                                                                                                  | None                                                                                         | `None`,`Normal`,`Difficult`            |
| RANDOMIZER_TYPE                           | Random Pal Mode, None : No Randomization, Region : Randomize by Region, All : Completely Random                                                | None                                                                                         | `None`, `Region`, `All`           |
| RANDOMIZER_SEED                           | Randomizer Seed                                                |  ""                                                                                        | String           |
| IS_RANDOMIZER_PAL_LEVEL_RANDOM            | If the parameter has been set to true, Wild pals level is fully randomized. set to false, Randomized within a level optimized with the area.                             | False                                                                                        | Boolean                                |
| DAYTIME_SPEEDRATE                         | Day time speed - Larger number means shorter days                                                                                                                | 1.000000                                                                                     | Float                                  |
| NIGHTTIME_SPEEDRATE                       | Night time speed - Larger number means shorter nights                                                                                                            | 1.000000                                                                                     | Float                                  |
| EXP_RATE                                  | EXP earn rate                                                                                                                                                    | 1.000000                                                                                     | Float                                  |
| PAL_CAPTURE_RATE                          | Pal capture rate                                                                                                                                                 | 1.000000                                                                                     | Float                                  |
| PAL_SPAWN_NUM_RATE                        | Pal appearance rate                                                                                                                                              | 1.000000                                                                                     | Float                                  |
| PAL_DAMAGE_RATE_ATTACK                    | Damage from pals multipiler                                                                                                                                      | 1.000000                                                                                     | Float                                  |
| PAL_DAMAGE_RATE_DEFENSE                   | Damage to pals multipiler                                                                                                                                        | 1.000000                                                                                     | Float                                  |
| PLAYER_DAMAGE_RATE_ATTACK                 | Damage from player multipiler                                                                                                                                    | 1.000000                                                                                     | Float                                  |
| PLAYER_DAMAGE_RATE_DEFENSE                | Damage to  player multipiler                                                                                                                                     | 1.000000                                                                                     | Float                                  |
| PLAYER_STOMACH_DECREASE_RATE              | Player hunger depletion rate                                                                                                                                     | 1.000000                                                                                     | Float                                  |
| PLAYER_STAMINA_DECREASE_RATE              | Player stamina reduction rate                                                                                                                                    | 1.000000                                                                                     | Float                                  |
| PLAYER_AUTO_HP_REGEN_RATE                 | Player auto HP regeneration rate                                                                                                                                 | 1.000000                                                                                     | Float                                  |
| PLAYER_AUTO_HP_REGEN_RATE_IN_SLEEP        | Player sleep HP regeneration rate                                                                                                                                | 1.000000                                                                                     | Float                                  |
| PAL_STOMACH_DECREASE_RATE                 | Pal hunger depletion rate                                                                                                                                        | 1.000000                                                                                     | Float                                  |
| PAL_STAMINA_DECREASE_RATE                 | Pal stamina reduction rate                                                                                                                                       | 1.000000                                                                                     | Float                                  |
| PAL_AUTO_HP_REGEN_RATE                    | Pal auto HP regeneration rate                                                                                                                                    | 1.000000                                                                                     | Float                                  |
| PAL_AUTO_HP_REGEN_RATE_IN_SLEEP           | Pal sleep health regeneration rate (in Palbox)                                                                                                                   | 1.000000                                                                                     | Float                                  |
| BUILD_OBJECT_HP_RATE           | Damage rate to structure multiplier                                                                                                                  | 1.000000                                                                                     | Float                                  |
| BUILD_OBJECT_DAMAGE_RATE                  | Damage to structure multipiler                                                                                                                                   | 1.000000                                                                                     | Float                                  |
| BUILD_OBJECT_DETERIORATION_DAMAGE_RATE    | Structure determination rate                                                                                                                                     | 1.000000                                                                                     | Float                                  |
| COLLECTION_DROP_RATE                      | Getherable items multipiler                                                                                                                                      | 1.000000                                                                                     | Float                                  |
| COLLECTION_OBJECT_HP_RATE                 | Getherable objects HP multipiler                                                                                                                                 | 1.000000                                                                                     | Float                                  |
| COLLECTION_OBJECT_RESPAWN_SPEED_RATE      | Getherable objects respawn interval - The smaller the number, the faster the regeneration                                                                        | 1.000000                                                                                     | Float                                  |
| ENEMY_DROP_ITEM_RATE                      | Dropped Items Multipiler                                                                                                                                         | 1.000000                                                                                     | Float                                  |
| DEATH_PENALTY                             | Death Penalty</br>None: No death penalty</br>Item: Drops items other than equipment</br>ItemAndEquipment: Drops all items and equipment</br>All: Drops all PALs and all items. | Item                                                                                         | `None`,`Item`,`ItemAndEquipment`,`All` |
| ENABLE_PLAYER_TO_PLAYER_DAMAGE            | Allows players to cause damage to players                                                                                                                        | False                                                                                        | Boolean                                |
| ENABLE_FRIENDLY_FIRE                      | Allow friendly fire                                                                                                                                              | False                                                                                        | Boolean                                |
| ENABLE_INVADER_ENEMY                      | Enable invaders                                                                                                                                                  | True                                                                                         | Boolean                                |
| ACTIVE_UNKO                               | Enable UNKO (?)                                                                                                                                                  | False                                                                                        | Boolean                                |
| ENABLE_AIM_ASSIST_PAD                     | Enable controller aim assist                                                                                                                                     | True                                                                                         | Boolean                                |
| ENABLE_AIM_ASSIST_KEYBOARD                | Enable Keyboard aim assist                                                                                                                                       | False                                                                                        | Boolean                                |
| DROP_ITEM_MAX_NUM                         | Maximum number of drops in the world                                                                                                                             | 3000                                                                                         | Integer                                |
| DROP_ITEM_MAX_NUM_UNKO                    | Maximum number of UNKO drops in the world                                                                                                                        | 100                                                                                          | Integer                                |
| BASE_CAMP_MAX_NUM                         | Maximum number of base camps                                                                                                                                     | 128                                                                                          | Integer                                |
| BASE_CAMP_WORKER_MAX_NUM                  | Maximum number of workers                                                                                                                                        | 15                                                                                           | Integer                                |
| DROP_ITEM_ALIVE_MAX_HOURS                 | Time it takes for items to despawn in hours                                                                                                                      | 1.000000                                                                                     | Float                                  |
| AUTO_RESET_GUILD_NO_ONLINE_PLAYERS        | Automatically reset guild when no players are online                                                                                                             | False                                                                                        | Bool                                   |
| AUTO_RESET_GUILD_TIME_NO_ONLINE_PLAYERS   | Time to automatically reset guild when no players are online                                                                                                     | 72.000000                                                                                    | Float                                  |
| GUILD_PLAYER_MAX_NUM                      | Max player of Guild                                                                                                                                              | 20                                                                                           | Integer                                |
| BASE_CAMP_MAX_NUM_IN_GUILD                | Max bases of Guild                                                                                                                                               | 4                                                                                            | Integer                                |
| PAL_EGG_DEFAULT_HATCHING_TIME             | Time(h) to incubate massive egg                                                                                                                                  | 1.000000                                                                                     | Float                                  |
| WORK_SPEED_RATE                           | Work speed muliplier                                                                                                                                             | 1.000000                                                                                     | Float                                  |
| AUTO_SAVE_SPAN                           | Time between autosaves (seconds)                                                                                                                                             | 30.000000                                                                                     | Float                                  |
| IS_MULTIPLAY                              | Enable multiplayer                                                                                                                                               | False                                                                                        | Boolean                                |
| IS_PVP                                    | Enable PVP                                                                                                                                                       | False                                                                                        | Boolean                                |
| HARDCORE                                    | Enable Hardcore                                                                                                                                                       | False                                                                                        | Boolean                                |
|  PAL_LOST                                   | Lose pals on (pal)death                                                                                                                                                      | False                                                                                        | Boolean                                |
| CAN_PICKUP_OTHER_GUILD_DEATH_PENALTY_DROP | Allow players from other guilds to pick up death penalty items                                                                                                   | False                                                                                        | Boolean                                |
| ENABLE_NON_LOGIN_PENALTY                  | Enable non-login penalty                                                                                                                                         | True                                                                                         | Boolean                                |
| ENABLE_FAST_TRAVEL                        | Enable fast travel                                                                                                                                               | True                                                                                         | Boolean                                |
| IS_START_LOCATION_SELECT_BY_MAP           | Enable selecting of start location                                                                                                                               | False                                                                                        | Boolean                                |
| EXIST_PLAYER_AFTER_LOGOUT                 | Toggle for deleting players when they log off                                                                                                                    | False                                                                                        | Boolean                                |
| ENABLE_DEFENSE_OTHER_GUILD_PLAYER         | Allows defense against other guild players                                                                                                                       | False                                                                                        | Boolean                                |
| INVISIBLE_OTHER_GUILD_BASE_CAMP_AREA_FX         | unknown                                                                                                                       | False                                                                                        | Boolean                                |
| BUILD_AREA_LIMIT         | Build area limit                                                                                                                       | False                                                                                        | Boolean                                |
|   ITEM_WEIGHT_RATE       | Item Weight Multiplier                                                                                                                       | 1.000000                                                                                        | float                                |
| COOP_PLAYER_MAX_NUM                       | Maximum number of players in a guild                                                                                                                             | 4                                                                                            | Integer                                |
| REGION                                    | Region                                                                                                                                                           |                                                                                              | String                                 |
| USEAUTH                                   | Use authentication                                                                                                                                               | True                                                                                         | Boolean                                |
| BAN_LIST_URL                              | Which ban list to use                                                                                                                                            | [https://b.palworldgame.com/api/banlist.txt](https://b.palworldgame.com/api/banlist.txt)     | string                                 |
| SHOW_PLAYER_LIST                          | Enable show player list                                                                                                                                          | False                                                                                        | Boolean                                |
| CHAT_POST_LIMIT_PER_MINUTE                          | Amount of messages players can send per minute                                                                                                                                          | 30                                                                                         | Integer                                |
| SUPPLY_DROP_SPAN                          |  Interval for supply drop (minutes)                                                                                                                                         | 180                                                                                         | Integer                                |
| ENABLE_PREDATOR_BOSS_PAL                          |  Enable Predator boss as pals                                                                                                                                         | true                                                                                         | boolean                                |
| MAX_BUILDING_LIMIT_NUM                          |  Maximum number of buildings per base                                                                                                                                         | 0 (unlimited)                                                                                         | Integer                                |
| SERVER_REPLICATE_PAWN_CULL_DISTANCE                          |  Server Replicate Pawn Cull Distance                                                                                                                                       | 15000.000000                                                                                         | Float                                |
| CROSSPLAY_PLATFORMS           | Allowed platform to connect the server.                                                                                                                               | (Steam,Xbox,PS5,Mac) Please make sure you use the "()"                                                                                        | List                                |
| ALLOW_GLOBAL_PALBOX_EXPORT           | If set to True, saving to the global palbox is possible.                                                                                                                               | True                                                                                         | Boolean                                |
| ALLOW_GLOBAL_PALBOX_IMPORT           | If set to True, importing from the global palbox is possible.                                                                                                                               | False                                                                                         | Boolean                                |
| EQUIPMENT_DURABILITY_DAMAGE_RATE           | Equipment durability damage rate.                                                                                                                               | 1.000000                                                                                     | Float                                |
| ITEM_CONTAINER_FORCE_MARK_DIRTY_INTERVAL           | Item container force mark dirty interval.                                                                                                                               | 1.000000                                                                                     | Float                                |
| ITEM_CORRUPTION_MULTIPLIER           | Item corruption multiplier.                                                                                                                               | 1.000000                                                                                     | Float                                |
| PHYSICS_ACTIVE_DROP_ITEM_MAX_NUM           | Maximum number of active dropped items in physics.                                                                                                                               | -1                                                                                           | Integer                                |
| ALLOW_CLIENT_MOD                           | Allow client mods.                                                                                                                               | True                                                                                         | Boolean                                |
| PLAYER_DATA_PAL_STORAGE_UPDATE_CHECK_TICK_INTERVAL | Player data pal storage update check tick interval.                                                                                                                               | 1.000000                                                                                     | Float                                  |
| LOG_FORMAT_TYPE                            | Log format type.                                                                                                                               | Text                                                                                         | String                                 |
| IS_SHOW_JOIN_LEFT_MESSAGE                  | Show join and leave messages.                                                                                                                               | True                                                                                         | Boolean                                |
| MONSTER_FARM_ACTION_SPEED_RATE             | Monster farm action speed rate.                                                                                                                               | 1.000000                                                                                     | Float                                  |
| DENY_TECHNOLOGY_LIST                       | Technology IDs to deny.                                                                                                                               |                                                                                              | String                                 |
| GUILD_REJOIN_COOLDOWN_MINUTES              | Guild rejoin cooldown in minutes.                                                                                                                               | 0                                                                                            | Integer                                |
| AUTO_TRANSFER_MASTER_CHECK_INTERVAL_SECONDS | Interval between guild master transfer checks.                                                                                                                               | 3600.000000                                                                                  | Float                                  |
| AUTO_TRANSFER_MASTER_THRESHOLD_DAYS        | Days of inactivity before guild master transfer.                                                                                                                               | 14                                                                                           | Integer                                |
| MAX_GUILDS_PER_FRAME                       | Maximum guilds processed per frame.                                                                                                                               | 10                                                                                           | Integer                                |
| BLOCK_RESPAWN_TIME                          | Respawn block time.                                                                                                                               | 5.000000                                                                                     | Float                                  |
| RESPAWN_PENALTY_DURATION_THRESHOLD         | Respawn penalty duration threshold.                                                                                                                               | 0.000000                                                                                     | Float                                  |
| RESPAWN_PENALTY_TIME_SCALE                 | Respawn penalty time scale.                                                                                                                               | 2.000000                                                                                     | Float                                  |
| DISPLAY_PVP_ITEM_NUM_ON_WORLD_MAP_BASE_CAMP | Display PvP item count on world map for base camps.                                                                                                                               | False                                                                                        | Boolean                                |
| DISPLAY_PVP_ITEM_NUM_ON_WORLD_MAP_PLAYER    | Display PvP item count on world map for players.                                                                                                                               | False                                                                                        | Boolean                                |
| ADDITIONAL_DROP_ITEM_WHEN_PLAYER_KILLING_IN_PVP_MODE | Additional drop item type when killing a player in PvP mode.                                                                                                                               | PlayerDropItem                                                                               | String                                 |
| ADDITIONAL_DROP_ITEM_WHEN_PLAYER_KILLING_IN_PVP_MODE_NUM | Additional drop item count when killing a player in PvP mode.                                                                                                                               | 1                                                                                            | Integer                                |
| ADDITIONAL_DROP_ITEM_WHEN_PLAYER_KILLING_IN_PVP_MODE_ENABLED | Enable additional drop items when killing a player in PvP mode.                                                                                                                               | False                                                                                        | Boolean                                |
| ENABLE_VOICE_CHAT                          | Enable voice chat.                                                                                                                               | False                                                                                        | Boolean                                |
| VOICE_CHAT_MAX_VOLUME_DISTANCE             | Voice chat max volume distance.                                                                                                                               | 3000.000000                                                                                  | Float                                  |
| VOICE_CHAT_ZERO_VOLUME_DISTANCE            | Voice chat zero volume distance.                                                                                                                               | 15000.000000                                                                                 | Float                                  |
| ALLOW_ENHANCE_STAT_HEALTH                   | Allow stat point enhancement for health.                                                                                                                               | True                                                                                         | Boolean                                |
| ALLOW_ENHANCE_STAT_ATTACK                   | Allow stat point enhancement for attack.                                                                                                                               | True                                                                                         | Boolean                                |
| ALLOW_ENHANCE_STAT_STAMINA                  | Allow stat point enhancement for stamina.                                                                                                                               | True                                                                                         | Boolean                                |
| ALLOW_ENHANCE_STAT_WEIGHT                   | Allow stat point enhancement for weight.                                                                                                                               | True                                                                                         | Boolean                                |
| ALLOW_ENHANCE_STAT_WORK_SPEED               | Allow stat point enhancement for work speed.                                                                                                                               | True                                                                                         | Boolean                                |
| ENABLE_BUILDING_PLAYER_UID_DISPLAY          | Show building owner player ID.                                                                                                                               | False                                                                                        | Boolean                                |
| BUILDING_NAME_DISPLAY_CACHE_TTL_SECONDS     | Building name display cache TTL in seconds.                                                                                                                               | 60                                                                                           | Integer                                |

### Manually

When the server starts, a `PalWorldSettings.ini` file will be created in the following location: `<mount_folder>/Pal/Saved/Config/LinuxServer/PalWorldSettings.ini`

Please keep in mind that the ENV variables will always overwrite the changes made to `PalWorldSettings.ini`.

> [!IMPORTANT]
> Changes can only be made to `PalWorldSettings.ini` while the server is off.
>
> Any changes made while the server is live will be overwritten when the server stops.
>
> Remember to disable generate settings on the environment variables, or the `PalWorldSettings.ini` file will be
> overwritten at startup with the default settings. See `DISABLE_GENERATE_SETTINGS` in environment variables.

For a more detailed list of server settings go to: [Palworld Wiki](https://palworld.wiki.gg/wiki/PalWorldSettings.ini)

For more detailed server settings explanations go to: [shockbyte](https://shockbyte.com/billing/knowledgebase/1189/How-to-Configure-your-Palworld-server.html)

## Using discord webhooks

1. Generate a webhook url for your discord server in your discord's server settings.

2. Set the environment variable with the unique token at the end of the discord webhook url example: `https://discord.com/api/webhooks/1234567890/abcde`

send discord messages with docker run:

```sh
-e DISCORD_WEBHOOK_URL="https://discord.com/api/webhooks/1234567890/abcde" \
-e DISCORD_PRE_UPDATE_BOOT_MESSAGE="Server is updating..." \
```

send discord messages with docker compose:

```yaml
- DISCORD_WEBHOOK_URL=https://discord.com/api/webhooks/1234567890/abcde
- DISCORD_PRE_UPDATE_BOOT_MESSAGE=Server is updating...
```

## Locking Specific Game Version

>[!WARNING]
>Downgrading to a lower game version is possible, but it is unknown what impact it will have on existing saves.
>This requires you to set STEAM_USERNAME and STEAM_PASSWORD to a Steam account that owns the game.
>Accounts with Steam Guard enabled are currently not supported.
>**Please do so at your own risk!**

If **TARGET_MANIFEST_ID** environment variable is set, will lock server version to specific manifest.
The manifest corresponds to the release date/update versions. Manifests can be found using SteamCMD or websites like [SteamDB](https://steamdb.info/depot/2394012/manifests/).

### Version To Manifest ID Table

| Version | Manifest ID         |
|---------|---------------------|
| 0.1.3.0 | 1354752814336157338 |
| 0.1.4.0 | 4190579964382773830 |
| 0.1.4.1 | 6370735655629434989 |
| 0.1.5.0 | 3750364703337203431 |
| 0.1.5.1 | 2815085007637542021 |
| 0.2.0.6 | 1677469329840659324 |
| 0.2.1.0 | 8977386334474359538 |
| 0.2.2.0 | 3713294686782778004 |
| 0.2.3.0 | 5441332432956841998 |
| 0.2.4.0 | 3872500952532478729 |
| 0.3.1   | 4278745071359475598 |
| 0.3.2   | 7197559707261547198 |
| 0.3.3   | 8939748203712584968 |
| 0.3.4   | 2579525995905578621 |
| 0.3.5   | 6538676263384401448 |
| 0.3.6   | 7750307484972290423 |
| 0.3.7   | 2342038768084482228 |
| 0.3.8   | 8676441150170012909 |
| 0.3.9   | 7493245879597781625 |
| 0.3.10  | 752220234171168889  |
| 0.3.11  | 2179856120374736396 |
| 0.3.12  | 4799126612816973970 |
| 0.4.12  | 8740356471807192597 |
| 0.4.13  | 7797657007844256194 |
| 0.4.14  | 2423583208459052375 |
| 0.4.15  | 1367771460964183113 |
| 0.4.15.66880 | 7437307725616060428 |
| 0.5.1   | 6596731130030310701 |
| 0.5.2   | 267999471071788047  |
| 0.5.3   | 7732507078282743071 |
| 0.5.4   | 5539885758268531766 |
| 0.5.5   | 7828355383304947    |
| 0.6.0   | 3764729529995383980 |
| 0.6.1   | 7756643464666999838 |
| 0.6.2   | 827371074969047862  |
| 0.6.4   | 3612882697748699584 |
| 0.6.5   | 5432643748200410263 |
| 0.6.6   | 6415730362733705279 |
| 0.6.7   | 3995671553375425471 |
| 0.6.8   | 7543835373978771853 |
| 0.6.9   | 3893574637546538559 |
| 0.7.0   | 425036885590395310  |
| 0.7.1   | 2194336714352902668 |
| 0.7.2   | 7743228609268535996 |
| 0.7.3   | 5125159522749666228 |
| 1.0.0   | 3392720560779800260 |
| 1.0.1   | 2167164727892555341 |
| 1.0.2   | 1078324976643066553 |
| 1.0.2.100993 | 6205737992414484907 |
| 1.0.2.101103 | 1480973772525600530 |

## Reporting Issues/Feature Requests

Issues/Feature requests can be submitted by using [this link](https://github.com/thijsvanloef/palworld-server-docker/issues/new/choose).

### Known Issues

Known issues are listed in the [documentation](https://palworld-server-docker.loef.dev/known-issues/)
