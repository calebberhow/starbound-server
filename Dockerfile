FROM ubuntu:24.04

# Fixes apt-get warnings
ARG DEBIAN_FRONTEND=noninteractive

# Install dependencies
RUN apt-get update
RUN apt-get install -y --no-install-recommends \
    software-properties-common \
    lib32gcc-s1 \
    libvorbisfile3 \
    wget \
    ca-certificates \
    gosu \
    && rm -rf /var/lib/apt/lists/*

# Install SteamCMD
RUN mkdir -p /steamcmd/starbound/linux
WORKDIR /steamcmd
RUN wget https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz \
    && tar -zxvf steamcmd_linux.tar.gz \
    && rm ./steamcmd_linux.tar.gz
WORKDIR /

# Add the steamcmd installation script
ADD install.txt /app/install.txt

# Copy the startup script
ADD start.sh /app/start.sh
RUN sed -i 's/\r$//' /app/start.sh && chmod +x /app/start.sh

# Run as a non-root user by default
ENV PGID=1000
ENV PUID=1000

# Expose necessary ports
EXPOSE 21025/tcp

# Define directories to take ownership of
ENV CHOWN_DIRS="/app,/steamcmd"

# Expose the volumes
VOLUME [ "/app/.steam", "/steamcmd/starbound" ]

# Start the server
CMD [ "bash", "/app/start.sh"]
