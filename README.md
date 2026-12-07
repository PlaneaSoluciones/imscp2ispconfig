# imscp2ispconfig

Scripts de la migración (2023) de los sitios de los paneles i-MSCP (`panel2`–`panel5`) a servidores
ISPConfig: web, correo y bases de datos, dominio a dominio. Es un proyecto histórico: los paneles
i-MSCP ya no existen y el repo conserva los scripts con los fallos más graves corregidos.

Procedimiento completo en la wiki interna (BookStack, página 666).

## Requisitos

- En el panel i-MSCP de origen: bash, rsync, `mysqldump` y acceso SSH al ISPConfig de destino con
  un usuario con sudo.
- En el ISPConfig de destino: el cliente, el sitio, los buzones (con la misma contraseña) y las
  bases de datos vacías ya creados.
- Ficheros `[client]` de MySQL con usuario y contraseña: uno en el origen (`.panel.cnf`) y otro en
  el destino (`.isp.cnf`). No van al repo.

## Estructura

| Ruta | Contenido |
|---|---|
| `scripts/migrar-web.sh` | Copia `/var/www/virtual/<dominio>/htdocs/` a `/var/www/<dominio>/web/` y le pone el propietario del sitio (`webN:clientN`) |
| `scripts/migrar-correo.sh` | Copia cada buzón de `/var/mail/virtual/<dominio>/` a `/var/vmail/<dominio>/<buzón>/Maildir/` y le pone `vmail:vmail` |
| `scripts/migrar-bd.sh` | Vuelca una BD del origen (copia en `DUMP_DIR`) y la importa en la BD de destino |
| `scripts/lib.sh` | Código común: carga de `.env`, validación de argumentos, modo simulación/`--apply`, log y confirmación |
| `sql/imscp/clientes-activos.sql` | Inventario de un panel: email del cliente y dominio, solo dominios activos |
| `sql/imscp/admins.sql` | Usuarios del panel i-MSCP con su email |
| `sql/imscp/generar-migracion-bd.sql` | Una línea de `migrar-bd.sh` por cada BD de un dominio activo |
| `sql/ispconfig/clientes.sql` | Clientes de un ISPConfig, para cotejarlos con el inventario de i-MSCP |
| `legacy/migracion-original/` | Los scripts tal como se usaron en 2023, con hosts, usuario y rutas cambiados por variables (`$ISP_SSH_USER`, `$ISP_DOMINIO`) o marcadores (`__USUARIO__`) |
| `legacy/imscp-mantenimiento/` | Scripts de mantenimiento de los paneles i-MSCP (watchdog de Apache, detector de malware, purga de la cola de Postfix, versiones de WordPress, copias), sin más cambios que el email y el host, que van por variables (`AVISOS_EMAIL`, `PANEL_HOST`) |

Los inventarios generados (`panel2..5.csv`) contienen emails de clientes y no van al repo: están en el
NAS, en `Sistemas/imscp/`.

## Uso

```bash
git clone https://github.com/PlaneaSoluciones/imscp2ispconfig.git && cd imscp2ispconfig
cp .env.example .env        # ajustar las rutas de los .cnf y el directorio de volcados

./scripts/migrar-web.sh    <dominio> <servidor> [--apply]
./scripts/migrar-correo.sh <dominio> <servidor> [--apply]
./scripts/migrar-bd.sh     <bd_origen> <servidor> <bd_destino> [--apply]
```

`<servidor>` es el nombre corto (`isp03`); el host se forma con `ISP_DOMINIO` (`isp03.example.com`).

- **Sin `--apply`** los scripts solo simulan: `rsync --dry-run`, y en las bases de datos se comprueba
  el acceso a ambas.
- **Con `--apply`** piden confirmación (`¿Aplicar en <host>? [y/N]`; solo `y`/`Y` sigue).
- En los dos modos dejan un log en `logs/`.

Variables de `.env` (ver `.env.example`):

| Variable | Por defecto | Uso |
|---|---|---|
| `ISP_SSH_USER` | (obligatoria) | Usuario SSH en el destino |
| `ISP_DOMINIO` | (obligatoria) | Sufijo del host de destino |
| `MYSQL_ORIGEN_CNF` | `~/db/.panel.cnf` | Credenciales MySQL del panel i-MSCP |
| `MYSQL_DESTINO_CNF` | `/home/$ISP_SSH_USER/db/.isp.cnf` | Credenciales MySQL del ISPConfig (ruta remota) |
| `DUMP_DIR` | `~/db` | Dónde se guardan los volcados `.sql.gz` |

Después de migrar la BD hay que poner el nuevo nombre, usuario y contraseña en la aplicación
(`wp-config.php` o equivalente). Después se cambia el DNS.

## Correcciones respecto a los scripts originales

| Original | Fallo | Ahora |
|---|---|---|
| `imscp-migracion.sql` | `sed s/<bd_origen>/<bd_destino>/g` sobre todo el volcado: cambiaba también los datos (URLs, textos) que contenían ese nombre | Volcado sin `--databases` e importación directa en la BD de destino; incluye rutinas y triggers |
| `rsync-files.sh` | La web llegaba con el uid de i-MSCP (`vuXXXX`) | `chown -R --reference` al propietario del directorio `web` del sitio |
| `rsync-files.sh`, `rsync-correo.sh` | Sin validar argumentos: con el dominio vacío se copiaban directorios enteros | Validación del dominio y del servidor, y comprobación de que el destino existe |
| Todos | Ejecución directa, sin traza | Simulación por defecto, confirmación y log |

## Desarrollo

```bash
shellcheck -x scripts/*.sh   # lo mismo que el CI; legacy/ no se revisa
```

Commits en Conventional Commits; cambios por PR y releases con tag `vX.Y.Z` (ver `CHANGELOG.md`).
