# iabd-otitia · Laboratorio OT·IT·IA

Laboratorio de telemetría industrial con Docker: sensores simulados, un bus MQTT, bases de datos de series temporales, reglas y alarmas, cuadros de mando y un modelo de lenguaje que interpreta los datos. Está pensado para ejecutarse **en tu ordenador**.

Es la base de los seis retos del [proyecto OT·IT·IA](https://aitor-medrano.github.io/iabd/otitia/proyecto.html). La arquitectura, las convenciones y los problemas frecuentes están en [los apuntes del stack](https://aitor-medrano.github.io/iabd/otitia/stack-otitia.html).

## Puesta en marcha

Necesitas Docker Desktop (Windows y macOS) o Docker Engine con Compose (Linux), y al menos 8 GB de RAM.

```bash
git clone https://github.com/aitor-medrano/iabd-otitia.git
cd iabd-otitia
cp .env.example .env
docker compose --profile v2 up -d
docker compose ps
```

> **Windows**: clona el repositorio dentro de WSL (por ejemplo, en `~/proyectos`), nunca en `/mnt/c/...`.

En la sesión 1 basta con Node-RED y Mosquitto, que se descargan mucho antes: `docker compose up -d nodered`.

| Servicio | Dirección | Credenciales de `.env.example` |
| --- | --- | --- |
| Node-RED | <http://localhost:1880> | Sin contraseña |
| n8n | <http://localhost:5678> | Creas la cuenta al entrar |
| Grafana | <http://localhost:3000> | `admin` / `otitia` |
| InfluxDB 2 | <http://localhost:8086> | `admin` / `otitia2027` |
| InfluxDB 3 Core | `localhost:8181` (sin interfaz web) | `INFLUXDB3_TOKEN` |
| MySQL | `localhost:3306` | `root` / `root` |
| MQTT | `localhost:1883` | `otitia` / `otitia` |
| WordPress | <http://localhost:8080> | Se instala al entrar |

Entre contenedores se usa el nombre del servicio, no `localhost`: `mosquitto:1883`, `mysql:3306`, `influxdb:8086`, `influxdb3:8181`.

## Perfiles

| Perfil | Qué arranca |
| --- | --- |
| `lite` | Mosquitto, Node-RED, MySQL, n8n y Grafana |
| `v2` | `lite` + InfluxDB 2 y Telegraf. **El habitual en clase** |
| `v3` | `lite` + InfluxDB 3 Core y su Telegraf |
| `full` | Todo, incluido WordPress |

Se pueden combinar: `docker compose --profile v2 --profile v3 up -d`.

## Qué se prepara en cada sesión

El laboratorio arranca sin tablas ni flujos: se crean a medida que se necesitan.

| Sesión | Preparación |
| --- | --- |
| 2 | Tablas `lecturas` y `bronce_mqtt`: `sql/02-tablas.sql` |
| 3 | Un *token* de solo escritura para Telegraf, en `INFLUX_TOKEN` |
| 4 | Tabla `alarmas`: `sql/04-alarmas.sql` |
| 5 | Usuario de Grafana: `sql/05-grafana.sql`. Un *token* de solo lectura, en `GRAFANA_INFLUX_TOKEN` |
| 6 | Tabla `informes`: `sql/06-informes.sql` |

Cada script se ejecuta como `root`, y se puede repetir sin perder datos:

```bash
docker exec -it otitia-mysql sh -c 'mysql -u root -p < /sql/02-tablas.sql'
```

Tras cambiar el `.env` hay que recrear los contenedores: `docker compose --profile v2 up -d`.

## Estructura

```
docker-compose.yml     El laboratorio
.env.example           Variables y credenciales (se copia a .env)
mosquitto/             Configuración del broker
telegraf/              Ingesta: de MQTT a InfluxDB 2 y a InfluxDB 3
mysql/init/            Bases de datos que se crean en el primer arranque
sql/                   Tablas y usuarios de cada sesión
nodered/flows/         Vuestros flujos de Node-RED exportados
n8n/workflows/         Vuestros workflows de n8n exportados
influxdb/              Vuestras consultas y tareas de Flux
grafana/provisioning/  Orígenes de datos ya configurados
grafana/dashboards/    Vuestros cuadros de mando exportados (se cargan solos)
incidentes.sh          Escenario de incidentes del reto 4
bitacora.md            Plantilla de la bitácora del equipo
```

## Comandos habituales

```bash
docker compose logs -f telegraf        # logs de un servicio
docker compose restart telegraf        # reiniciarlo, tras cambiar su configuración
docker compose --profile v2 stop       # parar sin borrar nada
docker compose --profile full down     # eliminar los contenedores (los datos se conservan)
```

`docker compose --profile full down -v` borra también **todos los datos, flujos, *workflows* y cuadros de mando**. Exporta antes tu trabajo al repositorio.

## Para los equipos

1. Una persona del equipo pulsa ***Use this template* → *Create a new repository*** en GitHub, crea el repositorio público del equipo e invita al resto.
2. Cada persona clona **el repositorio del equipo**, no este.
3. Sustituid este `README.md` por el vuestro: otro equipo tiene que poder arrancar vuestro sistema siguiéndolo.
4. No subáis nunca el `.env`.

## Seguridad

Las contraseñas de este repositorio son públicas y los puertos quedan abiertos en tu máquina. Es un laboratorio: no lo instales tal cual en un servidor accesible desde Internet.
