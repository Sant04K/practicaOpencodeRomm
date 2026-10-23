# Registro de prompts — Práctica 3 (opencode UT3)

Prompts recibidos por el agente **en modo Build** (2026-10-23):

| Nº | Prompt (resumido) | Qué hizo el agente | Qué corregí yo |
|----|-------------------|---------------------|----------------|
| 1 | «adelante» (09:10) — aprobación en Build de la creación del Dockerfile pedido en plan | Creó `Dockerfile` (base `python:3.12-slim`, dependencias instaladas antes de copiar el código, usuario sin privilegios `notas` uid 10001, `EXPOSE 8000`, `HEALTHCHECK` contra `/salud`, arranque con gunicorn, `CMD` en JSON) y `.dockerignore`; tras revisarlo con `git diff`, sin correcciones | — |
| 2 | «adelante» (09:22) — aprobación en Build de la creación del docker-compose.yml pedido en plan | Creó `docker-compose.yml` con `web` (build desde el Dockerfile, publicando 8000) y `cache` (redis:7-alpine con volumen `notas-data`, healthcheck `redis-cli ping` y **sin** puertos publicados), `depends_on` con `condition: service_healthy` y variables de entorno solo en el compose | — |
| 3 | «Toca la puesta en marcha; docker compose up -d --build / docker compose ps / curl -s localhost:8000/salud / docker compose restart / docker compose down -v ahora deberias poder» (09:34) | Al ejecutar la secuencia, el primer `up` falló con `permission denied ... /var/run/docker.sock`; diagnosticó que el usuario no pertenecía al grupo `docker` (socket `root:docker`) y explicó las dos vías de solución | Ejecuté yo en mi terminal `sudo usermod -aG docker alumnotd` y avisé con «ya este continua» |
| 4 | «ya este continua» (09:38) | Ejecutó la secuencia completa con éxito usando `sg docker` (la sesión activa aún no tenía el grupo): `up -d --build` (imagen `pruebas-opencode-web` 191MB; `cache` healthy y `web` arrancado), `ps` (ambos Up, puerto 8000 publicado), `curl localhost:8000/salud` → `{"estado":"ok","notas":0}` con HTTP 200, `restart` (vuelve a responder OK) y `down -v` (contenedores, volumen `notas-data` y red eliminados; `ps -a` vacío) | — |
