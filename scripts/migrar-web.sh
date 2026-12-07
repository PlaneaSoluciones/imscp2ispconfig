#!/usr/bin/env bash
# Copia la web de un dominio desde el panel i-MSCP (donde se ejecuta) al ISPConfig de destino.
set -euo pipefail
source "$(dirname "$0")/lib.sh"

uso() {
	cat <<EOF
Uso: $0 <dominio> <servidor> [--apply]
  Copia /var/www/virtual/<dominio>/htdocs/ a <servidor>.$ISP_DOMINIO:/var/www/<dominio>/web/
  y deja los ficheros con el propietario del sitio en ISPConfig (webN:clientN).
  Sin --apply solo simula (rsync --dry-run).
  El sitio tiene que existir ya en ISPConfig.
EOF
}

leer_modo "$@"
[[ ${#ARGS[@]} -eq 2 ]] || { uso; exit 1; }
dominio="${ARGS[0]}"
servidor="${ARGS[1]}"
validar_dominio "$dominio"
validar_nombre "$servidor" "servidor"
host="$(host_destino "$servidor")"
origen="/var/www/virtual/$dominio/htdocs/"
destino="/var/www/$dominio/web"

[[ -d "$origen" ]] || die "no existe $origen"

iniciar_log "web-$dominio"
ssh "$ISP_SSH_USER@$host" "test -d '$destino'" ||
	die "no existe $destino en $host: crear antes el sitio en ISPConfig"
confirmar "$host"

opts=(-a --info=stats2 --rsync-path="sudo rsync")
((APLICAR)) || opts+=(--dry-run)
rsync "${opts[@]}" "$origen" "$ISP_SSH_USER@$host:$destino/"

# rsync -a conserva el uid de i-MSCP (vuXXXX), que en ISPConfig no existe o es otro usuario.
if ((APLICAR)); then
	ssh "$ISP_SSH_USER@$host" "sudo chown -R --reference='$destino' '$destino'"
	echo "✅ $dominio copiado a $host"
else
	echo "Simulación: se haría chown -R --reference='$destino' '$destino' en $host"
fi
