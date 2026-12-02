# AGENTS.md

## Reglas
- Responder siempre en español.
- Nunca ejecutar `docker compose down -v` ni borrar volúmenes; `docker compose down` sin `-v` es seguro.
- Nunca leer ni mostrar `.env`: escribir secretos directamente al archivo, sin imprimirlos.
- No modificar `romm-docker/library/` ni `romm-docker/sin-revisar/`: solo leerlos/auditarlos.
- Verificar cada cambio con un comando; para compose usar `docker compose config -q`.
- No usar `rm` ni `sudo`; no compartir sesiones (`share: disabled` en `opencode.json`).
- Solo editar `docker-compose.yml`, `.env.example`, `AGENTS.md`, `README.md`, `docs/` y `opencode.json`; el resto está bloqueado por permisos en `opencode.json`.

## Estructura
- Ejercicio, no app: sin manifests, tests, lint, typecheck ni CI. Se trabaja en `romm-docker/`, no en la raíz.
- `library/roms/nes/` es la librería real; `sin-revisar/` es una copia rota solo para la auditoría (ver ambos `LEEME.txt`).

## Despliegue
- Faltan `romm-docker/docker-compose.yml` y `romm-docker/.env`. Usar contenedores `romm-app`/`romm-mariadb` y puertos `8095:8080` y `5000:5000`.
- Compose: `DB_HOST=romm-mariadb` (nombre de servicio, nunca `localhost`), `DB_PASSWD` = `MARIADB_PASSWORD`, healthcheck con `depends_on.condition: service_healthy`, volúmenes `mysql_data`, `romm_resources`, `romm_redis_data` (la imagen full lleva Valkey embebido en `/redis-data`) y binds `./library`, `./assets`, `./config`.
- Comprobar con `docker compose config -q`, `docker compose up -d`, `docker ps` y `docker compose logs romm`; alta de admin en `http://localhost:8095`.

## Auditoría
- `sin-revisar/docker-compose.yml` está roto a propósito (DB en localhost, passwords distintas, sin persistencia, ROMs sueltos en `./juegos`): documentar fallos, no corregirlos ni copiarlos.
- El `LEEME.txt` de `sin-revisar/` sugiere `docker compose down -v`; no ejecutar esa orden: parar con `down` sin `-v` y levantar cada stack con `up -d`.

## ROMs
- Solo los dos homebrew NES GPLv3 de `LICENCIAS-ROMS.txt`; no añadir ROMs comerciales.
