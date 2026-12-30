#!/bin/sh

# Check if the local mail relay is running, if enabled
if [ "${MSMTPD_ENABLED:-false}" = "true" ] && ! pgrep -x msmtpd > /dev/null 2>&1
then
    exit 1
fi

# Check if the Keepalived process is running
if pgrep -x keepalived > /dev/null 2>&1
then
    exit 0
else
    exit 1
fi
