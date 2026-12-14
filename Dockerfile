FROM elixir:1.18-otp-27 AS builder-base
WORKDIR /app
RUN mix local.hex --force && mix local.rebar --force
COPY mix.exs mix.lock ./

FROM builder-base AS development
ENV DOCKER=true
RUN mix deps.get && mix deps.compile
COPY . .
RUN mix assets.setup && mix assets.build && mix compile --warnings-as-errors
EXPOSE 4000 4001
CMD ["mix", "phx.server"]

FROM builder-base AS release-builder
ENV MIX_ENV=prod
RUN mix deps.get --only prod
COPY config/ config/
RUN mix deps.compile
COPY assets/ assets/
COPY lib/ lib/
COPY priv/ priv/
RUN mix assets.setup && mix compile --warnings-as-errors && mix assets.deploy && mix release

FROM ubuntu:24.04 AS runtime
RUN apt-get update \
    && apt-get upgrade -y \
    && apt-get install -y --no-install-recommends ca-certificates libncurses6 libssl3t64 libstdc++6 zlib1g \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY --from=release-builder /app/_build/prod/rel/mancala/ ./
ENV PHX_SERVER=true LANG=C.UTF-8
USER 65534:65534
EXPOSE 4000
CMD ["/app/bin/mancala", "start"]
