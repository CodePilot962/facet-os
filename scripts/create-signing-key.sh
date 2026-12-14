#!/usr/bin/env bash
# Erzeugt den GPG-Schlüssel, mit dem alle Facet-Pakete signiert werden.
# Nur EINMAL ausführen und den privaten Schlüssel gut sichern!
set -euo pipefail

name="Facet OS Packages"
email="${1:?Aufruf: $0 deine@email.de}"

gpg --batch --quick-generate-key "$name <$email>" ed25519 sign 3y
key_id=$(gpg --list-keys --with-colons "$email" | awk -F: '/^fpr:/ {print $10; exit}')

mkdir -p keys
gpg --armor --export "$key_id" > keys/facet-packages.asc
gpg --armor --export-secret-keys "$key_id" > facet-packages-PRIVATE.asc

cat <<INFO

Schlüssel erstellt: $key_id

1. keys/facet-packages.asc (öffentlich) ins Repo committen.
2. Inhalt von facet-packages-PRIVATE.asc als GitHub-Secret anlegen:
     Name: FACET_GPG_PRIVATE_KEY
   und die Schlüssel-ID als Secret:
     Name: FACET_GPG_KEY_ID   Wert: $key_id
3. facet-packages-PRIVATE.asc offline sichern (USB-Stick) und danach
   HIER LÖSCHEN. Niemals committen!
INFO
