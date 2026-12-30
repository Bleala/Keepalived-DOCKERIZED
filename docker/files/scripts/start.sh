#!/bin/sh

# Check if a Keepalived configuration file is provided
# There is no default configuration on purpose, a wrong virtual IP can break the network
if [ ! -f "${KEEPALIVED_CONFIG:-/etc/keepalived/keepalived.conf}" ]
then
    echo "ERROR: No Keepalived configuration file found at ${KEEPALIVED_CONFIG:-/etc/keepalived/keepalived.conf}."
    echo "You can find an example configuration file at /files/examples/keepalived.conf."
    exit 1
fi

# Keepalived skips executable configuration files and would run without any virtual IP
if [ -x "${KEEPALIVED_CONFIG:-/etc/keepalived/keepalived.conf}" ]
then
    echo "ERROR: ${KEEPALIVED_CONFIG:-/etc/keepalived/keepalived.conf} is executable, Keepalived would ignore it."
    echo "Remove the permission on the host with: chmod a-x /path/to/keepalived.conf"
    exit 1
fi

# Start the local mail relay, if enabled
if [ "${MSMTPD_ENABLED:-false}" = "true" ]
then
    # Check if a msmtp configuration file is provided
    if [ ! -f "/etc/msmtprc" ]
    then
        echo "ERROR: MSMTPD_ENABLED is true, but no msmtp configuration file found at /etc/msmtprc."
        echo "You can find an example configuration file at /files/examples/msmtprc."
        exit 1
    fi

    # Subshell, so that tini and not Keepalived is the parent process
    (/usr/bin/msmtpd --interface=127.0.0.1 --port="${MSMTPD_PORT:-2525}" &)
    echo "Local mail relay is listening on 127.0.0.1:${MSMTPD_PORT:-2525}."
fi

# Remove pid files from the last run, otherwise Keepalived does not start after a container restart
rm -rf /run/keepalived /run/keepalived*.pid

# Start Keepalived
# KEEPALIVED_OPTIONS can contain multiple options --> word splitting is intended
# shellcheck disable=SC2086
exec /opt/keepalived/sbin/keepalived \
    --dont-fork \
    --log-console \
    --use-file "${KEEPALIVED_CONFIG:-/etc/keepalived/keepalived.conf}" \
    ${KEEPALIVED_OPTIONS}
