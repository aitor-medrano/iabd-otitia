-- Se ejecuta solo la primera vez, cuando el volumen de MySQL está vacío.
-- Las tablas de cada sesión están en la carpeta sql/ y se crean en clase.
CREATE DATABASE IF NOT EXISTS otitia
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

-- WordPress (perfil full)
CREATE DATABASE IF NOT EXISTS wordpress
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE USER IF NOT EXISTS 'wordpress'@'%' IDENTIFIED BY 'wordpress';
GRANT ALL PRIVILEGES ON wordpress.* TO 'wordpress'@'%';
