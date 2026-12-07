# Changelog

Todos los cambios relevantes de este proyecto se documentan aquí.
Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y [SemVer](https://semver.org/lang/es/).

## [Unreleased]

## [1.0.0] - 2026-12-07

### Añadido
- Scripts de migración por dominio de web, correo y bases de datos de i-MSCP a ISPConfig, con
  simulación por defecto, `--apply` con confirmación y log en `logs/`.
- Consultas SQL de inventario de clientes de i-MSCP e ISPConfig.
- Scripts originales y de mantenimiento de i-MSCP como histórico en `legacy/`.
- Configuración por `.env` (`ISP_SSH_USER` e `ISP_DOMINIO` obligatorias; ver `.env.example`).
- README con estructura, uso, variables y correcciones respecto a los originales.

### Corregido
- La migración de bases de datos ya no reescribe el nombre de la BD dentro de los datos del volcado.
- La web migrada queda con el propietario del sitio en ISPConfig y no con el usuario de i-MSCP.
- Los scripts rechazan dominios o servidores vacíos o no válidos en vez de copiar directorios enteros.
