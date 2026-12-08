#!/bin/bash
# switch.sh - blue/green switch for student 15

ID=15
CONF=/etc/nginx/bluegreen$ID/active.conf
LOG=/var/log/deploy_$ID.log
BLUE_PORT=81$ID
GREEN_PORT=82$ID
TRIES=3

# write one line to the log with date and time
log() {
    echo "$(date '+%F %T') $1" >> "$LOG"
}

# port of a color: blue -> 8115, green -> 8215
port_of() {
    if [ "$1" = blue ]; then echo $BLUE_PORT; else echo $GREEN_PORT; fi
}

# main PID of a color's service
pid_of() {
    systemctl show -p MainPID --value "$1$ID"
}

# 1. which color is active now?
if grep -q "$BLUE_PORT" "$CONF"; then
    CURRENT=blue
else
    CURRENT=green
fi

# 2. which color do we want?
case "$1" in
    "")
        if [ "$CURRENT" = blue ]; then TARGET=green; else TARGET=blue; fi
        ;;
    blue|green)
        TARGET=$1
        ;;
    *)
        echo "Usage: $0 [blue|green]"
        exit 2
        ;;
esac

# 3. already active -> NOOP
if [ "$TARGET" = "$CURRENT" ]; then
    log "NOOP already on $TARGET"
    exit 0
fi

# 4. health check: up to TRIES times, 1 second apart
TPORT=$(port_of $TARGET)
ok=0
for i in $(seq $TRIES); do
    if curl -sf -o /dev/null "http://127.0.0.1:$TPORT/health"; then
        ok=1
        break
    fi
    sleep 1
done

if [ $ok -eq 0 ]; then
    log "FAIL $TARGET (port $TPORT) unhealthy - nothing changed"
    exit 1
fi

# 5. backup, write new config, test it
cp "$CONF" "$CONF.bak"
echo "upstream active$ID { server 127.0.0.1:$TPORT; }" > "$CONF"

if ! nginx -t 2>/dev/null; then
    cp "$CONF.bak" "$CONF"
    log "FAIL $TARGET nginx config test failed - restored backup"
    exit 1
fi

# 6. reload (not restart!) and log the switch
systemctl reload nginx
log "SWITCH $CURRENT(pid $(pid_of $CURRENT)) -> $TARGET(pid $(pid_of $TARGET)) OK"
exit 0
