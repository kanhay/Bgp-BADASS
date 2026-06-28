#!/bin/sh
# ==============================================================================
# Host 2 Configuration
# ==============================================================================
# Name: host_wil-2
# Topology Role: Client Host 2
# Connectivity: Connected to Leaf 2 (routeur_wil-3) via interface eth0
#
# This host operates entirely inside the Layer 2 bridged overlay (30.1.1.0/24).
# Packets leaving eth0 will be encapsulated into VXLAN packets by Leaf 2.
# ==============================================================================

# 1. Assign the client-facing IP address 30.1.1.2/24 to interface eth0.
ip addr add 30.1.1.2/24 dev eth0

# 2. Enable/Bring up the interface eth0.
ip link set dev eth0 up

echo "Host 2 Configured successfully (30.1.1.2/24 on eth0)"