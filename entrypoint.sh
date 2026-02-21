#!/bin/bash
set -e

# Run migrations
./App migrate --yes

# Start the server
exec ./App serve --env production --hostname 0.0.0.0 --port 8080
