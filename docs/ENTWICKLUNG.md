# Entwicklungsstand v0.1 „Achat“

Dieses Grundgerüst enthält die Basis. Damit ist noch **kein fertiges OS** gebaut:
Das ISO startet ein Live-System mit Plasma im Facet-Look, installieren kann es
noch nicht.

## Erledigt im Gerüst

- [x] Repo-Struktur, Lizenz, README (Deutsch/Englisch)
- [x] Pakete: facet-base, -branding, -settings, -theme, -hwdetect, -lite, -full, -quirks-chromebook
- [x] Update-Repo über GitHub Releases (Kanäle testing und stable)
- [x] ISO-Build auf Basis von archiso/releng mit Live-Benutzer und Plasma
- [x] GitHub Actions für Pakete und ISO

## Nächste Schritte

1. **Signierschlüssel** erstellen (`scripts/create-signing-key.sh`) und als Secret hinterlegen
2. **facet-keyring**-Paket: öffentlicher Schlüssel für pacman, damit installierte Systeme Updates prüfen können
3. **Installer**: Calamares einbinden (steht nicht in den offiziellen Arch-Repos, muss selbst gebaut werden), mit Lite/Full-Auswahl über `facet-hwdetect --json`
4. **Snapshots**: snapper-Konfiguration und grub-btrfs im Installer einrichten
5. **Plymouth**-Bootanimation und **SDDM**-Theme (Login-Screen)
6. **Facet Update**, **Facet Willkommen**, **Facet Doctor** als eigene Apps
7. Ersten Test in einer VM, danach auf dem HP Chromebook 15 (SYNDRA)
