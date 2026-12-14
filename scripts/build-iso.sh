#!/usr/bin/env bash
# Baut das Facet-OS-ISO auf Basis des offiziellen archiso-Profils "releng".
#
# Optional: FACET_BUILD (z. B. "b5-a1b2c3d") wird an den ISO-Namen angehängt.
#
# Voraussetzungen (Arch Linux, als root):
#   pacman -S archiso
#   ./scripts/build-packages.sh   (vorher als normaler Benutzer)
set -euo pipefail

[[ $EUID -eq 0 ]] || { echo "Bitte als root ausführen (sudo)." >&2; exit 1; }

root=$(cd "$(dirname "$0")/.." && pwd)
releng=/usr/share/archiso/configs/releng
profile="$root/work/profile"
version=$(date +%Y.%m.%d)

[[ -d $releng ]] || { echo "archiso fehlt: pacman -S archiso" >&2; exit 1; }
[[ -f $root/repo/facet.db.tar.gz ]] || { echo "Zuerst ./scripts/build-packages.sh ausführen." >&2; exit 1; }

echo "==> Profil vorbereiten"
rm -rf "$root/work"
mkdir -p "$root/work"
cp -r "$releng" "$profile"

# Eigene Dateien über das Live-System legen
cp -a "$root/iso/airootfs/." "$profile/airootfs/"

# Dienste im Live-System aktivieren (Symlinks werden hier erzeugt statt im Repo
# gespeichert, damit das Repo auch unter Windows sauber bleibt)
sysd="$profile/airootfs/etc/systemd/system"
mkdir -p "$sysd/multi-user.target.wants"
ln -sf /etc/systemd/system/facet-live-setup.service "$sysd/multi-user.target.wants/facet-live-setup.service"
ln -sf /usr/lib/systemd/system/NetworkManager.service "$sysd/multi-user.target.wants/NetworkManager.service"
ln -sf /usr/lib/systemd/system/sddm.service "$sysd/display-manager.service"
ln -sf /usr/lib/systemd/system/graphical.target "$sysd/default.target"

# Netzwerk: NetworkManager statt iwd/systemd-networkd aus releng
rm -f "$profile/airootfs/etc/systemd/system/multi-user.target.wants/iwd.service" \
      "$profile/airootfs/etc/systemd/system/multi-user.target.wants/systemd-networkd.service" \
      "$profile/airootfs/etc/systemd/system/sockets.target.wants/systemd-networkd.socket" \
      "$profile/airootfs/etc/systemd/system/network-online.target.wants/systemd-networkd-wait-online.service"

# Zusätzliche Pakete anhängen
grep -v '^#' "$root/iso/packages.x86_64" >> "$profile/packages.x86_64"

# Name, Version und Dateirechte
# shellcheck disable=SC2016  # $(date) soll erst in profiledef.sh ausgewertet werden
sed -i \
  -e 's/^iso_name=.*/iso_name="facet-os"/' \
  -e 's/^iso_label=.*/iso_label="FACET_$(date +%Y%m)"/' \
  -e 's/^iso_publisher=.*/iso_publisher="CodePilot96 <https:\/\/github.com\/CodePilot962\/facet-os>"/' \
  -e 's/^iso_application=.*/iso_application="Facet OS Live"/' \
  -e "s/^iso_version=.*/iso_version=\"0.1-achat-${version}${FACET_BUILD:+-$FACET_BUILD}\"/" \
  "$profile/profiledef.sh"
while read -r path perms; do
  [[ -z $path || $path == \#* ]] && continue
  sed -i "/^file_permissions=(/a\\  [\"$path\"]=\"$perms\"" "$profile/profiledef.sh"
done < "$root/iso/file_permissions"

# Zeitzone im Live-System
ln -sf /usr/share/zoneinfo/Europe/Berlin "$profile/airootfs/etc/localtime"

# Bootmenüs umbenennen
grep -rl 'Arch Linux' "$profile"/grub "$profile"/syslinux "$profile"/efiboot 2>/dev/null \
  | xargs -r sed -i -e 's/Arch Linux/Facet OS/g' -e 's/install medium/Live/g' -e 's/with speech/mit Sprachausgabe/g'

# Lokales Facet-Repo für den Build einbinden (vor [core])
sed -i "/^\[core\]/i [facet]\nSigLevel = Optional TrustAll\nServer = file://$root/repo\n" "$profile/pacman.conf"

echo "==> Baue ISO (das dauert eine Weile)"
mkarchiso -v -w "$root/work/build" -o "$root/out" "$profile"

echo "==> Fertig:"
ls -lh "$root/out"
