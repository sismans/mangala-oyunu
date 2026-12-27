#!/bin/sh
cd "$(dirname "$0")" || exit 1
exec ./Mangala.x86_64 --rendering-method gl_compatibility "$@"
