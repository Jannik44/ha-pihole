<p align="center">
  <img src="pihole/logo.png" alt="Pi-hole" height="140">
</p>

<h1 align="center">Pi-hole für Home Assistant</h1>

<p align="center">
  Netzwerkweiter Werbe- &amp; Tracking-Blocker als Home Assistant Add-on – immer mit dem neuesten offiziellen Pi-hole.
</p>

<p align="center">
  <img alt="Pi-hole Version" src="https://img.shields.io/badge/Pi--hole-2026.11.0-96060c?logo=pihole&logoColor=white">
  <img alt="Architekturen" src="https://img.shields.io/badge/arch-amd64%20%7C%20aarch64%20%7C%20armv7-41bdf5">
  <img alt="Home Assistant" src="https://img.shields.io/badge/Home%20Assistant-Add--on-41bdf5?logo=homeassistant&logoColor=white">
</p>

---

## ✨ Features

- 🛡️ **Offizielles Image** – basiert direkt auf [`pihole/pihole`](https://hub.docker.com/r/pihole/pihole), keine Eigenbauten
- 🔄 **Automatische Updates** – ein GitHub-Workflow prüft täglich auf neue Pi-hole-Releases und hebt die Add-on-Version an; Home Assistant zeigt das Update dann wie gewohnt an
- 🌐 **Host-Netzwerk** – DNS auf Port 53 und optional DHCP für das ganze Netz
- 💾 **Backups inklusive** – alle Daten liegen in `/addon_configs`, also in jedem HA-Backup
- ⚙️ **Einfach konfigurierbar** – Passwort, Port, Upstream-DNS und beliebige `FTLCONF_*`-Werte über die HA-Oberfläche
- 🇩🇪 🇬🇧 Übersetzungen für Deutsch und Englisch

## 🚀 Installation

[![Repository zu Home Assistant hinzufügen](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2FJannik44%2Fha-pihole)

Oder manuell:

1. **Einstellungen → Add-ons → Add-on Store**
2. Oben rechts **⋮ → Repositories**
3. URL dieses Repositories einfügen: `https://github.com/Jannik44/ha-pihole`
4. **Pi-hole** auswählen und installieren
5. Passwort in der **Konfiguration** setzen und starten
6. Weboberfläche: `http://<HA-IP>:81/admin/`
7. Im Router die IP von Home Assistant als DNS-Server eintragen 🎉

## ⚙️ Konfiguration

```yaml
password: "mein-geheimes-passwort"
web_port: 81
timezone: Europe/Berlin
upstream_dns:
  - 1.1.1.1
  - 1.0.0.1
listening_mode: all
env_vars:
  - name: FTLCONF_dns_dnssec
    value: "true"
```

Alle Optionen sind in der [Add-on-Dokumentation](pihole/DOCS.md) beschrieben.

### Vergleich mit `docker-compose`

| docker-compose | Add-on |
| --- | --- |
| `image: pihole/pihole:latest` | neueste Release-Version, automatisch aktualisiert |
| `network_mode: host` | `host_network: true` |
| `cap_add: NET_ADMIN` | `privileged: [NET_ADMIN, SYS_NICE, SYS_TIME]` |
| `WEBPASSWORD` | Option `password` |
| `WEB_PORT: 81` | Option `web_port` |
| `TZ` | automatisch aus HA oder Option `timezone` |
| `./etc-pihole` + `./etc-dnsmasq.d` | `/addon_configs/<id>_pihole/` (+ `dnsmasq.d/`) |
| `restart: always` | `boot: auto` + Watchdog von HA |

## 📁 Aufbau

```
.
├── repository.yaml              # Add-on-Repository-Metadaten
├── pihole/
│   ├── config.yaml              # Add-on-Definition (Version, Ports, Optionen)
│   ├── build.yaml               # Basis-Image je Architektur
│   ├── Dockerfile               # FROM pihole/pihole + Wrapper
│   ├── run.sh                   # Übersetzt HA-Optionen → FTLCONF_* Variablen
│   ├── DOCS.md                  # Doku-Tab in Home Assistant
│   ├── CHANGELOG.md
│   ├── icon.png / logo.png
│   └── translations/            # de + en
└── .github/workflows/
    ├── update-pihole.yaml       # täglicher Versions-Check
    └── lint.yaml                # Add-on-Linter + Test-Build
```

## 🔄 Wie die Updates funktionieren

Home Assistant baut ein Add-on nur neu, wenn sich die `version` ändert. Deshalb wird
nicht `:latest` verwendet, sondern immer die konkrete Release-Version (z. B. `2026.11.0`).
Der Workflow [`update-pihole.yaml`](.github/workflows/update-pihole.yaml) fragt täglich
Docker Hub ab und committet bei einem neuen Release automatisch Version, Basis-Image
und Changelog. Manuell auslösbar über **Actions → Update Pi-hole → Run workflow**.

## ⚠️ Hinweise

- Pi-hole und **AdGuard Home** können nicht gleichzeitig laufen (beide brauchen Port 53).
- Ingress wird nicht unterstützt – die Weboberfläche läuft auf eigenem Port.
- Dies ist ein Community-Projekt und steht in keiner Verbindung zu Pi-hole LLC.

## 📜 Lizenz

Add-on-Code: [PolyForm Noncommercial 1.0.0](LICENSE) – private und andere nicht-kommerzielle Nutzung ist frei. Kommerzielle Nutzung (z. B. Verkauf oder Einsatz in einem kommerziellen Produkt oder Dienst) nur mit meiner schriftlichen Erlaubnis – bitte per [Issue](https://github.com/Jannik44/ha-pihole/issues) anfragen.

Pi-hole selbst steht weiterhin unter der [EUPL](https://github.com/pi-hole/pi-hole/blob/master/LICENSE).
