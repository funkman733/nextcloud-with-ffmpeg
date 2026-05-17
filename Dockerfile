# Nextcloud with ffmpeg + ghostscript for video and PDF preview generation
# Build: docker build --build-arg NC_VERSION=32.0 -t local/nextcloud:32-ffmpeg .

ARG NC_VERSION=32.0
FROM nextcloud:${NC_VERSION}

RUN apt-get update && \
    apt-get install -y --no-install-recommends ffmpeg ghostscript && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*
