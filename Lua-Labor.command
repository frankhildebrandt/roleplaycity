#!/bin/zsh
set -eu
cd "${0:A:h}"
export LOCALAPPDATA="$PWD/build/solo"
export RPC_LAB_MCP=1
export RPC_PHOTO_DIRECTORY="$PWD/build/labor/photos"
mkdir -p "$LOCALAPPDATA" "$RPC_PHOTO_DIRECTORY"
exec ./build/roleplaycity labor "${1:-ironhook}"
