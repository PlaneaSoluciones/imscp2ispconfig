# shellcheck shell=bash
# Funciones comunes de los scripts de migración. Se carga con `source`, no se ejecuta.

RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ -f "$RAIZ/.env" ]]; then
	set -a
	# shellcheck source=/dev/null
	source "$RAIZ/.env"
	set +a
fi

[[ -n "${ISP_SSH_USER:-}" && -n "${ISP_DOMINIO:-}" ]] ||
	echo "⚠️  Faltan ISP_SSH_USER o ISP_DOMINIO en .env (ver .env.example)" >&2

APLICAR=0
LOG=""

die() {
	echo "❌ $*" >&2
	exit 1
}

# Nombres que acaban dentro de rutas y de comandos remotos: sin esto, un argumento vacío o con
# barras copiaba directorios enteros (p. ej. /var/www/virtual//htdocs/).
validar_dominio() {
	[[ "$1" =~ ^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)+$ ]] ||
		die "dominio no válido: '$1'"
}

validar_nombre() {
	[[ "$1" =~ ^[A-Za-z0-9_-]+$ ]] || die "$2 no válido: '$1'"
}

host_destino() {
	[[ -n "${ISP_SSH_USER:-}" && -n "${ISP_DOMINIO:-}" ]] || die "faltan ISP_SSH_USER o ISP_DOMINIO en .env"
	echo "$1.$ISP_DOMINIO"
}

# Extrae --apply de los argumentos; deja el resto en ARGS.
leer_modo() {
	ARGS=()
	for a in "$@"; do
		case "$a" in
		--apply) APLICAR=1 ;;
		-h | --help) uso; exit 0 ;;
		-*) die "opción desconocida: $a" ;;
		*) ARGS+=("$a") ;;
		esac
	done
}

iniciar_log() {
	mkdir -p "$RAIZ/logs"
	local modo=simulacion
	((APLICAR)) && modo=apply
	LOG="$RAIZ/logs/$1-$(date +%Y%m%d-%H%M%S)-$modo.log"
	exec > >(tee -a "$LOG") 2>&1
	echo "== $(date '+%d/%m/%Y %H:%M:%S') · $1 · modo $modo · log $LOG"
}

confirmar() {
	((APLICAR)) || return 0
	local resp
	read -r -p "¿Aplicar en $1? [y/N] " resp </dev/tty
	[[ "$resp" == [yY] ]] || die "cancelado"
}
