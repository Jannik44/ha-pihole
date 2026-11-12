ARG BUILD_FROM=pihole/pihole:2026.11.0
# hadolint ignore=DL3006
FROM ${BUILD_FROM}

COPY run.sh /usr/local/bin/ha-run.sh
RUN chmod a+x /usr/local/bin/ha-run.sh

ENTRYPOINT ["/usr/local/bin/ha-run.sh"]
