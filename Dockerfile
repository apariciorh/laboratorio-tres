# ==========================================
# BASE: Node.js y pnpm
# ==========================================
FROM node:26-bookworm-slim AS base

WORKDIR /app

RUN npm install --global pnpm@10.34.10


# ==========================================
# ETAPA 1: Dependencias y compilacion
# ==========================================
FROM base AS build

COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./

RUN pnpm install --frozen-lockfile

COPY nest-cli.json tsconfig.json tsconfig.build.json ./
COPY src ./src

RUN pnpm run build


# ==========================================
# ETAPA 2: Solo dependencias de produccion
# ==========================================
FROM base AS prod-deps

COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./

RUN pnpm install --prod --frozen-lockfile


# ==========================================
# ETAPA 3: Imagen final
# ==========================================
FROM node:26-bookworm-slim AS runtime

ENV NODE_ENV=production

WORKDIR /app

COPY --from=prod-deps --chown=node:node /app/node_modules ./node_modules
COPY --from=build --chown=node:node /app/dist ./dist
COPY --chown=node:node package.json ./package.json

USER node

EXPOSE 3000

CMD ["node", "dist/main"]
