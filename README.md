# iabd-otitia · Laboratorio OT·IT·IA

Laboratorio de telemetría industrial con Docker: sensores simulados, un bus MQTT, bases de datos de series temporales, reglas y alarmas, cuadros de mando y un modelo de lenguaje que interpreta los datos. Está pensado para ejecutarse **en tu ordenador**.

Es la base de los seis retos del [proyecto OT·IT·IA](https://aitor-medrano.github.io/iabd/otitia/proyecto.html). La arquitectura, las convenciones y los problemas frecuentes están en [los apuntes del stack](https://aitor-medrano.github.io/iabd/otitia/stack-otitia.html).

## Puesta en marcha

Necesitas Docker Desktop (Windows y macOS) o Docker Engine con Compose (Linux), y al menos 8 GB de RAM.

```bash
git clone https://github.com/aitor-medrano/iabd-otitia.git
cd iabd-otitia
cp .env.example .env
docker compose up -d nodered
docker compose ps
```

Con esto arrancan Node-RED y Mosquitto, lo que hace falta en el reto 1. En los siguientes se usa el perfil que corresponda.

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

Cada perfil arranca los servicios que necesita un reto: `docker compose --profile lite up -d`.

| Perfil | Qué arranca | Reto |
| --- | --- | --- |
| `lite` | Mosquitto, Node-RED y MySQL | 2 |
| `v2` | `lite` + InfluxDB 2 y su Telegraf | 3 |
| `v3` | `lite` + InfluxDB 3 Core y su Telegraf | 3 (ampliación) |
| `n8n` | `lite` + InfluxDB 2 y n8n, sin Telegraf | 4 |
| `grafana` | `v2` + n8n y Grafana | 5 y 6 |
| `full` | Todo, incluidos InfluxDB 3 Core y WordPress | — |

Cambiar de perfil no para lo que ya estaba en marcha. Al pasar de `v2` a `n8n` hay que parar Telegraf: `docker compose stop telegraf`.

Se pueden combinar: `docker compose --profile v2 --profile v3 up -d`.

## Qué se prepara en cada sesión

El laboratorio arranca sin tablas ni flujos: se crean a medida que se necesitan.

| Sesión | Preparación |
| --- | --- |
| 2 | Tablas `lecturas` y `bronce_mqtt`: `sql/02-tablas.sql` |
| 3 | Un *token* de solo escritura para Telegraf, en `INFLUX_TOKEN` |
| 4 | Tabla `alarmas`: `sql/04-alarmas.sql` |
| 5 | Usuario de Grafana: `sql/05-grafana.sql`. Un *token* de solo lectura, en `GRAFANA_INFLUX_TOKEN`. La historia de las colmenas: `historico.sh` |
| 6 | Tabla `informes`: `sql/06-informes.sql`. El *workflow* empezado del informe: `n8n/workflows/06-informe-base.json` |

Cada script se ejecuta como `root`, y se puede repetir sin perder datos:

```bash
docker exec -it otitia-mysql sh -c 'mysql -u root -p < /sql/02-tablas.sql'
```

Tras cambiar el `.env` hay que recrear los contenedores: `docker compose --profile v2 up -d`, con el perfil que estés usando.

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
historico.sh           Cuatro semanas de lecturas para el reto 5
bitacora.md            Plantilla de la bitácora del equipo
ficha-diseno.md        Plantilla de la ficha de diseño del reto 1
```

## Comandos habituales

```bash
docker compose logs -f telegraf        # logs de un servicio
docker compose restart telegraf        # reiniciarlo, tras cambiar su configuración
docker compose --profile full stop     # parar sin borrar nada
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
