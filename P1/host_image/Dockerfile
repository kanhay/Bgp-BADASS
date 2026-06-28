# This Dockerfile builds a lightweight Linux host container for networking labs
# inside GNS3. It is designed to act as a client/host end-node.

# 1. Use the official, ultra-lightweight Alpine Linux image as the base
FROM alpine:latest

# 2. Update the Alpine package manager (apk) and install essential networking tools:
#    - iproute2: Provides the modern 'ip' utility suite (ip addr, ip link, ip route)
#    - busybox: Provides basic utilities (ping, traceroute, telnet, netstat)
RUN apk update && apk add --no-cache \
    iproute2 \
    busybox 

# 3. Keep the container running
CMD ["/bin/sh"]
