#!/bin/sh
# ==============================================================================
# Host 3 Configuration
# ==============================================================================
# Name: host_wil-3
# Topology Role: Client Host 3
# Connectivity: Connected to Leaf 3 (routeur_wil-4) via interface eth0
#
# This host operates entirely inside the Layer 2 bridged overlay (30.1.1.0/24).
# Packets leaving eth0 will be encapsulated into VXLAN packets by Leaf 3.
# ==============================================================================

# 1. Assign the client-facing IP address 30.1.1.3/24 to interface eth0.
ip addr add 30.1.1.3/24 dev eth0

# 2. Enable/Bring up the interface eth0.
ip link set dev eth0 up

echo "Host 3 Configured successfully (30.1.1.3/24 on eth0)"