#!/bin/sh
# Proje kökünden veya taşınabilir Pardus paketinden çalışır.
set -eu
cd "$(dirname "$0")"
if [ -f ./Mangala.x86_64 ]; then
    game=./Mangala.x86_64
else
    game=../build/Pardus/Mangala.x86_64
fi
if [ ! -f "$game" ]; then
    printf '%s\n' "Mangala.x86_64 bulunamadı. Pardus paketinin tamamını aynı klasöre çıkarın." >&2
    exit 1
fi
if [ ! -x "$game" ]; then
    chmod u+x "$game"
fi
exec "$game" --fullscreen "$@"
