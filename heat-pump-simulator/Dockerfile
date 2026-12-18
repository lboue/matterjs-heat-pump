# Builds the simulator from its GitHub repository: the app folder alone is the build context.
ARG NODE_IMAGE=node:22-bookworm-slim

FROM ${NODE_IMAGE} AS build
ARG REPOSITORY=https://github.com/lboue/matterjs-heat-pump.git
ARG REF=main
RUN apt-get update \
    && apt-get install -y --no-install-recommends git ca-certificates \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /src
RUN git clone --depth 1 --branch "${REF}" "${REPOSITORY}" . \
    && npm ci \
    && npm run build \
    && npm prune --omit=dev

FROM ${NODE_IMAGE}
ENV NODE_ENV=production
WORKDIR /app
COPY --from=build /src/package.json ./
COPY --from=build /src/node_modules ./node_modules
COPY --from=build /src/dist ./dist
COPY --from=build /src/public ./public
COPY run.sh /run.sh
RUN chmod a+x /run.sh
CMD ["/run.sh"]
