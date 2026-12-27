#!/bin/sh
# Pardus ve Windows paketlerini build/ altına üretir. Kullanım: GODOT=/yol/godot sh paket/paketle.sh
set -eu
cd "$(dirname "$0")/.."
GODOT=${GODOT:-godot}
mkdir -p build/Pardus build/Windows
touch build/.gdignore
"$GODOT" --headless --import
"$GODOT" --headless --export-release Linux
"$GODOT" --headless --export-release "Windows Desktop"
for d in Pardus Windows; do
    cp README.md docs/KURALLAR.md docs/VARLIKLAR.md LICENSE assets/Godot.txt assets/Lato.txt assets/Gentium.txt "build/$d/"
done
cp paket/Mangala.sh paket/Uyumluluk.sh build/Pardus/
cp paket/Mangala.bat paket/Uyumluluk.bat build/Windows/
chmod +x build/Pardus/Mangala.x86_64 build/Pardus/*.sh
cd build
rm -f Mangala-Pardus.zip Mangala-Windows.zip
zip -qr Mangala-Pardus.zip Pardus
zip -qr Mangala-Windows.zip Windows
