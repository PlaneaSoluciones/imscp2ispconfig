-- Usuarios del panel i-MSCP (admin, revendedores y clientes) con su email.
USE imscp;

SELECT admin_name, admin_type, email
FROM admin
ORDER BY admin_name;
