-- Inventario de un panel i-MSCP: email del cliente y dominio, solo dominios activos.
-- Es la consulta que generó panel2..5.csv (en el NAS, Sistemas/imscp/; no van al repo: datos personales).
USE imscp;

SELECT a.email, d.domain_name
FROM admin AS a
INNER JOIN domain AS d ON a.admin_id = d.domain_admin_id
WHERE a.admin_type = 'user'
  AND d.domain_status = 'ok'
ORDER BY d.domain_name;
