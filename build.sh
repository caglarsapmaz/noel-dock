#!/bin/zsh
# Noel Baba'yı derler / Builds Santa.
#   ./build.sh           build/NoelBaba.app + build/NoelBaba.zip
#   ./build.sh install   ayrıca ~/Applications'a kurar ve başlatır / also installs and launches
set -e
cd "${0:A:h}"
# Geçici klasörde paketlenir: iCloud ile eşitlenen klasörlerdeki ek öznitelikler imzalamayı bozar.
# Packaged in a temp folder: xattrs added by iCloud-synced folders break code signing.
A=$(mktemp -d)/NoelBaba.app
rm -rf build/NoelBaba.app build/NoelBaba.zip
mkdir -p build $A/Contents/MacOS $A/Contents/Resources
for arch in arm64 x86_64; do
  swiftc -O -target $arch-apple-macos13.0 noel-baba/noel_baba.swift -o build/NoelBaba-$arch
done
lipo -create build/NoelBaba-arm64 build/NoelBaba-x86_64 -output $A/Contents/MacOS/NoelBaba
cp noel-baba/Info.plist $A/Contents/Info.plist
swiftc -O noel-baba/uygulama_ikonu.swift -o build/uygulama_ikonu
build/uygulama_ikonu build/ikon_1024.png >/dev/null
I=build/NoelBaba.iconset; mkdir -p $I
for s in 16 32 128 256 512; do
  sips -z $s $s build/ikon_1024.png --out $I/icon_${s}x${s}.png >/dev/null
  sips -z $((s*2)) $((s*2)) build/ikon_1024.png --out $I/icon_${s}x${s}@2x.png >/dev/null
done
iconutil -c icns $I -o $A/Contents/Resources/AppIcon.icns
codesign -s - --force $A
ditto -c -k --keepParent $A build/NoelBaba.zip
ditto $A build/NoelBaba.app
echo "✓ build/NoelBaba.zip"

if [[ "$1" == "install" ]]; then
  D=~/Applications/NoelBaba.app
  mkdir -p $D/Contents
  ditto $A $D
  codesign -s - --force $D
  pkill -x NoelBaba || true; sleep 0.5; open $D
  echo "✓ kuruldu / installed: $D"
fi
