FROM haskell:9.10.3 AS builder
RUN apt-get update \
 && apt-get install -y --no-install-recommends curl \
 && curl -sSL https://get.haskellstack.org/ | sh -s - -f \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /src
COPY stack.yaml stack.yaml.lock package.yaml ./
RUN stack --system-ghc --no-install-ghc build --only-dependencies
COPY . .
RUN stack --system-ghc --no-install-ghc build --copy-bins --local-bin-path /out

FROM debian:bookworm-slim AS runtime
RUN apt-get update \
 && apt-get install -y --no-install-recommends libgmp10 libnuma1 ca-certificates \
 && rm -rf /var/lib/apt/lists/*
COPY --from=builder /out/skybarge-exe /usr/local/bin/skybarge-exe
EXPOSE 9000
ENTRYPOINT ["/usr/local/bin/skybarge-exe"]
