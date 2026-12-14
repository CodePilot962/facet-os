# Facet OS by CodePilot96

**Deutsch** · [English](#english)

Facet OS ist eine Linux-Distribution auf Basis von Arch Linux mit KDE Plasma,
dunklem Glas-Look und einer eigenen Update-Funktion. Ein ISO für alle Geräte:
Beim Installieren wird erkannt, ob die **Lite**- oder die **Full**-Variante passt.

> Status: **v0.1 „Achat“ – in Entwicklung.** Noch nicht für den Alltag gedacht.

## Aufbau des Repos

| Ordner | Inhalt |
| --- | --- |
| `packages/` | Eigene Pakete (PKGBUILDs) – alles, was Facet OS ausmacht |
| `iso/` | Ergänzungen zum offiziellen archiso-Profil `releng` |
| `scripts/` | Build-Skripte für Pakete und ISO |
| `.github/workflows/` | Automatische Builds über GitHub Actions |

### Pakete

| Paket | Aufgabe |
| --- | --- |
| `facet-base` | Grundsystem: zieht Branding, Einstellungen, Theme, Hardware-Erkennung |
| `facet-branding` | Name, Logo, `os-release` |
| `facet-settings` | zram, Schutz vor Einfrieren (systemd-oomd), Firewall, Update-Repo |
| `facet-theme` | Farbschema „Achat“, Schriften (Inter, JetBrains Mono), Papirus-Icons |
| `facet-hwdetect` | Erkennt, ob Lite oder Full passt |
| `facet-lite` / `facet-full` | Die beiden Varianten (schließen sich gegenseitig aus) |
| `facet-quirks-chromebook` | Chromebook-Tastatur (keyd) und Hilfe für den Sound-Fix |

## Bauen

Pakete und ISO werden auf einem Arch-System (oder im Arch-Container) gebaut:

```bash
./scripts/build-packages.sh   # baut alle Pakete nach ./repo/
sudo ./scripts/build-iso.sh   # baut das ISO nach ./out/
```

Bei jedem Push baut GitHub Actions die Pakete automatisch und legt sie im
Release `testing` ab. Das ISO wird über **Actions → Build ISO** gestartet.

## Update-Kanäle

- **stable** – für alle Nutzer
- **testing** – nur für Tester, im Control Center versteckt

## Lizenz

Der Code steht unter der GPL-3.0 (siehe `LICENSE`).
Name und Logo „Facet OS“ sind nicht Teil der Lizenz.

---

## English

Facet OS is an Arch Linux based distribution with KDE Plasma, a dark glass look
and its own update system. One ISO for every device: the installer detects
whether the **Lite** or **Full** variant fits.

> Status: **v0.1 "Agate" – work in progress.** Not ready for daily use.

Build on Arch (or in an Arch container):

```bash
./scripts/build-packages.sh   # builds all packages into ./repo/
sudo ./scripts/build-iso.sh   # builds the ISO into ./out/
```

Code is licensed under GPL-3.0. The name and logo "Facet OS" are not covered by the license.
