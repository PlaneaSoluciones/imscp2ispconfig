-- Genera una línea de scripts/migrar-bd.sh por cada base de datos de un dominio activo.
-- Sustituir <servidor> y <bd_destino> (la BD creada en ISPConfig, p. ej. c12nombre) antes de ejecutarla.
USE imscp;

SELECT d.domain_name,
       sd.sqld_name,
       CONCAT('./scripts/migrar-bd.sh ', sd.sqld_name, ' <servidor> <bd_destino>') AS comando
FROM domain AS d
INNER JOIN sql_database AS sd ON sd.domain_id = d.domain_id
WHERE d.domain_status = 'ok'
ORDER BY d.domain_name, sd.sqld_name;
