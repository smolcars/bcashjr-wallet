FROM node:24-bookworm AS node
FROM rust:1.84-bookworm AS build
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s /usr/local/lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm && ln -s /usr/local/lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx
WORKDIR /src
ARG REV=32948a8e135234dedb4a087d6bd4a01c1b2cd972
RUN git init && git fetch --depth=1 https://github.com/Retropex/mempool "$REV" && git checkout --detach FETCH_HEAD
WORKDIR /src/backend
RUN npm ci && npm run build
FROM node:24-bookworm-slim
WORKDIR /backend
COPY --from=build /src/backend/dist ./dist
COPY --from=build /src/backend/node_modules ./node_modules
COPY --from=build /src/backend/rust-gbt ./rust-gbt
COPY mempool-start.cjs /backend/start.cjs
CMD ["node", "start.cjs"]
