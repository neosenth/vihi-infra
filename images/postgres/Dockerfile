FROM ghcr.io/cloudnative-pg/postgresql:17-bookworm

USER root

RUN set -eux; \
  apt-get update; \
  apt-get install -y --no-install-recommends ca-certificates curl gnupg; \
  curl -fsSL https://packagecloud.io/timescale/timescaledb/gpgkey | gpg --dearmor -o /usr/share/keyrings/timescaledb.gpg; \
  echo "deb [signed-by=/usr/share/keyrings/timescaledb.gpg] https://packagecloud.io/timescale/timescaledb/debian/ bookworm main" > /etc/apt/sources.list.d/timescaledb.list; \
  apt-get update; \
  apt-get install -y --no-install-recommends \
    postgresql-17-pgvector \
    postgresql-17-postgis-3 \
    postgresql-17-postgis-3-scripts \
    timescaledb-2-postgresql-17; \
  rm -rf /var/lib/apt/lists/* /tmp/*

USER 26
