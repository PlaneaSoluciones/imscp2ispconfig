#!/usr/bin/env bash
# Copia los buzones de un dominio desde el panel i-MSCP (donde se ejecuta) al ISPConfig de destino.
set -euo pipefail
source "$(dirname "$0")/lib.sh"

uso() {
	cat <<EOF
Uso: $0 <dominio> <servidor> [--apply]
  Copia cada buzón de /var/mail/virtual/<dominio>/ a
  <servidor>.$ISP_DOMINIO:/var/vmail/<dominio>/<buzón>/Maildir/ y deja todo como vmail:vmail.
  Sin --apply solo simula (rsync --dry-run).
  Los buzones tienen que existir ya en ISPConfig, con la misma contraseña.
EOF
}

leer_modo "$@"
[[ ${#ARGS[@]} -eq 2 ]] || { uso; exit 1; }
dominio="${ARGS[0]}"
servidor="${ARGS[1]}"
validar_dominio "$dominio"
validar_nombre "$servidor" "servidor"
host="$(host_destino "$servidor")"
origen="/var/mail/virtual/$dominio"

[[ -d "$origen" ]] || die "no existe $origen"
shopt -s nullglob
buzones=("$origen"/*/)
((${#buzones[@]})) || die "$origen no tiene buzones"

iniciar_log "correo-$dominio"
echo "Buzones (${#buzones[@]}): $(for b in "${buzones[@]}"; do basename "$b"; done | tr '\n' ' ')"
confirmar "$host"

opts=(-a --info=stats1 --rsync-path="sudo rsync")
((APLICAR)) || opts+=(--dry-run)
for b in "${buzones[@]}"; do
	buzon="$(basename "$b")"
	echo "--> $buzon@$dominio"
	rsync "${opts[@]}" "$b" "$ISP_SSH_USER@$host:/var/vmail/$dominio/$buzon/Maildir/"
done

if ((APLICAR)); then
	ssh "$ISP_SSH_USER@$host" "sudo chown -R vmail:vmail '/var/vmail/$dominio/'"
	echo "✅ correo de $dominio copiado a $host"
else
	echo "Simulación: se haría chown -R vmail:vmail /var/vmail/$dominio/ en $host"
fi
