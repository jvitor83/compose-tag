#!/bin/sh
set -e

cd "$(dirname "$0")"

docker run --rm -v "$PWD":/workspace compose-tag docker-compose.yml meta.json tags.env

echo ""
echo "Output:"
cat tags.env
