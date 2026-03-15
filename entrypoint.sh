#!/bin/sh
set -e

COMPOSE_FILE="${1:-docker-compose.yml}"
METADATA_FILE="${2:-meta.json}"
OUTPUT_FILE="${3:-tags.env}"

# Validate inputs
if [ ! -f "$COMPOSE_FILE" ]; then
  echo "Error: compose file '$COMPOSE_FILE' not found" >&2
  exit 1
fi

if [ ! -f "$METADATA_FILE" ]; then
  echo "Error: metadata file '$METADATA_FILE' not found" >&2
  exit 1
fi

# Clear output file
> "$OUTPUT_FILE"

# Extract service-name:VAR_NAME pairs where image contains ${...}
mappings=$(yq e '.services | to_entries | .[] | select(.value.image | test("\\$\\{.+\\}")) | .key + ":" + (.value.image | sub(".*\\$\\{([^}]+)\\}.*", "${1}"))' "$COMPOSE_FILE")

found=0
skipped=0

for entry in $mappings; do
  SERVICE_NAME=$(echo "$entry" | cut -d: -f1)
  VAR_NAME=$(echo "$entry" | cut -d: -f2)

  IMAGE_NAME=$(jq -r --arg svc "$SERVICE_NAME" '.[$svc]["image.name"] // empty' "$METADATA_FILE")
  IMAGE_DIGEST=$(jq -r --arg svc "$SERVICE_NAME" '.[$svc]["containerimage.digest"] // empty' "$METADATA_FILE")

  if [ -n "$IMAGE_NAME" ] && [ -n "$IMAGE_DIGEST" ]; then
    echo "${VAR_NAME}=${IMAGE_NAME}@${IMAGE_DIGEST}" >> "$OUTPUT_FILE"
    echo "  mapped: ${SERVICE_NAME} -> \$${VAR_NAME}" >&2
    found=$((found + 1))
  else
    echo "  skip:   ${SERVICE_NAME} (not found in metadata)" >&2
    skipped=$((skipped + 1))
  fi
done

echo "---" >&2
echo "Done: ${found} mapped, ${skipped} skipped -> ${OUTPUT_FILE}" >&2
