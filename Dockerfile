# Static Astro build served by unprivileged nginx on :8080.
# Bases are pinned by version and digest so Dependabot proposes (and CI tests)
# bumps. Node is the current LTS line. Since nginx 1.31.7 the nginx image is
# published as nginx/nginx-unprivileged; the old nginxinc/ name no longer gets
# updates. See https://github.com/nginxinc/docker-nginx-unprivileged#readme
FROM node:26-alpine@sha256:454d0b047f8c94058fee4e5c4c05c6ff84eb61989321c334cbb6f343f295a9eb AS build
WORKDIR /site
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY . .
RUN npm run build

FROM nginx/nginx-unprivileged:1.31.10-alpine@sha256:0b6e0a5899ea3f5f9cb08ffa346501ffce05bc2e7b88f45e1289386667eaaf97
COPY nginx/default.conf /etc/nginx/conf.d/default.conf
COPY --from=build /site/dist/ /usr/share/nginx/html/
EXPOSE 8080
