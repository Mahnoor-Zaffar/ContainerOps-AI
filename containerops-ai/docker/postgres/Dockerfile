FROM postgres:16-alpine

LABEL maintainer="Mahnoor Zaffar"
LABEL description="PostgreSQL 16 for ContainerOps AI"

ENV POSTGRES_DB=${POSTGRES_DB:-containerops}
ENV POSTGRES_USER=${POSTGRES_USER:-containerops}
ENV POSTGRES_PASSWORD=${POSTGRES_PASSWORD:-changeme}

COPY init/ /docker-entrypoint-initdb.d/

HEALTHCHECK --interval=10s --timeout=5s --start-period=30s --retries=3 \
    CMD pg_isready -U ${POSTGRES_USER} -d ${POSTGRES_DB}
