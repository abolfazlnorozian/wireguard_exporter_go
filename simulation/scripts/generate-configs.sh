#!/bin/bash
# Generate WireGuard configurations for 5-node mesh topology
set -e

CONFIG_DIR="$(dirname "$0")/../configs"
mkdir -p "$CONFIG_DIR"

echo "🔑 Generating WireGuard keys for 5 nodes..."

# Generate keys for each node
for i in 1 2 3 4 5; do
    wg genkey | tee "$CONFIG_DIR/node${i}.key" | wg pubkey > "$CONFIG_DIR/node${i}.pub"
    echo "  Node $i: $(cat $CONFIG_DIR/node${i}.pub)"
done

echo ""
echo "📝 Generating WireGuard configurations..."

# IP scheme: 10.10.0.X/24 where X is node number
# Each node listens on port 51820
# Docker network: 172.20.0.X

for i in 1 2 3 4 5; do
    PRIVATE_KEY=$(cat "$CONFIG_DIR/node${i}.key")
    
    cat > "$CONFIG_DIR/wg0-node${i}.conf" << EOF
# WireGuard configuration for Node ${i}
# VPN IP: 10.10.0.${i}/24

[Interface]
PrivateKey = ${PRIVATE_KEY}
Address = 10.10.0.${i}/24
ListenPort = 51820

EOF

    # Add peers (all other nodes)
    for j in 1 2 3 4 5; do
        if [ $i -ne $j ]; then
            PEER_PUBKEY=$(cat "$CONFIG_DIR/node${j}.pub")
            cat >> "$CONFIG_DIR/wg0-node${i}.conf" << EOF
# Peer: Node ${j}
[Peer]
PublicKey = ${PEER_PUBKEY}
AllowedIPs = 10.10.0.${j}/32
Endpoint = node${j}:51820
PersistentKeepalive = 25

EOF
        fi
    done
    
    echo "  ✅ Created wg0-node${i}.conf"
done

echo ""
echo "📋 Generated peer aliases for exporter:"
echo ""

# Generate aliases string for docker-compose
ALIASES=""
for i in 1 2 3 4 5; do
    PUBKEY=$(cat "$CONFIG_DIR/node${i}.pub")
    if [ -n "$ALIASES" ]; then
        ALIASES="${ALIASES},"
    fi
    ALIASES="${ALIASES}${PUBKEY}:node${i}"
done
echo "PEER_ALIASES=\"${ALIASES}\""
echo ""
echo "✅ All configurations generated in $CONFIG_DIR"
