ARG NC_VERSION=33.0.3
FROM nextcloud:${NC_VERSION}

# ffmpeg + ghostscript for video/PDF preview generation
RUN apt-get update && \
    apt-get install -y --no-install-recommends ffmpeg ghostscript && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# HSTS header (active only when served over HTTPS by reverse proxy)
# printf + single-quote preserva le doppie virgolette nel valore (echo le perde -> Apache crash)
RUN printf '%s\n' 'Header always set Strict-Transport-Security "max-age=15552000; includeSubDomains"' > /etc/apache2/conf-available/hsts.conf && \
    a2enmod headers && \
    a2enconf hsts
