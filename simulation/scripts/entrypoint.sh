#!/bin/bash
set -e

echo "🚀 Starting node: ${NODE_NAME}"

# Load WireGuard kernel module (may already be loaded by host)
modprobe wireguard 2>/dev/null || true

# Wait for WireGuard config to be available
while [ ! -f /etc/wireguard/wg0.conf ]; do
    echo "⏳ Waiting for WireGuard config..."
    sleep 1
done

echo "📡 Bringing up WireGuard interface..."
wg-quick up wg0

echo "✅ WireGuard interface is up:"
wg show

echo "🌐 Network configuration:"
ip addr show wg0

# Start the exporter in background
echo "📊 Starting WireGuard Exporter..."
/opt/exporter/wireguard_exporter \
    -listen-address ":9586" \
    -metrics-path "/metrics" \
    -interval "10s" \
    -verbose &

EXPORTER_PID=$!

# Function to handle shutdown
shutdown() {
    echo "🛑 Shutting down..."
    kill $EXPORTER_PID 2>/dev/null || true
    wg-quick down wg0 2>/dev/null || true
    exit 0
}

trap shutdown SIGTERM SIGINT

# Keep container running and show periodic status
while true; do
    sleep 30
    echo "📡 [${NODE_NAME}] WireGuard status:"
    wg show wg0 | head -20
done
