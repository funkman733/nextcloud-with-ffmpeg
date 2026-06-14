# Nextcloud with FFmpeg

Estende l'immagine ufficiale `nextcloud` aggiungendo **ffmpeg** + **ghostscript**
per la generazione di anteprime video e PDF (richiesto dal provider `OC\Preview\Movie`),
più l'header **HSTS** per Apache.

Ad ogni `docker compose pull && up -d` dell'immagine ufficiale, i pacchetti installati
a mano vengono **persi**. Questo Dockerfile li rende persistenti tra gli aggiornamenti.

## Build

```bash
docker build --build-arg NC_VERSION=33.0.3 -t local/nextcloud:33.0.3-ffmpeg .
```

## Uso in docker-compose (CasaOS)

```yaml
services:
  nextcloud:
    image: local/nextcloud:33.0.3-ffmpeg
    # ...resto invariato
```

## Script idempotente (consigliato)

`apply-ffmpeg-image.sh` automatizza tutto il flusso dopo un aggiornamento di Nextcloud:
rileva la versione corrente, builda l'immagine custom, aggiorna il compose, ricrea il
container, disabilita la maintenance mode e verifica ffmpeg/ghostscript.

```bash
# Rileva la versione automaticamente
sudo ./apply-ffmpeg-image.sh

# Oppure forza una versione
sudo ./apply-ffmpeg-image.sh 33.0.3
```

Si assume:
- compose in `/DATA/.casaos/apps/nextcloud/docker-compose.yml`
- Dockerfile in `/DATA/.casaos/apps/nextcloud/build/Dockerfile`
- container chiamato `nextcloud`, esposto su `localhost:10081`

## Abilitare anteprime video in Nextcloud

In `config/config.php`:
```php
'enabledPreviewProviders' => [
    'OC\Preview\Movie',
    'OC\Preview\PNG',
    'OC\Preview\JPEG',
    // ...
],
```

Per pre-generare le anteprime dei file già esistenti:
```bash
docker exec -u www-data nextcloud php occ preview:generate-all
```

## Nota importante sul Dockerfile

La riga HSTS **deve** usare `printf` con virgolette singole esterne:
```dockerfile
RUN printf '%s\n' 'Header always set Strict-Transport-Security "max-age=15552000; includeSubDomains"' > /etc/apache2/conf-available/hsts.conf
```
Con `echo` le doppie virgolette del valore vengono perse → Apache va in crash loop
(`Unknown parameter: includeSubDomains`).

## Autore

GiaNetMedia (funkman733)
