#!/bin/bash
# Home Assistant wrapper around the official Pi-hole entrypoint.
# Translates /data/options.json into Pi-hole FTLCONF_* environment variables.
set -euo pipefail

OPTIONS=/data/options.json
log() { echo "[ha-pihole] $*"; }

opt() { jq -r "$1 // empty" "$OPTIONS"; }

if [[ ! -f "$OPTIONS" ]]; then
    log "No ${OPTIONS} found – starting Pi-hole with defaults."
    exec start.sh
fi

# --- Persistent storage --------------------------------------------------
# /etc/pihole is mapped to /addon_configs/<slug>_pihole by the Supervisor.
mkdir -p /etc/pihole/dnsmasq.d
if [[ -d /etc/dnsmasq.d && ! -L /etc/dnsmasq.d ]]; then
    cp -an /etc/dnsmasq.d/. /etc/pihole/dnsmasq.d/ 2>/dev/null || true
    rm -rf /etc/dnsmasq.d
fi
[[ -L /etc/dnsmasq.d ]] || ln -s /etc/pihole/dnsmasq.d /etc/dnsmasq.d

# --- Options ----------------------------------------------------------------
password="$(opt '.password')"
if [[ -n "$password" ]]; then
    export FTLCONF_webserver_api_password="$password"
    log "Web password set from add-on configuration."
else
    log "No password configured – Pi-hole will generate a random one (see log below)."
fi

web_port="$(opt '.web_port')"
export FTLCONF_webserver_port="${web_port:-81}"
log "Web interface port: ${FTLCONF_webserver_port}"

timezone="$(opt '.timezone')"
if [[ -n "$timezone" ]]; then
    export TZ="$timezone"
fi
log "Timezone: ${TZ:-UTC}"

upstreams="$(jq -r '(.upstream_dns // []) | map(select(length > 0)) | join(";")' "$OPTIONS")"
if [[ -n "$upstreams" ]]; then
    export FTLCONF_dns_upstreams="$upstreams"
    log "Upstream DNS: ${upstreams}"
fi

listening_mode="$(opt '.listening_mode')"
if [[ -n "$listening_mode" ]]; then
    export FTLCONF_dns_listeningMode="${listening_mode^^}"
    log "DNS listening mode: ${FTLCONF_dns_listeningMode}"
fi

# Allow custom files in /etc/dnsmasq.d (needed for custom dnsmasq snippets)
export FTLCONF_misc_etc_dnsmasq_d="${FTLCONF_misc_etc_dnsmasq_d:-true}"

# Arbitrary extra FTLCONF_* variables
while IFS=$'\t' read -r name value; do
    [[ -z "$name" ]] && continue
    if [[ "$name" =~ ^FTLCONF_[A-Za-z0-9_]+$ ]]; then
        export "$name=$value"
        log "Extra setting: ${name}"
    else
        log "Ignoring invalid variable name: ${name}"
    fi
done < <(jq -r '(.env_vars // [])[] | [.name, .value] | @tsv' "$OPTIONS")

log "Starting Pi-hole..."
exec start.sh
