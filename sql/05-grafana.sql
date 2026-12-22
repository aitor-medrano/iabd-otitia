-- Usuario de Grafana, de solo lectura (ejecutar como root).
-- Necesita las tablas de 02-tablas.sql y 04-alarmas.sql.
CREATE USER IF NOT EXISTS 'grafana'@'%' IDENTIFIED BY 'grafana';
GRANT SELECT ON otitia.alarmas     TO 'grafana'@'%';
GRANT SELECT ON otitia.bronce_mqtt TO 'grafana'@'%';
