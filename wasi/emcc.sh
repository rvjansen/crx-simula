#!/bin/sh
exec emcc "$@" "$(dirname "$0")/unsupported.c"
