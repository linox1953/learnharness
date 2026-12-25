FROM node:26-bookworm-slim AS build

WORKDIR /app
ENV NEXT_TELEMETRY_DISABLED=1 \
    NODE_OPTIONS=--max-old-space-size=8192

RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 make g++ git ca-certificates pkg-config \
    && rm -rf /var/lib/apt/lists/*

COPY . .

RUN npm ci \
 && npm run plugins:setup \
 && npm run build

FROM node:26-bookworm-slim AS runtime

WORKDIR /app
ENV NODE_ENV=production \
    NEXT_TELEMETRY_DISABLED=1 \
    LH_DATA_DIR=/data \
    LH_AUTH_FILE=/auth/auth.json \
    PORT=3000 \
    HOSTNAME=0.0.0.0

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl tini \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /data /auth \
    && chown -R node:node /data /auth

COPY --chown=node:node --from=build /app /app

USER node
EXPOSE 3000
VOLUME ["/data", "/auth"]

HEALTHCHECK --interval=30s --timeout=5s --start-period=120s \
  CMD curl -fsS http://127.0.0.1:3000/ >/dev/null || exit 1

ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["npm", "start", "--", "-H", "0.0.0.0", "-p", "3000"]
