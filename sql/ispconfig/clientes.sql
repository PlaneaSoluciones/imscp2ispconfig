-- Clientes de un ISPConfig (sin los revendedores/admin), para cotejar con el inventario de i-MSCP.
USE dbispconfig;

SELECT email, contact_name
FROM client
WHERE parent_client_id != 0
ORDER BY contact_name;
