# Use an official Node runtime as the base image
FROM node:24-slim AS base
WORKDIR /usr/src/app

# Build stage
FROM base AS build
ENV HUSKY=0
COPY package*.json ./
RUN --mount=type=cache,target=/root/.npm npm ci

COPY tsconfig.json ./
COPY vite.config.ts ./
COPY eslint.config.js ./
COPY index.html ./
COPY resources ./resources
COPY proprietary ./proprietary
COPY src ./src

ARG GIT_COMMIT=unknown
ENV GIT_COMMIT="$GIT_COMMIT"
RUN npm run build-prod

# Final image
FROM base
RUN apt-get update && apt-get install -y \
    nginx curl jq wget supervisor apache2-utils \
    && rm -rf /var/lib/apt/lists/*

RUN curl -L https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64.deb > cloudflared.deb \
    && dpkg -i cloudflared.deb \
    && rm cloudflared.deb

RUN sed -i 's/worker_connections [0-9]*/worker_connections 8192/' /etc/nginx/nginx.conf
RUN mkdir -p /etc/cloudflared && chown -R node:node /etc/cloudflared && chmod -R 755 /etc/cloudflared
RUN mkdir -p /var/log/supervisor
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf
COPY nginx.conf /etc/nginx/conf.d/default.conf
RUN rm -f /etc/nginx/sites-enabled/default

COPY startup.sh /usr/local/bin/startup.sh
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
COPY render-start.sh /usr/local/bin/render-start.sh
COPY render-nginx.conf /usr/local/share/apex-render-nginx.conf
RUN chmod +x /usr/local/bin/startup.sh /usr/local/bin/entrypoint.sh /usr/local/bin/render-start.sh

# Keep tsx available: the server entry point is executed directly from TypeScript.
COPY --from=build /usr/src/app/node_modules ./node_modules
COPY package*.json ./
COPY --from=build /usr/src/app/static ./static
COPY resources ./resources
RUN rm -rf ./resources/maps
COPY tsconfig.json ./
COPY src ./src

ARG GIT_COMMIT=unknown
RUN echo "$GIT_COMMIT" > static/commit.txt

ENV GIT_COMMIT="$GIT_COMMIT"
ENV CF_CONFIG_PATH=/etc/cloudflared/config.yml
ENV CF_CREDS_PATH=/etc/cloudflared/creds.json

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
