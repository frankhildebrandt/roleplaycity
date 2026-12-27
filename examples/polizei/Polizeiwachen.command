#!/bin/sh
set -eu
cd "$(dirname "$0")/../.."
exec ./build/roleplaycity play --game polizei --port 27283
