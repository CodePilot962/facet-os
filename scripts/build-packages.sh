#!/usr/bin/env bash
# Baut alle Facet-Pakete und erzeugt daraus das Paket-Repo "facet" in ./repo/
#
# Muss auf Arch Linux (oder im Arch-Container) als normaler Benutzer laufen,
# weil makepkg nicht als root läuft.
#
# Optional: GPG_KEY_ID setzen, dann werden Pakete und Datenbank signiert.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
repo="$root/repo"
mkdir -p "$repo"

sign_args=()
if [[ -n ${GPG_KEY_ID:-} ]]; then
  sign_args=(--sign --key "$GPG_KEY_ID")
  echo "==> Signiere mit Schlüssel $GPG_KEY_ID"
else
  echo "==> Kein GPG_KEY_ID gesetzt: Pakete werden NICHT signiert (nur zum Testen)."
fi

for dir in "$root"/packages/*/; do
  name=$(basename "$dir")
  echo "==> Baue $name"
  (
    cd "$dir"
    # -d: Abhängigkeiten nicht prüfen (alles sind arch=any-Pakete ohne Kompilieren)
    PKGDEST="$repo" makepkg -d -f -c --noconfirm "${sign_args[@]}"
  )
done

echo "==> Erzeuge Repo-Datenbank"
repo_args=(-n -R)
if [[ -n ${GPG_KEY_ID:-} ]]; then
  repo_args+=(--sign --key "$GPG_KEY_ID" --verify)
fi
repo-add "${repo_args[@]}" "$repo/facet.db.tar.gz" "$repo"/*.pkg.tar.zst

echo "==> Fertig: $repo"
ls -1 "$repo"
