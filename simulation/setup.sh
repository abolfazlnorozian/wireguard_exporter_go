#!/bin/bash
# Setup and run the 5-node WireGuard mesh simulation
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

echo "╔════════════════════════════════════════════════════════════╗"
echo "║   WireGuard 5-Node Mesh Simulation Setup                   ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

# Create configs directory
mkdir -p configs

# Check if configs already exist
if [ -f "configs/wg0-node1.conf" ]; then
    echo "⚠️  WireGuard configs already exist."
    read -p "   Regenerate? (y/N): " -n 1 -r
    echo ""
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "   Using existing configs."
    else
        rm -rf configs/*
        bash scripts/generate-configs.sh
    fi
else
    echo "🔑 Generating WireGuard keys and configurations..."
    bash scripts/generate-configs.sh
fi

echo ""
echo "🐳 Building Docker images..."
echo ""

# Build the exporter image first
echo "   Building exporter image..."
docker build -t wireguard_exporter:latest -f ../Dockerfile ..

# Build the simulation node image
echo "   Building simulation node image..."
docker compose build

echo ""
echo "🚀 Starting the mesh network..."
docker compose up -d

echo ""
echo "⏳ Waiting for nodes to initialize..."
sleep 10

echo ""
echo "╔════════════════════════════════════════════════════════════╗"
echo "║   🎉 Simulation is running!                                ║"
echo "╠════════════════════════════════════════════════════════════╣"
echo "║                                                            ║"
echo "║   WireGuard Nodes:                                         ║"
echo "║     Node 1: http://localhost:9586/metrics                  ║"
echo "║     Node 2: http://localhost:9587/metrics                  ║"
echo "║     Node 3: http://localhost:9588/metrics                  ║"
echo "║     Node 4: http://localhost:9589/metrics                  ║"
echo "║     Node 5: http://localhost:9590/metrics                  ║"
echo "║                                                            ║"
echo "║   Prometheus: http://localhost:9091                        ║"
echo "║                                                            ║"
echo "║   Commands:                                                ║"
echo "║     View logs:     docker compose logs -f                  ║"
echo "║     Stop:          docker compose down                     ║"
echo "║     Node shell:    docker exec -it wg-node1 bash           ║"
echo "║     WG status:     docker exec wg-node1 wg show            ║"
echo "║                                                            ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

# Show container status
echo "📊 Container status:"
docker compose ps
