#!/bin/sh
# Entrypoint of the azahar service in .devcontainer/compose.yaml: keeps the
# newest build of 3DSync running in Azahar.  Whenever make writes a new
# .3dsx, or the app is quit, the emulator is restarted with it.  To restart
# without rebuilding: touch output/3ds-arm/3ds/3DSync/3DSync.3dsx
set -u
APP=/work/output/3ds-arm/3ds/3DSync/3DSync.3dsx
# The emulated SD card, bind-mounted from testinfra/emulator/sdmc/.  launch
# needs --sdmc for it: by default Azahar runs in portable mode on a fresh SD
# card inside the session directory, which every relaunch moves aside.
SD=/sdmc

mtime() { stat -c %Y "$APP" 2>/dev/null || echo 0; }

# Prints the build's mtime once it exists and make has stopped writing it.
wait_for_build() {
    while :; do
        a=$(mtime)
        if [ "$a" = 0 ]; then sleep 3; continue; fi
        sleep 2
        [ "$(mtime)" = "$a" ] && { echo "$a"; return; }
    done
}

# First start: the test servers' 3DSync.ini and a file to sync.  Edit the
# copy in testinfra/emulator/sdmc/, not the template.
if [ ! -f "$SD/3ds/3DSync/3DSync.ini" ]; then
    mkdir -p "$SD/3ds/3DSync" "$SD/emutest/saves"
    cp /work/testinfra/emulator/3DSync.ini "$SD/3ds/3DSync/3DSync.ini"
    echo "written on the emulated SD card's first start" > "$SD/emutest/saves/hello.txt"
fi

[ -f "$APP" ] || echo "waiting for $APP (run make)"
while :; do
    built=$(wait_for_build)
    echo "launching $APP"
    if ! mcp-azahar launch "$APP" --sdmc "$SD" --timeout 120s; then
        echo "launch failed; retrying in 10 s"
        sleep 10
        continue
    fi
    while [ "$(mtime)" = "$built" ] && mcp-azahar status >/dev/null 2>&1; do
        sleep 2
    done
    echo "new build, or the emulator stopped: restarting"
    mcp-azahar stop >/dev/null 2>&1 || true
done
