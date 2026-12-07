-- Inventario de un panel i-MSCP: email del cliente y dominio, solo dominios activos.
-- El resultado lleva emails de clientes: no guardarlo en el repo.
USE imscp;

SELECT a.email, d.domain_name
FROM admin AS a
INNER JOIN domain AS d ON a.admin_id = d.domain_admin_id
WHERE a.admin_type = 'user'
  AND d.domain_status = 'ok'
ORDER BY d.domain_name;
