#!/bin/sh
# ==============================================================================
# Host 1 Configuration
# ==============================================================================
# Name: host_wil-1
# Topology Role: Client Host 1
# Connectivity: Connected to Leaf 1 (routeur_wil-2) via interface eth1
#
# This host operates entirely inside the Layer 2 bridged overlay (30.1.1.0/24).
# Packets leaving eth1 will be encapsulated into VXLAN packets by Leaf 1.
# ==============================================================================

# 1. Assign the client-facing IP address 30.1.1.1/24 to interface eth1.
ip addr add 30.1.1.1/24 dev eth1

# 2. Enable/Bring up the interface eth1.
ip link set dev eth1 up

echo "Host 1 Configured successfully (30.1.1.1/24 on eth1)"