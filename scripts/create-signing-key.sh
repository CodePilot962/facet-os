#!/usr/bin/env bash
# Erzeugt den GPG-Schlüssel, mit dem alle Facet-Pakete signiert werden,
# und legt den öffentlichen Teil im Paket facet-keyring ab.
# Nur EINMAL ausführen und den privaten Schlüssel gut sichern!
#
# Unter Windows in "Git Bash" ausführen (bringt gpg mit):
#   bash scripts/create-signing-key.sh deine@email
set -euo pipefail

name="Facet OS Packages"
email="${1:?Aufruf: bash scripts/create-signing-key.sh deine@email}"
root=$(cd "$(dirname "$0")/.." && pwd)
keyring_dir="$root/packages/facet-keyring"

# Ohne Passwort, damit GitHub Actions automatisch signieren kann.
# Der Schutz kommt über die GitHub-Secrets und das Offline-Backup.
gpg --batch --pinentry-mode loopback --passphrase '' \
    --quick-generate-key "$name <$email>" ed25519 sign 3y
fpr=$(gpg --list-keys --with-colons "$email" | awk -F: '/^fpr:/ {print $10; exit}')

mkdir -p "$keyring_dir"
gpg --armor --export "$fpr" > "$keyring_dir/facet.gpg"
echo "${fpr}:4:" > "$keyring_dir/facet-trusted"
: > "$keyring_dir/facet-revoked"
gpg --armor --export-secret-keys "$fpr" > "$root/facet-packages-PRIVATE.asc"

cat <<INFO

Schlüssel erstellt. Fingerabdruck:
  $fpr

Als GitHub-Secrets anlegen (Repo -> Settings -> Secrets and variables -> Actions):
  FACET_GPG_PRIVATE_KEY = kompletter Inhalt von facet-packages-PRIVATE.asc
  FACET_GPG_KEY_ID      = $fpr

Danach facet-packages-PRIVATE.asc offline sichern (USB-Stick) und
aus diesem Ordner LÖSCHEN. Die Datei steht in .gitignore und wird nie committet.
INFO
