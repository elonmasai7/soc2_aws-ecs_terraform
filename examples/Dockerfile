# Reference Dockerfile that satisfies the task's hardening (non-root, read-only root FS, port 8080).
# Replace the build/run stages for your language; keep the principles.
FROM node:22-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev
COPY . .

FROM node:22-alpine
ENV NODE_ENV=production
WORKDIR /app
COPY --from=build --chown=node:node /app /app
USER node                # non-root: required by the SOC 2 hardening baseline
EXPOSE 8080
# The root filesystem is READ-ONLY at runtime. Write only to /tmp (add a tmpfs/volume if needed).
CMD ["node", "server.js"]
