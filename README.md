# Nextcloud with FFmpeg

Extends the official `nextcloud` image adding **ffmpeg** + **ghostscript** for
video and PDF preview generation. Required for `OC\Preview\Movie` provider.

## Build

```bash
docker build --build-arg NC_VERSION=32.0 -t local/nextcloud:32-ffmpeg .
```

## Use in CasaOS docker-compose

```yaml
services:
  nextcloud:
    image: local/nextcloud:32-ffmpeg
    # ...rest unchanged
```

## Enable video previews in Nextcloud

`config/config.php`:
```php
'enabledPreviewProviders' => [
    'OC\Preview\Movie',
    'OC\Preview\PNG',
    'OC\Preview\JPEG',
    // ...
],
```

Then pre-generate previews for existing files:
```bash
docker exec -u www-data nextcloud php occ preview:generate-all
```

## Why this repo

Each `docker compose pull && up -d` of the official `nextcloud` image
**erases** any manually installed packages. This Dockerfile makes ffmpeg
persistent across upgrades.

## Author

GiaNetMedia (funkman733)
