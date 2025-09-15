FROM ubuntu:22.04

ARG OPENVSCODE_VERSION=openvscode-server-v1.101.2
ARG OPENVSCODE_ARCH=linux-x64

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends wget ca-certificates tar \
    && rm -rf /var/lib/apt/lists/*

RUN wget https://github.com/gitpod-io/openvscode-server/releases/download/${OPENVSCODE_VERSION}/${OPENVSCODE_VERSION}-${OPENVSCODE_ARCH}.tar.gz -O /tmp/openvscode-server.tar.gz \
    && tar -xzf /tmp/openvscode-server.tar.gz -C /opt \
    && rm /tmp/openvscode-server.tar.gz \
    && mv /opt/${OPENVSCODE_VERSION}-${OPENVSCODE_ARCH} /opt/openvscode-server \
    && chown -R 1000:1000 /opt/openvscode-server

# Expose default port
EXPOSE 3000

# Run as uid:gid 1000 to match chown above
USER 1000:1000

ENV OPENVSCODE_SERVER_ROOT=/opt/openvscode-server

CMD ["/opt/openvscode-server/bin/openvscode-server", "--host", "0.0.0.0", "--port", "3000", "--without-connection-token"]

