FROM node:24.2.0-bookworm AS build

RUN apt-get update \
  && apt-get install -y --no-install-recommends libsecret-1-dev python3 make g++ \
  && rm -rf /var/lib/apt/lists/*
RUN corepack enable

WORKDIR /app
COPY . .
RUN pnpm install --frozen-lockfile && pnpm build

FROM node:24.2.0-bookworm-slim

WORKDIR /app
COPY --from=build /app /app

ENV PLAYWRIGHT_BROWSERS_PATH=/ms-playwright
RUN apt-get update \
  && apt-get install -y --no-install-recommends libsecret-1-0 \
  && node packages/core/node_modules/playwright/cli.js install --with-deps chromium \
  && rm -rf /var/lib/apt/lists/*

ENV HOST=0.0.0.0 \
    PORT=4143
EXPOSE 4143

CMD ["sh", "-c", "node packages/proxy/bin/m365-proxy.mjs \"$PORT\""]
