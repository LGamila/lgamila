FROM node:22.23.4-bookworm-slim@sha256:5ec23b7c622b00547753bc6ffd78085dd868a68aeb41c8e0a1418f033e13d96d AS build

WORKDIR /app

# Node runs pnpm, Bun compiles the backend.
COPY --from=oven/bun:1.5.0@sha256:01967713f1169462f5d7a800801b3371a1061262bb44b9425a9049cee5d8eed8 /usr/local/bin/bun /usr/local/bin/bun
RUN npm install -g corepack
RUN corepack enable

# Copy package manager files
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
COPY .npmrc .npmrc

# Copy all package.json files
COPY apps/backend/package.json ./apps/backend/
COPY packages/shared/package.json ./packages/shared/
COPY packages/logging/package.json ./packages/logging/
COPY packages/typescript-config/package.json ./packages/typescript-config/

RUN pnpm install --frozen-lockfile --ignore-scripts

COPY apps/backend ./apps/backend
COPY packages/shared ./packages/shared
COPY packages/logging ./packages/logging
COPY packages/typescript-config ./packages/typescript-config

RUN pnpm --filter @lgamila/backend run compile

FROM gcr.io/distroless/base-debian12:nonroot@sha256:7f0c72cd138b442ae0deeb69c08b1acf5525439ba251a49ad93c320a061567e5 AS production

COPY --from=build /app/apps/backend/dist/lgamila /app/lgamila

# Set production environment
ENV NODE_ENV=production
ENV PORT=3000

# Expose port
EXPOSE 3000

# Start the API server, pass "worker" to run the queue workers instead
ENTRYPOINT ["/app/lgamila"]
CMD ["web"]
