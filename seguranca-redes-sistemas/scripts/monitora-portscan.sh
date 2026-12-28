#!/bin/bash

LOG="/var/log/snort/portscan.log"
SCRIPT="/usr/local/sbin/bloqueia-portscan.sh"

tail -n 0 -F "$LOG" | while read -r LINHA; do

    if [[ "$LINHA" == *"(portscan)"* ]]; then

        ORIGEM=$(echo "$LINHA" | awk '{print $1}')
        DESTINO=$(echo "$LINHA" | awk '{print $3}')

        echo "Port scan detectado: $ORIGEM -> $DESTINO"

        "$SCRIPT" "$ORIGEM" "$DESTINO"

    fi

done
