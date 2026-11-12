# Pi-hole – Home Assistant Add-on

Dieses Add-on startet das **offizielle** `pihole/pihole` Docker-Image direkt auf deinem
Home Assistant Host – mit Host-Netzwerk, damit Pi-hole DNS (Port 53) und optional DHCP
für dein ganzes Netzwerk bereitstellen kann.

## Installation

1. Repository in Home Assistant hinzufügen (siehe README).
2. **Pi-hole** installieren.
3. Unter **Konfiguration** ein Web-Passwort setzen.
4. Add-on starten und **Weboberfläche öffnen** (`http://<HA-IP>:81/admin/`).
5. In deinem Router die IP-Adresse von Home Assistant als DNS-Server eintragen.

## Konfiguration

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

| Option | Beschreibung |
| --- | --- |
| `password` | Passwort der Weboberfläche. Leer = zufälliges Passwort (steht im Log). Solange es hier gesetzt ist, lässt es sich nicht in der Weboberfläche ändern. |
| `web_port` | Port der Weboberfläche. Standard `81`, da `80` häufig belegt ist. |
| `timezone` | Optional, z. B. `Europe/Berlin`. Standard: Zeitzone von Home Assistant. |
| `upstream_dns` | Upstream-DNS-Server. Format `IP` oder `IP#Port`. Leere Liste = in der Weboberfläche verwalten. |
| `listening_mode` | `all`, `local`, `single` oder `bind`. |
| `env_vars` | Beliebige [FTLCONF_*](https://docs.pi-hole.net/docker/configuration/) Variablen. Per Umgebungsvariable gesetzte Werte sind in der Weboberfläche schreibgeschützt. |

> **Hinweis:** Ändert man `web_port`, funktioniert der Button „Weboberfläche öffnen“
> nicht mehr automatisch – dann einfach `http://<HA-IP>:<web_port>/admin/` aufrufen.

## Daten & Backup

Alle Pi-hole-Daten (`pihole.toml`, Gravity-Datenbank, Listen, Query-Log, eigene
`dnsmasq.d`-Dateien) liegen in `/addon_configs/<id>_pihole/` und sind damit in den
Home-Assistant-Backups enthalten. Über das Samba- oder File-Editor-Add-on kommst du direkt dran.

### Umzug von einer bestehenden Docker-Installation

1. Add-on einmal starten und wieder stoppen.
2. Den Inhalt deines alten `etc-pihole`-Ordners nach `/addon_configs/<id>_pihole/` kopieren.
3. Den Inhalt deines alten `etc-dnsmasq.d`-Ordners nach `/addon_configs/<id>_pihole/dnsmasq.d/` kopieren.
4. Add-on starten.

## DHCP

Das Add-on läuft im Host-Netzwerk und hat `NET_ADMIN` – DHCP kann also in der
Weboberfläche unter *Settings → DHCP* aktiviert werden. Deaktiviere vorher den DHCP-Server
deines Routers.

## Fehlerbehebung

- **Port 53 belegt:** Ein anderes DNS-Add-on (z. B. AdGuard Home) läuft bereits – nur eines von beiden geht.
- **Passwort vergessen:** Option `password` setzen und Add-on neu starten.
- **Log:** Reiter *Protokoll* des Add-ons.
