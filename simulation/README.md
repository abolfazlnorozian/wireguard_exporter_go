# WireGuard 5-Node Mesh Simulation

A Docker Compose setup that creates 5 Ubuntu 24.04 nodes connected via WireGuard in a full mesh topology, with the exporter running on each node.

## Quick Start

```bash
# Generate configs and start
./setup.sh

# Or manually:
bash scripts/generate-configs.sh
docker compose up -d
```

## Access

| Service | URL |
|---------|-----|
| Grafana Dashboard | http://localhost:3001 |
| Prometheus | http://localhost:9091 |
| Node 1 Metrics | http://localhost:9586/metrics |
| Node 2 Metrics | http://localhost:9587/metrics |
| Node 3 Metrics | http://localhost:9588/metrics |
| Node 4 Metrics | http://localhost:9589/metrics |
| Node 5 Metrics | http://localhost:9590/metrics |

Grafana has anonymous access enabled (no login required).

## Commands

```bash
# View logs
docker compose logs -f

# Shell into a node
docker exec -it wg-node1 bash

# Check WireGuard status
docker exec wg-node1 wg show

# Test VPN connectivity
docker exec wg-node1 ping 10.10.0.3

# Stop
docker compose down
```

## Network

- VPN subnet: `10.10.0.0/24`
- Each node gets IP `10.10.0.X` where X is the node number (1-5)
- All nodes are connected in a full mesh (each node peers with all others)
