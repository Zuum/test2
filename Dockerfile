# syntax=docker/dockerfile:1

# --- deps: install all dependencies for build ---
FROM node:22-bookworm-slim AS deps
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci

# --- build: compile Nest app ---
FROM deps AS build
WORKDIR /app
COPY . .
RUN npm run build
# Belt-and-suspenders: ensure native job simulator exists under dist/ for prod
RUN mkdir -p dist/jobs/native \
  && cp -f src/jobs/native/native-job-runner.js dist/jobs/native/

# --- runtime: production node_modules + dist only ---
FROM node:22-bookworm-slim AS runner
WORKDIR /app
ENV NODE_ENV=production
ENV PORT=44444

COPY package.json package-lock.json ./
RUN npm ci --omit=dev

COPY --from=build /app/dist ./dist

RUN groupadd --gid 1001 nodejs \
  && useradd --uid 1001 --gid nodejs --shell /bin/false --create-home nodejs \
  && chown -R nodejs:nodejs /app
USER nodejs

EXPOSE 44444

# Listen on all interfaces by default (Nest does); map host port when running docker
CMD ["node", "dist/main.js"]
