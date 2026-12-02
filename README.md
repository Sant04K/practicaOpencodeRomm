# RomM en Docker — Proyecto terminado

Despliegue de [RomM](https://github.com/rommapp/romm) (gestor y reproductor de ROMs autoalojado) con Docker Compose, MariaDB y almacenamiento persistente.

Repositorio: <https://github.com/Sant04K/practicaOpencodeRomm>

## Estado

- Verificado el 2026-12-02: `romm-mariadb` healthy y `romm-app` sirviendo en `http://localhost:8095/`.
- `GET /` responde `200`; `GET /api/heartbeat` y `GET /api/config` responden `200`.
- Versión de RomM observada: `5.4.1`.
- El primer arranque tarda unos 27–30 s porque RomM ejecuta las migraciones de la base de datos. Si se abre el navegador antes, la página no carga todavía.

## Requisitos

- Docker Engine con Docker Compose v2.
- Puerto `8095` libre en el host.
- Los dos juegos homebrew incluidos en `romm-docker/library/roms/nes/`.

## Puesta en marcha

Todo se ejecuta desde `romm-docker/`:

```bash
cd romm-docker
cp .env.example .env
```

Edita `.env` y define una contraseña real para `DB_PASSWORD`:

```dotenv
DB_PASSWORD=una-contraseña-larga-y-única
ROMM_PORT=8095
```

No cambies `DB_PASSWORD` después del primer arranque: MariaDB solo aplica esa contraseña al inicializar el volumen. Si el volumen ya existe y la cambias, RomM fallará con `Access denied for user 'romm-user'...`.

Levanta la stack:

```bash
docker compose config -q
docker compose up -d
```

Espera a que RomM termine de migrar antes de abrir el navegador:

```bash
until [ "$(curl -s -o /dev/null -w '%{http_code}' http://localhost:8095/)" = "200" ]; do
  sleep 2
done
echo "RomM listo en http://localhost:8095/"
```

Abre <http://localhost:8095/>. En una instalación nueva, la primera visita muestra el asistente para crear el usuario administrador.

## Servicios y puertos

| Servicio | Contenedor | Imagen | Puerto publicado |
|---|---|---|---|
| `db` | `romm-mariadb` | `mariadb:11` | Solo interno `3306`, no publicado |
| `romm` | `romm-app` | `rommapp/romm:latest` | `8095:8080` |

RomM incluye Valkey/Redis embebido en `/redis-data` y lo escucha en el puerto interno `6379`; no se publica.

## Variables de entorno

| Variable | Uso |
|---|---|
| `DB_PASSWORD` | Contraseña de `root` y de `romm-user` en MariaDB. RomM usa la misma en `DB_PASSWD`. |
| `ROMM_PORT` | Puerto del host que se publica hacia el `8080` interno de RomM. Por defecto `8095`. |

`.env` contiene secretos y está ignorado por Git. Solo se versiona `.env.example` con valores de ejemplo.

## Persistencia

| Origen | Destino en el contenedor | Contenido |
|---|---|---|
| Volumen `mysql_data` | `/var/lib/mysql` | Base de datos MariaDB |
| Volumen `romm_resources` | `/romm/resources` | Recursos internos de RomM |
| Volumen `romm_redis_data` | `/redis-data` | Datos de Valkey/Redis embebido |
| `./library` | `/romm/library` | ROMs |
| `./assets` | `/romm/assets` | Guardados, estados, capturas y datos de usuario |

`assets/` está ignorado por Git porque contiene datos personales y puede crecer mucho.

## Estructura del repositorio

```text
.
├── AGENTS.md
├── README.md
├── docs/
│   └── prompts.md
├── opencode.json
└── romm-docker/
    ├── docker-compose.yml
    ├── .env.example
    ├── LEEME.txt
    ├── LICENCIAS-ROMS.txt
    ├── library/
    │   └── roms/
    │       └── nes/
    │           ├── Concentration Room.nes
    │           └── Thwaite.nes
    ├── assets/              # ignorado por Git
    └── sin-revisar/         # despliegue roto, solo para auditoría
```

## Operación

```bash
cd romm-docker

docker compose ps                 # estado de los servicios
docker compose logs -f romm       # logs en vivo; Ctrl+C para salir
docker compose restart romm       # reiniciar solo RomM
docker compose down               # parar sin borrar datos
```

Nunca ejecutes `docker compose down -v`: elimina `mysql_data`, `romm_resources` y `romm_redis_data`, y se pierden la base de datos, los recursos y las sesiones.

## ROMs y licencias

Solo se incluyen dos juegos homebrew de NES, ambos con GNU GPL v3 o posterior:

- `Concentration Room.nes` — Damian Yerrick (tepples), versión 0.02a.
- `Thwaite.nes` — Damian Yerrick (tepples), versión 0.04. Aviso: contiene explosiones con parpadeo.

La autoría, licencias y enlaces al código están en `romm-docker/LICENCIAS-ROMS.txt`. No se añaden ROMs comerciales.

## Auditoría de `sin-revisar/`

`romm-docker/sin-revisar/` es el despliegue roto que entregó otro compañero. Se auditó sin modificarlo y no se usa para el despliegue real.

Fallos encontrados:

1. `DB_HOST=localhost` dentro del contenedor de RomM: no puede resolver el servicio de MariaDB. Debe ser `DB_HOST=db`.
2. Contraseñas distintas: RomM usa `DB_PASSWD=romm2026` y MariaDB define `MARIADB_PASSWORD=Romm2026`. Provoca `Access denied`.
3. Secretos en texto plano dentro del compose versionado, incluida la contraseña de `root`. Deben ir en `.env` y `.env.example`.
4. Las ROMs están sueltas en `./juegos` montado como `/romm/library`. RomM espera `roms/{plataforma}/{juego}`; por eso el escaneo no encuentra juegos. La versión correcta usa `./library`, con `library/roms/nes/`.
5. Sin volúmenes con nombre para MariaDB, recursos ni Redis: al recrear o hacer `down`/`up` se puede perder el estado y quedan volúmenes anónimos.
6. Publica `3306:3306` (base de datos expuesta) y `5000:5000` (puerto que RomM no necesita). Solo debe publicarse `8095:8080`.
7. `depends_on` sin `condition: service_healthy` y sin healthcheck en MariaDB: RomM puede arrancar antes de que la base esté lista.
8. Usa `mariadb:latest` sin fijar versión y mantiene `version: "3.8"`, obsoleto en Compose v2.

Puntos que no son fallo:

- `HASHEOUS_API_ENABLED=true` no rompe nada por sí solo: Hasheous tiene una URL pública por defecto.
- `ROMM_HOST` no existe en esta imagen; no debe usarse como variable de configuración.

El `LEEME.txt` de `sin-revisar/` sugiere `docker compose down -v`. No se ejecutó: para parar ese stack se usa `docker compose down` sin `-v`.

## Incidencias de la práctica

### Puerto 8095 ocupado

Error observado:

```text
Bind for 0.0.0.0:8095 failed: port is already allocated
```

Lo ocupaba el contenedor `ocupa` (`nginx:alpine`, ID `1b329dd8601f...`) con `0.0.0.0:8095->80/tcp`. Se identificó con `docker ps`, se eliminó el contenedor que estorbaba y se recreó RomM:

```bash
docker rm -f ocupa
docker compose up -d --force-recreate romm
```

Verificación: `GET /` y `GET /api/heartbeat` devolvieron `200`.

### Contraseña de MariaDB cambiada tras inicializar el volumen

Error observado:

```text
Access denied for user 'romm-user'@'172.19.0.3' (using password: YES)
```

MariaDB solo usa `MARIADB_PASSWORD`/`MARIADB_ROOT_PASSWORD` al crear el volumen por primera vez. Cambiar `DB_PASSWORD` en `.env` después no cambia la contraseña real. La solución es mantener la contraseña original del volumen o cambiarla también dentro de MariaDB; no se debe borrar el volumen para arreglarlo.

### Arranque lento

RomM tarda unos 27–30 s en migrar la base antes de que nginx sirva la web. Durante ese tiempo el puerto `8095` puede aceptar la conexión pero la aplicación aún no responde. Usa el bucle de espera de la sección «Puesta en marcha» o abre la URL pasados unos segundos.

### Aviso de `ROMM_AUTH_SECRET_KEY`

RomM muestra:

```text
ROMM_AUTH_SECRET_KEY not set, generating a random secret key!
```

No impide cargar la web, pero al reiniciar se genera una clave nueva y se invalidan las sesiones. El `docker-compose.yml` de esta práctica no se modifica, por lo que el aviso permanece.

## Verificación rápida

```bash
cd romm-docker

docker compose config -q
docker compose ps
curl -I http://localhost:8095/
curl -s http://localhost:8095/api/heartbeat
docker compose logs --tail=50 romm
```

Resultado esperado:

- `config -q` sin salida y con código `0`.
- `romm-mariadb` en estado `healthy`.
- `romm-app` arriba y publicando `0.0.0.0:8095->8080/tcp`.
- `GET /` devuelve `HTTP/1.1 200 OK`.
- `/api/heartbeat` devuelve JSON con `VERSION` y `SHOW_SETUP_WIZARD`.
- `/api/roms`, `/api/platforms` y `/api/users/me` devuelven `401` sin sesión, que es lo esperado.

## Seguridad

- No versionar `.env` ni capturas/guardados de `assets/`.
- No publicar el puerto `3306` de MariaDB.
- Usar una contraseña larga y única para `DB_PASSWORD`.
- No ejecutar `docker compose down -v` salvo que se quiera destruir todos los datos.
- No subir `romm-docker.zip`: contiene el `.env` real con la contraseña.

## Registro de prompts

El registro de la Práctica 4 está en [`docs/prompts.md`](docs/prompts.md).
