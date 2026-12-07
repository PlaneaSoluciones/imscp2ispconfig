# AGENTS.md

## Qué es esto
Scripts de la migración (2023) de los sitios de los paneles i-MSCP (`panel2`–`panel5`) a ISPConfig:
web, correo y bases de datos. Proyecto histórico: se conserva y se corrige, no se desarrolla.

## Comandos
Se ejecutan en el panel i-MSCP de origen, con SSH al ISPConfig de destino con un usuario con sudo (`ISP_SSH_USER`).
Sin `--apply` simulan; con `--apply` piden confirmación y dejan log en `logs/`.
```bash
cp .env.example .env                                   # ajustar rutas de los .cnf de MySQL
./scripts/migrar-web.sh <dominio> <servidor> [--apply]
./scripts/migrar-correo.sh <dominio> <servidor> [--apply]
./scripts/migrar-bd.sh <bd_origen> <servidor> <bd_destino> [--apply]
shellcheck -x scripts/*.sh                             # lint (lo mismo que el CI)
```

## Arquitectura
- `scripts/`: migración por dominio; `lib.sh` con lo común (`.env`, validación, modo, log, confirmación).
  El sitio, los buzones y la BD tienen que existir antes en ISPConfig.
- `sql/imscp/`, `sql/ispconfig/`: consultas de inventario y la que genera las llamadas a `migrar-bd.sh`.
- `legacy/migracion-original/`: los scripts tal como se usaron (con los fallos que corrigen los de `scripts/`).
- `legacy/imscp-mantenimiento/`: scripts de mantenimiento de los paneles i-MSCP, tal cual; sin lint.
- Los CSV de inventario que genera `sql/imscp/clientes-activos.sql` llevan emails de clientes: no van
  al repo (`*.csv` en `.gitignore`). Los de 2023 se borraron del NAS el 07/12/2026.

## Workflows
- `pr-title-lint.yml`, `secret-scan.yml` (gitleaks) y `lint-bash.yml` (shellcheck de `scripts/`): repo público
- `release-bash.yml` — crea GitHub Release al pushear tag `v*`

## Releases
SemVer en `VERSION` y `CHANGELOG.md` (Keep a Changelog); bump por PR y tag `vX.Y.Z` en `main`.

## Pendientes
Ninguno.

## Documentación operacional
[OBSOLETO] PROC — Migración i-MSCP → ISPConfig: BookStack 666
