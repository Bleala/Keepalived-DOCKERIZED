# [Keepalived](https://www.keepalived.org/manpage.html "Official Documentation")-DOCKERIZED

[![Image Version](https://img.shields.io/github/v/release/Bleala/Keepalived-DOCKERIZED?sort=semver&display_name=tag&style=flat&label=Version&link=https%3A%2F%2Fgithub.com%2FBleala%2FKeepalived-DOCKERIZED%2Freleases)](https://github.com/Bleala/Keepalived-DOCKERIZED/releases)
[![Docker Stars](https://img.shields.io/docker/stars/bleala/keepalived?style=flat&label=Docker%20Stars)](https://hub.docker.com/r/bleala/keepalived)
[![Docker Pulls](https://img.shields.io/docker/pulls/bleala/keepalived?style=flat&label=Docker%20Pulls)](https://hub.docker.com/r/bleala/keepalived)
[![Container Build Check 🐳✅](https://github.com/Bleala/Keepalived-DOCKERIZED/actions/workflows/container-build-check.yaml/badge.svg)](https://github.com/Bleala/Keepalived-DOCKERIZED/actions/workflows/container-build-check.yaml)
[![Signed by: Sigstore/Cosign](https://img.shields.io/badge/Signed_by-Sigstore%2FCosign-blue?style=flat&logo=sigstore&logoColor=white)](https://github.com/sigstore/cosign)

Keepalived - Load balancing & high availability for Linux. DOCKERIZED!

---

## About Keepalived

**Disclaimer:** I am just the maintainer of this docker container, I did not write the software. Visit the [Official Keepalived Website](https://www.keepalived.org/ "Official Keepalived Website") or the [Official Keepalived Github Repository](https://github.com/acassen/keepalived "Keepalived Github Repository") to thank the author(s)! :)

Keepalived provides high availability and load balancing for Linux systems.

Some of the core features of Keepalived are:

* **VRRP:** Moves a virtual IP to another node, if the active node fails.
* **Health checks:** Runs scripts and changes the priority of a node depending on the result.
* **Signed adverts:** Protects VRRP adverts with HMAC-SHA256 (since version 2.4.0).
* **Mail notifications:** Sends a mail, if the state of a node changes.
* **IPv4 and IPv6:** Supports both with VRRP version 3.

---

## Links

Official Website: <https://www.keepalived.org/>

Official Github Repository: <https://github.com/acassen/keepalived>

Docs: <https://www.keepalived.org/manpage.html>

My Github Repository: <https://github.com/Bleala/Keepalived-DOCKERIZED>

---

## Downloads

Docker Hub: <https://hub.docker.com/r/bleala/keepalived>

Github Container Registry: <https://github.com/Bleala/Keepalived-DOCKERIZED/pkgs/container/keepalived>

---

## Image, Versions and Architecture

I built this image based on [Alpine Linux](https://hub.docker.com/_/alpine "Alpine Linux Image") to keep it as slim as possible.

There will always be two different versions:

| Tag | Content |
| :-------------: | :-------------: |
| latest | Contains the latest stable version |
| x.x.x | Contains the Keepalived and Alpine versions mentioned at the bottom of the page and in the release notes |

I am using semantic versioning for this image. For all supported architectures there are the following versioned tags:

* Latest
* Major (1)
* Minor (1.0)
* Patch (1.0.0)

There are also several platforms supported:

Platforms:

* linux/amd64
* linux/arm64
* linux/arm/v7

---

## Image Signing & Verification

To ensure the authenticity and integrity of my images, all `bleala/keepalived` images pushed to `Docker Hub` and `GitHub Container Registry` (and maybe more in the future) are signed using [Cosign](https://github.com/sigstore/cosign "Cosign").

I use a static key pair for signing. The public key required for verification, `cosign.pub`, is available in the root of this GitHub repository:

* **Public Key:** [`cosign.pub`](https://github.com/Bleala/Keepalived-DOCKERIZED/blob/main/cosign.pub "cosign.pub")

### How to Verify an Image

You can verify the signature of an image to ensure it hasn't been tampered with and originates from me.

1. **Install Cosign:**
    If you don't have Cosign installed, follow the official installation instructions: [Cosign Installation Guide](https://docs.sigstore.dev/cosign/system_config/installation/ "Cosign Installation Guide").

2. **Obtain the Public Key:**
    Download the [`cosign.pub`](https://github.com/Bleala/Keepalived-DOCKERIZED/blob/main/cosign.pub "cosign.pub") file from this repository or clone the repository to access it locally.

3. **Verify the Image:**
    Use the `cosign verify` command. It is highly recommended to verify against the image **digest** (e.g., `sha256:...`) rather than a mutable tag (like `latest` or `2.4.3`). You can find image digests on Docker Hub or GitHub Container Registry.

    ```bash
    # Ensure 'cosign.pub' is in your current directory, or provide the full path to it.
    # Replace <registry>/bleala/keepalived@sha256:<image-digest> with the actual image reference and its digest.

    # Example for an image on Docker Hub:
    cosign verify --key cosign.pub docker.io/bleala/keepalived@sha256:<ACTUAL_IMAGE_DIGEST_HERE>

    # Example for an image on GitHub Container Registry:
    cosign verify --key cosign.pub ghcr.io/bleala/keepalived@sha256:<ACTUAL_IMAGE_DIGEST_HERE>
    ```

---

## Usage

Keepalived sets the virtual IPs on the host, so the container needs the host network and two capabilities.

To start the container you can run the following

```bash
docker run -d --network host \
        --cap-add NET_ADMIN --cap-add NET_RAW \
        -v /path/to/your/config:/etc/keepalived/keepalived.conf:ro \
        bleala/keepalived:latest
```

But since docker compose is easier to maintain, I'll give you a valid docker compose example.

```docker-compose.yml
---
secrets:
  # Key to sign the VRRP adverts, the same on every node
  keepalived-hmac-key:
    environment: KEEPALIVED_HMAC_KEY

services:
  # Keepalived - Load balancing & high availability for Linux. DOCKERIZED!
  # https://hub.docker.com/r/bleala/keepalived
  # https://github.com/Bleala/Keepalived-DOCKERIZED
  keepalived:
    image: bleala/keepalived:latest
    container_name: keepalived
    hostname: keepalived
    restart: always
    cap_add:
      # For adding and removing the virtual IPs
      - NET_ADMIN
      # For sending and receiving VRRP adverts
      - NET_RAW
    security_opt:
      - no-new-privileges:true
    environment:
      # Optional: set your timezone, for correct container and log time, default to Europe/Vienna
      TZ: Europe/Vienna
      # Optional: set different Keepalived configuration file location, default to /etc/keepalived/keepalived.conf
      KEEPALIVED_CONFIG: /etc/keepalived/keepalived.conf
      # Optional: set additional Keepalived command line options, default to --log-detail
      KEEPALIVED_OPTIONS: --log-detail
      # Optional: start a local mail relay for Keepalived, default to false
      MSMTPD_ENABLED: "false"
      # Optional: set different port for the local mail relay, default to 2525
      MSMTPD_PORT: 2525
    # Virtual IPs have to be set on the host
    network_mode: host
    secrets:
      - source: keepalived-hmac-key
        target: /run/secrets/keepalived-hmac-key
        # Keepalived warns, if others can read the key
        mode: "0600"
    volumes:
      - type: bind
        source: /path/to/keepalived.conf
        target: /etc/keepalived/keepalived.conf
        read_only: true
```

You can start the docker-compose.yml with the following command

```bash
docker compose up -d
```

If you want to see the container logs, you can run

```bash
docker compose logs -f
```

or

```bash
docker logs -f keepalived
```

---

## Config

There is no default configuration on purpose, because a wrong virtual IP can break your network. The container stops with an error, if you do not mount your own `keepalived.conf`.

In this projects GitHub repository, you will find a [keepalived.conf](https://github.com/Bleala/Keepalived-DOCKERIZED/tree/main/docker/files/examples "keepalived.conf") that can serve as a starting point:

```conf
! Example configuration file for Keepalived
! https://www.keepalived.org/manpage.html

global_defs {
    # VRRP version 3 supports IPv4 and IPv6
    vrrp_version 3
    # Use a different name on every node
    router_id node1
}

vrrp_instance EXAMPLE {
    state BACKUP
    interface eth0
    # Same ID on every node
    virtual_router_id 10
    # Different priority on every node, the highest one gets the virtual IP
    priority 100
    advert_int 1

    # Signs every advert, needs the same key on every node
    # Create a key with: printf 'hex:%s' "$(openssl rand -hex 32)"
    auth_hmac {
        key 1 file:/run/secrets/keepalived-hmac-key
        active_key 1
        # Start with receive-only, then permissive and finally enforce, if you add this to running nodes
        mode enforce
    }

    virtual_ipaddress {
        192.0.2.100/24
    }
}
```

You can find all possible configuration options in the [official Keepalived documentation](https://www.keepalived.org/manpage.html).

**Attention:** The `keepalived.conf` must not be executable, otherwise Keepalived ignores it. The container stops with an error in this case.

Environment variables of the container can be used inside the configuration with `${_ENV NAME}`.

I recommend to test your configuration directly with the container like this:

```keepalived-check-config
docker run --rm --name keepalived-check-config \
        --network host --cap-add NET_ADMIN --cap-add NET_RAW \
        --volume /path/to/keepalived.conf:/etc/keepalived/keepalived.conf:ro \
        --entrypoint /files/scripts/checkconf.sh \
        bleala/keepalived:latest
```

The test does not set any virtual IPs. If you use a key file, it has to be mounted as well.

---

### Signed VRRP adverts (HMAC)

The old `authentication` block with `auth_pass` does nothing with VRRP version 3, Keepalived ignores it. Use `auth_hmac` instead.

Create a key and use the same one on every node:

```bash
printf 'hex:%s' "$(openssl rand -hex 32)"
```

If your nodes are already running, change the `mode` step by step, so that no node loses the others:

1. Update every node to version 2.4.0 or newer and add `auth_hmac` with `mode receive-only`.
2. Change every node to `mode permissive`.
3. Change every node to `mode enforce`.

**Attention:** Nodes with different keys do not accept each other and all of them set the virtual IP. The clocks of all nodes have to be in sync.

Signed adverts prevent, that another device in your network demotes the active node. They do not prevent, that a device sets the virtual IP itself.

---

### Mail notifications

Keepalived can send mails, but it supports neither TLS nor authentication. If your mail server needs one of them, you can start a small local mail relay ([msmtpd](https://marlam.de/msmtp/ "msmtp")) inside the container. It is disabled by default.

1. Set `MSMTPD_ENABLED` to `true`.
2. Mount your own `msmtprc` to `/etc/msmtprc`. You will find an [example](https://github.com/Bleala/Keepalived-DOCKERIZED/tree/main/docker/files/examples "msmtprc") in this projects GitHub repository:

    ```conf
    # Example configuration file for msmtp
    # https://marlam.de/msmtp/msmtp.html

    defaults
    host                smtp.example.com
    port                465
    auth                on
    user                keepalived@example.com
    # Read the password from a file, so that it is not part of this configuration
    passwordeval        "cat /run/secrets/keepalived-smtp-password"
    from                keepalived@example.com
    tls                 on
    # Use "on" for port 587
    tls_starttls        off
    tls_trust_file      /etc/ssl/certs/ca-certificates.crt
    # Directs the log information to standard output
    logfile             -

    account             default
    ```

3. Add the mail settings to the `global_defs` block of your `keepalived.conf`:

    ```conf
    global_defs {
        notification_email {
            admin@example.com
        }
        notification_email_from keepalived@example.com
        # Local mail relay, use the port of MSMTPD_PORT
        smtp_server 127.0.0.1 2525
        # Without this setting Keepalived does not send mails for VRRP
        smtp_alert_vrrp true
    }
    ```

**Attention:** The mail relay is only reachable via `127.0.0.1`, but with the host network every program on the host can send mails through it without a password.

---

## User

Keepalived needs `root` inside the container to change IP addresses.

Check and notify scripts run as the user `keepalived_script`, so your scripts have to be readable and executable for this user.

The `UID` and `GID` for this user are `1000` by default.

---

## Environment Variables

You can set five different environment variables if you want to:

| **Variable** | **Info** | **Value** |
| :----: | :----: | :----: |
| `TZ` | To set the correct container and log time | optional, default to `Europe/Vienna`, look [here for possible values](https://en.wikipedia.org/wiki/List_of_tz_database_time_zones "Timezones") |
| `KEEPALIVED_CONFIG` | Set a custom path where `keepalived` should look for a `keepalived.conf` | optional, default to `/etc/keepalived/keepalived.conf` |
| `KEEPALIVED_OPTIONS` | Set additional command line options for `keepalived` | optional, default to `--log-detail` |
| `MSMTPD_ENABLED` | Set to `true` to start a local mail relay for `keepalived` | optional, default to `false` |
| `MSMTPD_PORT` | Set a custom port for the local mail relay | optional, default to `2525` |

---

## Build instructions

Clone this repo and then:

```bash
cd Keepalived-DOCKERIZED/docker
docker build -t bleala/keepalived:dev .
```

Or you can use the provided [docker-compose.override.yml](https://github.com/Bleala/Keepalived-DOCKERIZED/blob/main/docker/docker-compose.override.yml "docker-compose.override.yml") file:

```bash
docker compose -f docker-compose.override.yml build
```

For more information on using multiple compose files [see here](https://docs.docker.com/compose/production/). You can also find a prebuilt docker image from [Docker Hub](https://hub.docker.com/r/bleala/keepalived/ "Docker Hub"), which can be pulled with this command:

```bash
docker pull bleala/keepalived:latest
```

---

## Contribution

I'm glad, if you want to contribute something to the `Keepalived` container.

Feel free to create a PR with your changes and I will merge it, if it's ok.

**Attention**: Please use the `main` branch for pull requests, a CI pipeline is going to run to check, if the container will build!

---

## Versions

**2.4.3 - 30.12.2026:**

* Initial Release.
* Keepalived Version: 2.4.3
* Alpine Version: 3.25.1

**Current Versions:**<br>

* Keepalived 2.4.3, Alpine 3.25.1

---

### Hope you enjoy it! :)

---
