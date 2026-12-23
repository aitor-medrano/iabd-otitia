#!/bin/sh
# Cuatro semanas de lecturas de las dos colmenas para el reto 5.
# En clase solo hay unas horas de datos: sin historia no se ve ninguna tendencia.
# Uso, desde la carpeta del repositorio y con InfluxDB en marcha:
#   docker cp historico.sh otitia-influxdb:/tmp/
#   docker exec otitia-influxdb sh /tmp/historico.sh 40 37
# Los dos argumentos son los pesos (kg) de la colmena de madera y de la de madérica
# con los que empieza vuestro simulador: la historia termina en ellos.
# Se puede repetir: los puntos iguales se sobrescriben.

MADERA=${1:-40}
MADERICA=${2:-37}
PASO=300                                       # una lectura cada 5 minutos
FIN=$(( $(date +%s) / 3600 * 3600 - 3600 ))    # termina hace una hora, en punto
DIAS=28

awk -v fin="$FIN" -v dias="$DIAS" -v paso="$PASO" -v p1="$MADERA" -v p2="$MADERICA" '
function ruido(s) { return (rand() + rand() + rand() - 1.5) * 2 * s }
function linea(col, mag, v, bat, t) {
  printf "sensores,zona=bocairent,dispositivo=%s,magnitud=%s valor=%.2f,bateria=%.1f %d\n", col, mag, v, bat, t
}
BEGIN {
  srand(7); pi = atan2(0, -1); ini = fin - dias * 86400
  col[1] = "madera";   amp[1] = 0.40; gana[1] = 0.10; final[1] = p1
  col[2] = "maderica"; amp[2] = 0.25; gana[2] = 0.14; final[2] = p2
  for (t = ini; t <= fin; t += paso) {
    hora = (t % 86400) / 3600 + 1              # hora de invierno en Bocairent
    d = (t - ini) / 86400                      # dias desde el principio
    for (c = 1; c <= 2; c++) {
      bat = 100 - 0.4 * d
      temp = 34.7 + amp[c] * cos(2 * pi * (hora - 16) / 24) + ruido(0.05)
      # Tres tardes de calor en la colmena de madera
      if (c == 1 && d > 18 && d < 21 && hora > 12 && hora < 20) temp += 2.2 * sin(pi * (hora - 12) / 8)
      linea(col[c], "temperatura_nucleo", temp, bat, t)
      # El sensor de peso de la de madera estuvo 6 horas sin enviar
      if (c == 1 && d > 23 && d < 23.25) continue
      peso = final[c] - gana[c] * (dias - d) - 0.35 * cos(2 * pi * (hora - 7) / 24) + ruido(0.02)
      linea(col[c], "peso", peso, bat, t)
    }
  }
}' > /tmp/historico.lp

influx write -o otitia -b telemetria -p s -f /tmp/historico.lp && echo "$(wc -l < /tmp/historico.lp) lecturas escritas en telemetria"
rm -f /tmp/historico.lp
