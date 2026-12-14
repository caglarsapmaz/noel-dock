#!/bin/zsh
# Dock'taki uygulamalara Noel ikonu koyar / Puts Christmas icons on the apps in your Dock.
#   ./ikonlar.sh          uygula / apply
#   ./ikonlar.sh geri     orijinal ikonlara dön / restore original icons
# macOS Terminal uygulamasında çalıştır / run it in the macOS Terminal app.
set -e
cd "${0:A:h}"
mkdir -p build/png
swiftc -O ikonlar/noel_ikon.swift -o build/noel_ikon
swiftc -O ikonlar/ikon_uygula.swift -o build/ikon_uygula

APPS=("${(@f)$(build/ikon_uygula liste)}")
[[ -z "$APPS[1]" ]] && { echo "Dock'ta uygun uygulama yok / no eligible apps in the Dock"; exit 1; }
MINE=(); ADMIN=()
for a in $APPS; do [[ -O "$a" ]] && MINE+=("$a") || ADMIN+=("$a"); done

run() {  # $1 = geri | uygula
  local args=($1); [[ $1 == uygula ]] && args+=("$PWD/build/png")
  (( $#MINE )) && build/ikon_uygula $args $MINE
  if (( $#ADMIN )); then
    echo "Yönetici uygulamaları için şifre / password for admin-owned apps:"
    sudo build/ikon_uygula $args $ADMIN
  fi
}

run geri   # süslemeler üst üste binmesin / never decorate an already decorated icon
if [[ "$1" != "geri" ]]; then
  STYLES=(santa isik geyik bere cobanpuskulu elf hediye silindir girland atki bere2 hediye2 atki2)
  SPECS=(); i=0
  for a in $APPS; do SPECS+=("$a::${STYLES[i % $#STYLES + 1]}"); (( i += 1 )); done
  build/noel_ikon build/png $SPECS
  run uygula
fi
killall Dock
echo "✓ Bitti / Done"
