# Global variables
ARG ALPINE_VERSION="3.25.1" \
    KEEPALIVED_VERSION="2.4.3"

# -----------------------------------------------------------------------------------------------

# Set Alpine as the base image for building Keepalived
FROM alpine:${ALPINE_VERSION} AS keepalived-build

# Set arguments for Keepalived version and download
# There is no checksum file upstream, so the checksum has to be updated together with the version
# create with "sha512sum $FILENAME"
ARG ALPINE_VERSION \
    KEEPALIVED_VERSION \
    KEEPALIVED_DOWNLOAD="https://www.keepalived.org/software/keepalived-${KEEPALIVED_VERSION}.tar.gz" \
    KEEPALIVED_DOWNLOAD_CHECKSUM="118a48064713cc7c37a211532886efa61c53f6b6a83926756792f83a45f6809db7fe2367666ce9682a9a1c54c4bec35523d973a6cc88cd25a0d9bce24fb0579c"

# Set shell options
SHELL ["/bin/ash", "-eo", "pipefail", "-c"]

# Set workdir
WORKDIR /tmp/keepalived-build

# Install build dependencies and download Keepalived source code
RUN set -x && \
    apk add --no-cache --virtual .build-deps \
      # For strip command to reduce binary size
      binutils \
      build-base \
      curl \
      libnftnl-dev \
      libnl3-dev \
      linux-headers \
      openssl-dev \
      pkgconf && \
    # Download Keepalived
    curl -sSfLO "${KEEPALIVED_DOWNLOAD}" && \
    # Compare the checksum
    echo "${KEEPALIVED_DOWNLOAD_CHECKSUM}  keepalived-${KEEPALIVED_VERSION}.tar.gz" | sha512sum -c - && \
    # Extract the tarball
    tar -xzf "keepalived-${KEEPALIVED_VERSION}.tar.gz"

# Set workdir to the extracted Keepalived directory
WORKDIR /tmp/keepalived-build/keepalived-${KEEPALIVED_VERSION}

# Build Keepalived
RUN set -x && \
    ./configure \
      --prefix=/opt/keepalived \
      --sysconfdir=/etc \
      --localstatedir=/var \
      --runstatedir=/run \
      --enable-json \
      --disable-iptables \
      --disable-systemd && \
    # Set max number of cores --> half of total, at least one
    CORES=$(( ($(nproc) + 1) / 2 )) && \
    # Compile and install Keepalived
    make -j "${CORES}" && \
    make install && \
    # Strip binary to reduce size
    strip /opt/keepalived/sbin/keepalived

# -----------------------------------------------------------------------------------------------

# Set Alpine as the base image
FROM alpine:${ALPINE_VERSION} AS keepalived

# Build arguments
ARG ALPINE_VERSION \
    KEEPALIVED_SCRIPT_USER="keepalived_script" \
    KEEPALIVED_SCRIPT_USER_UID="1000" \
    KEEPALIVED_SCRIPT_USER_GID="1000" \
    KEEPALIVED_VERSION

# Set shell options
SHELL ["/bin/ash", "-eo", "pipefail", "-c"]

# Set environment variables
    # Set Keepalived path
ENV PATH="/opt/keepalived/sbin:${PATH}" \
    # Set Timezone
    TZ="Europe/Vienna" \
    # Set Keepalived configuration file
    KEEPALIVED_CONFIG="/etc/keepalived/keepalived.conf" \
    # Set additional Keepalived command line options
    KEEPALIVED_OPTIONS="--log-detail" \
    # Start a local mail relay for Keepalived (true or false)
    MSMTPD_ENABLED="false" \
    # Set port for the local mail relay, only reachable via 127.0.0.1
    MSMTPD_PORT="2525"

# Healthcheck
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
  CMD ["/files/scripts/healthcheck.sh"]

# Install runtime dependencies
    # Fix CVE-2026-124747 until new alpine Image is released
RUN apk upgrade --no-cache && \
    apk add --no-cache \
      libcrypto3 \
      libnftnl \
      libnl3 \
      libssl3 \
      # For sending mails, Keepalived itself supports neither TLS nor authentication
      msmtp \
      # Tini as a minimal init system to handle signal processing
      tini \
      # For timezone handling
      tzdata

# Add user and group for the check and notify scripts
# Keepalived itself needs root, but uses the user "keepalived_script" for scripts, if it exists
RUN addgroup -g "${KEEPALIVED_SCRIPT_USER_GID}" -S "${KEEPALIVED_SCRIPT_USER}" && \
    adduser -u "${KEEPALIVED_SCRIPT_USER_UID}" -S -D -H -G "${KEEPALIVED_SCRIPT_USER}" "${KEEPALIVED_SCRIPT_USER}" && \
    mkdir -p /etc/keepalived

# Copy Keepalived from the build stage
COPY --from=keepalived-build /opt/keepalived/sbin/keepalived /opt/keepalived/sbin/keepalived

# Copy example files, Keepalived skips configuration files which are executable
COPY --chmod=644 files/examples/keepalived.conf files/examples/msmtprc /files/examples/

# Copy scripts and set permissions (/files/scripts/*.sh need to be executable)
COPY --chmod=755 files/scripts /files/scripts

# Set build date argument here, because caching would break otherwise
# It is set during the build process in the reusable workflow
ARG BUILD_DATE

# Set labels
LABEL org.opencontainers.image.authors="Bleala" \
      org.opencontainers.image.vendor="Bleala" \
      org.opencontainers.image.version="${KEEPALIVED_VERSION}" \
      org.opencontainers.image.created="${BUILD_DATE}" \
      org.opencontainers.image.title="Keepalived-DOCKERIZED" \
      org.opencontainers.image.description="Keepalived - Load balancing & high availability for Linux. DOCKERIZED!" \
      org.opencontainers.image.documentation="https://www.keepalived.org/manpage.html" \
      org.opencontainers.image.url="https://hub.docker.com/r/bleala/keepalived" \
      org.opencontainers.image.source="https://github.com/Bleala/Keepalived-DOCKERIZED"

# Run start script
ENTRYPOINT ["/sbin/tini", "--", "/bin/sh", "/files/scripts/start.sh"]
