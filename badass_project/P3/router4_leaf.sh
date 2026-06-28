#!/bin/sh
# ==============================================================================
# Leaf 3 Router Configuration Script
# ==============================================================================
# Device: routeur_wil-4 (FRRouting Container)
# Role: VXLAN Tunnel Endpoint (VTEP) / Leaf 3 Switch
#
# Connectivity:
#   - eth2: Connects to Route Reflector (routeur_wil-1) - network 10.1.1.8/30
#   - eth0: Connects to Host 3 (host_wil-3) - bridged to overlay
#
# Purpose:
#   This Leaf router runs OSPF for underlay reachability, peers with the Route Reflector
#   via BGP EVPN to learn host MAC/IP locations, and performs VXLAN encapsulation
#   and decapsulation for Host 3 traffic.
# ==============================================================================

# Pipe FRRouting configuration into vtysh
vtysh <<EOF
configure terminal

! ------------------------------------------------------------------------------
! 1. LOOPBACK INTERFACE CONFIGURATION
! ------------------------------------------------------------------------------
! Used as the VTEP IP, OSPF Router-ID, and BGP session endpoint.
interface lo
 ip address 1.1.1.4/32
exit

! ------------------------------------------------------------------------------
! 2. PHYSICAL INTERFACE CONFIGURATION (UNDERLAY)
! ------------------------------------------------------------------------------
! Connects to Route Reflector (10.1.1.9)
interface eth2
 ip address 10.1.1.10/30
exit

! ------------------------------------------------------------------------------
! 3. UNDERLAY ROUTING: OSPF CONFIGURATION
! ------------------------------------------------------------------------------
! Establish basic IP reachability to the Route Reflector loopback.
router ospf
 network 1.1.1.4/32 area 0
 network 10.1.1.8/30 area 0
exit

! ------------------------------------------------------------------------------
! 4. OVERLAY ROUTING: BGP EVPN CLIENT CONFIGURATION
! ------------------------------------------------------------------------------
! Connect to the Route Reflector (1.1.1.1)
router bgp 1
 neighbor 1.1.1.1 remote-as 1
 neighbor 1.1.1.1 update-source lo

 ! Configure the L2VPN EVPN Address Family to exchange MAC/IP routes
 address-family l2vpn evpn
  neighbor 1.1.1.1 activate
  ! Automatically advertise all locally configured VNIs (e.g. VNI 10) to BGP peers
  advertise-all-vni
 exit-address-family
exit

EOF

# ------------------------------------------------------------------------------
# 5. LINUX KERNEL OVERLAY INTEGRATION (BRIDGE & VXLAN)
# ------------------------------------------------------------------------------

# Create local Software Bridge (br0)
# This bridges local host traffic from eth0 with encapsulated VXLAN traffic.
ip link add name br0 type bridge
ip link set dev br0 up

# Bind host-facing interface (eth0) to the bridge
ip link set dev eth0 master br0
ip link set dev eth0 up

# Create the VXLAN virtual interface (vxlan10)
# - id 10: VNI (Virtual Network Identifier) matches our EVPN segment.
# - dev eth2: Output device for underlay encapsulation (eth2 leads to RR/network core).
# - dstport 4789: IANA standard VXLAN UDP port.
# NOTE: We do not configure a static remote or multicast group here!
# FRR's BGP EVPN control plane dynamically populates the bridge forwarding database (FDB)
# based on EVPN routes received from BGP.
ip link add name vxlan10 type vxlan id 10 dev eth2 dstport 4789
ip link set dev vxlan10 up

# Bind the tunnel interface to the bridge
ip link set dev vxlan10 master br0

echo "Leaf 3 Configured successfully"