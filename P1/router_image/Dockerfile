# This Dockerfile configures the FRRouting software suite container to act
# as an IP/EVPN router in our GNS3 lab.

# 1. Use the official FRRouting (FRR) engine image as our base
FROM frrouting/frr:latest

# 2. Enable routing protocols required for our topology.
#    By default, FRR installs all daemons but disables them in /etc/frr/daemons.
#    We use 'sed' (stream editor) to search and replace 'daemon=no' with 'daemon=yes'.
#    - bgpd: Border Gateway Protocol
#    - ospfd: Open Shortest Path First
#    - isisd: Intermediate System to Intermediate System
RUN sed -i 's/bgpd=no/bgpd=yes/g' /etc/frr/daemons && \
    sed -i 's/ospfd=no/ospfd=yes/g' /etc/frr/daemons && \
    sed -i 's/isisd=no/isisd=yes/g' /etc/frr/daemons

# 3. Base image entrypoint:
#    The official FRRouting image defines an entrypoint script that automatically
#    starts the FRR service launcher (watchfrr) and keeps the container running.

