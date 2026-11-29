#!/bin/bash

qtd_load_palace=$1

cd docker/002-interservice-communication/

echo "Starting project build with Docker Compose..."

docker compose -f ./compose.yaml up -d --build --scale order=qtd_load_palace