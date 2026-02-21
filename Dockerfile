# Build stage
FROM swift:6.0-noble AS build
WORKDIR /build

# Copy package files first for better caching
COPY Package.swift Package.resolved ./
RUN swift package resolve

# Copy source and build
COPY . .
RUN swift build -c release --static-swift-stdlib

# Run stage
FROM ubuntu:noble
WORKDIR /app

# Install required runtime dependencies
RUN apt-get update && apt-get install -y \
    libcurl4 \
    libxml2 \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY --from=build /build/.build/release/App /app/App

# Copy any resources (like Public/ or Resources/)
COPY --from=build /build/Public ./Public

COPY entrypoint.sh /app/entrypoint.sh
RUN chmod +x /app/entrypoint.sh

ENV ENVIRONMENT=production
EXPOSE 8080

ENTRYPOINT ["/app/entrypoint.sh"]
