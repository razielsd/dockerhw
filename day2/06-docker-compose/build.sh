#!/bin/bash

start_timer() {
    START_TIME=$(date +%s.%N)
}

stop_timer() {
    local END_TIME=$(date +%s.%N)
    local DIFF=$(echo "$END_TIME - $START_TIME" | bc)
    echo "Total: $DIFF sec"
}

docker system prune --all -f
docker image prune --all -f

set -e

BUILDER_NAME="mybuilder"

if ! docker buildx inspect "$BUILDER_NAME" &>/dev/null; then
    echo "Make builder $BUILDER_NAME..."
    docker buildx create --name "$BUILDER_NAME" --driver docker-container --use
fi

docker buildx use "$BUILDER_NAME"

start_timer

docker compose --env-file .env build --parallel

stop_timer