FROM postgres:16-alpine

LABEL maintainer="Mahnoor Zaffar"
LABEL description="PostgreSQL 16 for ContainerOps AI"

ENV POSTGRES_DB=${POSTGRES_DB:-containerops}
ENV POSTGRES_USER=${POSTGRES_USER:-containerops}
ENV POSTGRES_PASSWORD=${POSTGRES_PASSWORD:-changeme}

# The base image ships gosu, a Go binary whose bundled standard library has known
# vulnerabilities. su-exec takes the same arguments and is the Alpine equivalent.
RUN apk upgrade --no-cache \
    && apk add --no-cache su-exec \
    && rm /usr/local/bin/gosu \
    && ln -s /sbin/su-exec /usr/bin/gosu

COPY init/ /docker-entrypoint-initdb.d/

HEALTHCHECK --interval=10s --timeout=5s --start-period=30s --retries=3 \
    CMD pg_isready -U ${POSTGRES_USER} -d ${POSTGRES_DB}
