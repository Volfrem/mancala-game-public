FROM elixir:1.18-otp-27
WORKDIR /app
ENV DOCKER=true
RUN mix local.hex --force && mix local.rebar --force
COPY mix.exs mix.lock ./
RUN mix deps.get && mix deps.compile
COPY . .
RUN mix assets.setup && mix assets.build && mix compile --warnings-as-errors
EXPOSE 4000 4001
CMD ["mix", "phx.server"]
