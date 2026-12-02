# Registro de prompts — Práctica 4 (RomM)

| Nº | Prompt (resumido) | Qué hizo el agente | Qué corregí yo |
|----|-------------------|--------------------|----------------|
| 1 | «Explícame qué hay en el proyecto y qué hace falta para desplegarlo.» | Resumió el proyecto RomM, los ficheros que lo componen y los pasos de despliegue; se inventó una carpeta `tests/`. | Le indiqué que `tests/` no existe y lo comprobé con `ls`. |
| 2 | «Para empezar, crea `docker-compose.yml` y `.env.example` con: MariaDB 11, RomM latest, secretos desde `.env`, healthcheck, sin publicar 3306, `depends_on: service_healthy`, montajes/volúmenes y sin `version`.» | Creó ambos archivos con esos requisitos y mostró el resultado para revisión. | Aprobé el resultado: «está perfecto, procede a crearlo»; sin correcciones. |
| 3 | «Responde: servidor web y versión, procesos y usuario de `romm-app`, dónde está Redis, puertos internos/publicados, base y tamaño de la imagen, cómo resuelve la BD, montajes, 401 en `/api/roms` y dónde se emula.» | Respondió las 9 preguntas y explicó cada punto. | Pedí comandos para verificarlo manualmente y una revisión de incoherencias. |
| 4 | «Provoca el fallo de puerto ocupado: `docker run -d --name ocupa -p 8095:80 nginx:alpine` y levanta RomM; pásale solo el error al agente.» | Diagnosticó `port is already allocated`; indicó `docker rm -f ocupa`; detectó que `romm-app` había quedado sin red y aplicó `--force-recreate`; verificó `200` y `/api/heartbeat`. | Me indicó que no había asignado nombre; comprobé que el contenedor se llama `ocupa` (ID `1b329dd8601f`). |
