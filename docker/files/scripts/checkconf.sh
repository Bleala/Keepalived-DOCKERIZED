#!/bin/sh

# Keepalived skips executable configuration files and would run without any virtual IP
if [ -x "${KEEPALIVED_CONFIG:-/etc/keepalived/keepalived.conf}" ]
then
    echo "ERROR: ${KEEPALIVED_CONFIG:-/etc/keepalived/keepalived.conf} is executable, Keepalived would ignore it."
    echo "Remove the permission on the host with: chmod a-x /path/to/keepalived.conf"
    exit 1
fi

# Check if a Keepalived configuration file is provided
if [ -f "${KEEPALIVED_CONFIG:-/etc/keepalived/keepalived.conf}" ]
then
    # Check if the Keepalived configuration file is valid
    if /opt/keepalived/sbin/keepalived --log-console --config-test --use-file "${KEEPALIVED_CONFIG:-/etc/keepalived/keepalived.conf}"
    then
        echo "No errors in ${KEEPALIVED_CONFIG:-/etc/keepalived/keepalived.conf}."
    else
        echo "Errors in ${KEEPALIVED_CONFIG:-/etc/keepalived/keepalived.conf}, see the messages above."
        exit 1
    fi

# What to do, if no Keepalived configuration file is provided
else
    # Warn if no configuration file is provided
    echo "No Keepalived configuration file provided!"
    echo "Exiting with error code 1."

    # Exit with error code 1
    exit 1
fi
