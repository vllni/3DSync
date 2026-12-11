#!/bin/sh
# Run in the devcontainer: registers the emulator of the azahar service
# (.devcontainer/compose.yaml) as mcp-azahar's default session, with
# 3DSync's symbols, so the CLI and `mcp-azahar serve` (.mcp.json) drive it.
# Once is enough; the session outlives the restarts after a rebuild.
set -eu
cd "$(dirname "$0")/../.."
mcp-azahar stop >/dev/null 2>&1 || true   # forget an earlier attachment
exec mcp-azahar attach --address 172.31.58.10:45987 \
    --elf output/3ds-arm/3DSync.elf --timeout 60s "$@"
