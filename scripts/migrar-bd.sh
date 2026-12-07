#!/usr/bin/env bash
# Vuelca una base de datos del panel i-MSCP (donde se ejecuta) y la importa en el ISPConfig de destino.
set -euo pipefail
source "$(dirname "$0")/lib.sh"

: "${MYSQL_ORIGEN_CNF:=$HOME/db/.panel.cnf}"
: "${MYSQL_DESTINO_CNF:=/home/$ISP_SSH_USER/db/.isp.cnf}"
: "${DUMP_DIR:=$HOME/db}"

uso() {
	cat <<EOF
Uso: $0 <bd_origen> <servidor> <bd_destino> [--apply]
  Vuelca <bd_origen> a $DUMP_DIR/<bd_destino>.sql.gz (se conserva como copia) y la importa en
  <bd_destino> de <servidor>.$ISP_DOMINIO.
  Sin --apply solo comprueba el acceso a las dos bases de datos.
  <bd_destino> tiene que existir ya en ISPConfig (vacía). Después, cambiar nombre, usuario y
  contraseña de la BD en la configuración de la aplicación (wp-config.php, etc.).
EOF
}

leer_modo "$@"
[[ ${#ARGS[@]} -eq 3 ]] || { uso; exit 1; }
bd_origen="${ARGS[0]}"
servidor="${ARGS[1]}"
bd_destino="${ARGS[2]}"
validar_nombre "$bd_origen" "bd_origen"
validar_nombre "$servidor" "servidor"
validar_nombre "$bd_destino" "bd_destino"
host="$(host_destino "$servidor")"
dump="$DUMP_DIR/$bd_destino.sql.gz"

iniciar_log "bd-$bd_origen"
sudo mysql --defaults-extra-file="$MYSQL_ORIGEN_CNF" -e "USE \`$bd_origen\`" ||
	die "no se puede acceder a $bd_origen en origen"
ssh "$ISP_SSH_USER@$host" "sudo mysql --defaults-extra-file='$MYSQL_DESTINO_CNF' -e 'USE \`$bd_destino\`'" ||
	die "no existe $bd_destino en $host: crearla antes en ISPConfig"
ntablas="$(ssh "$ISP_SSH_USER@$host" "sudo mysql --defaults-extra-file='$MYSQL_DESTINO_CNF' -N -e \"SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='$bd_destino'\"")"
((ntablas == 0)) || echo "⚠️  $bd_destino ya tiene $ntablas tablas: el volcado sobrescribe las que coincidan"

if ! ((APLICAR)); then
	echo "Simulación: se volcaría $bd_origen a $dump y se importaría en $bd_destino de $host"
	exit 0
fi
confirmar "$host"

# Sin --databases el volcado no lleva CREATE DATABASE/USE y se importa en la BD que se indique.
# El original usaba --databases y un sed del nombre sobre todo el volcado, que reescribía también
# los datos (URLs, textos) que contuvieran ese nombre.
mkdir -p "$DUMP_DIR"
sudo mysqldump --defaults-extra-file="$MYSQL_ORIGEN_CNF" --skip-dump-date --add-drop-table \
	--disable-keys --extended-insert --hex-blob --routines --triggers "$bd_origen" | gzip >"$dump"
echo "Volcado: $dump ($(du -h "$dump" | cut -f1))"

gunzip -c "$dump" | ssh "$ISP_SSH_USER@$host" "sudo mysql --defaults-extra-file='$MYSQL_DESTINO_CNF' '$bd_destino'"
echo "✅ $bd_origen importada en $bd_destino de $host"
