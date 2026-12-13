# syntax=docker/dockerfile:1

ARG NODE_VERSION=24

FROM docker.io/library/node:${NODE_VERSION}-slim AS base

RUN npm install -g npm@12

RUN printf "ignore-scripts=true\n" > /usr/local/etc/npmrc

FROM base AS dependencies
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci

FROM dependencies AS dev
WORKDIR /app
COPY . .
EXPOSE 8080
CMD ["npx", "@11ty/eleventy", "--serve", "--incremental"]

FROM dependencies AS editor
ARG NVIM_VERSION=0.12.6

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        curl ca-certificates git ripgrep \
    && rm -rf /var/lib/apt/lists/* \
    && curl -fsSL -o /tmp/nvim.tar.gz \
        "https://github.com/neovim/neovim/releases/download/v${NVIM_VERSION}/nvim-linux-x86_64.tar.gz" \
    && rm -rf /opt/nvim-linux-x86_64 \
    && tar -C /opt -xzf /tmp/nvim.tar.gz \
    && rm /tmp/nvim.tar.gz

ENV PATH="/opt/nvim-linux-x86_64/bin:${PATH}"

WORKDIR /app
CMD ["sleep", "infinity"]

