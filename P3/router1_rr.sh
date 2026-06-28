#!/bin/sh
# ==============================================================================
# Route Reflector (RR) Configuration Script
# ==============================================================================
# Device: routeur_wil-1 (FRRouting Container)
# Role: BGP Route Reflector & OSPF Underlay Backbone Node
#
# Connectivity:
#   - eth0: Connects to Leaf 1 (routeur_wil-2) - network 10.1.1.0/30
#   - eth1: Connects to Leaf 2 (routeur_wil-3) - network 10.1.1.4/30
#   - eth2: Connects to Leaf 3 (routeur_wil-4) - network 10.1.1.8/30
#
# Purpose:
#   This router serves as the central hub of our underlay (OSPF) and control plane 
#   overlay (BGP EVPN). As a Route Reflector, it reflects EVPN routes between 
#   leaves, removing the need for a complex full-mesh peer configuration.
# ==============================================================================

# We pipe the configuration directly into vtysh (VTY Shell)
vtysh <<EOF
configure terminal

! ------------------------------------------------------------------------------
! 1. LOOPBACK INTERFACE CONFIGURATION
! ------------------------------------------------------------------------------
! The Loopback address is a virtual interface that is always up. 
! It is used as the OSPF Router-ID and the BGP session update source.
interface lo
 ip address 1.1.1.1/32
exit

! ------------------------------------------------------------------------------
! 2. PHYSICAL INTERFACE CONFIGURATION (UNDERLAY)
! ------------------------------------------------------------------------------
! Assign IP addresses to physical links connecting to the three Leaf routers.
! We use point-to-point /30 subnets.

! Link to Leaf 1 (routeur_wil-2)
interface eth0
 ip address 10.1.1.1/30
exit

! Link to Leaf 2 (routeur_wil-3)
interface eth1
 ip address 10.1.1.5/30
exit

! Link to Leaf 3 (routeur_wil-4)
interface eth2
 ip address 10.1.1.9/30
exit

! ------------------------------------------------------------------------------
! 3. UNDERLAY ROUTING: OSPF CONFIGURATION
! ------------------------------------------------------------------------------
! OSPF is our Interior Gateway Protocol (IGP). Its only job is to provide
! IP connectivity between all Loopback addresses (1.1.1.x) of the routers.
router ospf
 ! Advertise Loopback in Area 0
 network 1.1.1.1/32 area 0
 ! Advertise link to Leaf 1
 network 10.1.1.0/30 area 0
 ! Advertise link to Leaf 2
 network 10.1.1.4/30 area 0
 ! Advertise link to Leaf 3
 network 10.1.1.8/30 area 0
exit

! ------------------------------------------------------------------------------
! 4. OVERLAY ROUTING: BGP EVPN & ROUTE REFLECTOR
! ------------------------------------------------------------------------------
! BGP Autonomous System (AS) number is 1. We establish IBGP peerings.
router bgp 1
 ! Define Leaf 1 as a BGP neighbor
 neighbor 1.1.1.2 remote-as 1
 neighbor 1.1.1.2 update-source lo

 ! Define Leaf 2 as a BGP neighbor
 neighbor 1.1.1.3 remote-as 1
 neighbor 1.1.1.3 update-source lo

 ! Define Leaf 3 as a BGP neighbor
 neighbor 1.1.1.4 remote-as 1
 neighbor 1.1.1.4 update-source lo

 ! Configure the L2VPN EVPN Address Family
 address-family l2vpn evpn
  ! Enable Leaf 1 and configure this router as its Route Reflector client
  neighbor 1.1.1.2 activate
  neighbor 1.1.1.2 route-reflector-client

  ! Enable Leaf 2 and configure this router as its Route Reflector client
  neighbor 1.1.1.3 activate
  neighbor 1.1.1.3 route-reflector-client

  ! Enable Leaf 3 and configure this router as its Route Reflector client
  neighbor 1.1.1.4 activate
  neighbor 1.1.1.4 route-reflector-client
 exit-address-family
exit

EOF

echo "Route Reflector Configured successfully"