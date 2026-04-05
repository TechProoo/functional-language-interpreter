FROM ghcr.io/laude-institute/t-bench/ubuntu-24-04:latest

RUN apt-get update && apt-get install -y curl git ca-certificates python3-pytest && rm -rf /var/lib/apt/lists/*

# Install elan from pre-downloaded binary
ENV ELAN_HOME=/root/.elan
ENV PATH="${ELAN_HOME}/bin:${PATH}"
COPY elan-x86_64-unknown-linux-gnu.tar.gz /tmp/elan.tar.gz
RUN mkdir -p /tmp/elan && cd /tmp/elan && \
    tar xzf /tmp/elan.tar.gz && \
    ./elan-init -y --no-modify-path --default-toolchain none && \
    rm -rf /tmp/elan /tmp/elan.tar.gz

WORKDIR /app

# Copy project config first to cache toolchain install
COPY lean-toolchain lakefile.lean ./
RUN elan install $(cat lean-toolchain)

# Copy source files
COPY Main.lean ./
COPY MiniFunc/ ./MiniFunc/

# Pre-build (bugs are logic-only, so this compiles successfully)
RUN lake build
