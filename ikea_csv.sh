#!/usr/bin/env bash
# Consulta la disponibilidad de productos IKEA y guarda el resultado en CSV.
# Requiere: bash, node/npm, python3. El comando ikea-availability se instala
# automáticamente con npm cuando no está disponible.

set -euo pipefail

CLI_PACKAGE="ikea-availability-checker@2.2.1"
OUTPUT_DIR="${IKEA_CSV_OUTPUT_DIR:-${PWD}/resultados}"
CLI=""
RAW_OUTPUT=""

info() { printf '[info] %s\n' "$*"; }
warn() { printf '[aviso] %s\n' "$*" >&2; }
die() { printf '[error] %s\n' "$*" >&2; exit 1; }

need_command() {
  command -v "$1" >/dev/null 2>&1 || die "Falta el comando '$1'. Instálalo y vuelve a intentarlo."
}

ensure_cli() {
  if command -v ikea-availability >/dev/null 2>&1; then
    CLI="$(command -v ikea-availability)"
    info "Usando ikea-availability instalado en ${CLI}"
    return
  fi

  need_command npm
  info "Instalando ${CLI_PACKAGE} con npm (puede tardar unos segundos)..."

  if npm install -g --no-audit --no-fund "${CLI_PACKAGE}" >/dev/null 2>&1; then
    hash -r
  fi

  if command -v ikea-availability >/dev/null 2>&1; then
    CLI="$(command -v ikea-availability)"
  else
    local install_dir="${XDG_DATA_HOME:-${HOME}/.local/share}/ikea-availability-checker"
    info "La instalación global no expuso el binario; instalando en ${install_dir}"
    npm install --prefix "${install_dir}" --no-audit --no-fund "${CLI_PACKAGE}" >/dev/null
    CLI="${install_dir}/node_modules/.bin/ikea-availability"
  fi

  [[ -x "${CLI}" ]] || die "No se pudo instalar o encontrar el comando ikea-availability."
  info "Comando instalado correctamente: ${CLI}"
}

normalize_country() {
  local value
  value="$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')"
  case "${value}" in
    espana|españa|spain) printf 'es' ;;
    alemania|germany|deutschland) printf 'de' ;;
    austria|osterreich|österreich) printf 'at' ;;
    francia|france) printf 'fr' ;;
    italia|italy) printf 'it' ;;
    portugal) printf 'pt' ;;
    uk|reunounido|reino-unido|unitedkingdom|greatbritain|britain) printf 'gb' ;;
    usa|eeuu|estadosunidos|unitedstates) printf 'us' ;;
    mexico|méxico) printf 'mx' ;;
    canada|canadá) printf 'ca' ;;
    australia) printf 'au' ;;
    china) printf 'cn' ;;
    japon|japón|japan) printf 'jp' ;;
    corea|korea|southkorea) printf 'kr' ;;
    india) printf 'in' ;;
    polonia|poland) printf 'pl' ;;
    suecia|sweden) printf 'se' ;;
    noruega|norway) printf 'no' ;;
    dinamarca|denmark) printf 'dk' ;;
    finlandia|finland) printf 'fi' ;;
    paisesbajos|paísesbajos|holanda|netherlands|nederland) printf 'nl' ;;
    belgica|bélgica|belgium) printf 'be' ;;
    suiza|switzerland|schweiz) printf 'ch' ;;
    irlanda|ireland) printf 'ie' ;;
    turquia|turquía|turkey) printf 'tr' ;;
    malasia|malaysia) printf 'my' ;;
    tailandia|thailand) printf 'th' ;;
    *)
      [[ "${value}" =~ ^[a-z]{2}$ ]] || return 1
      printf '%s' "${value}"
      ;;
  esac
}

normalize_products() {
  local raw="$1" item cleaned result=""
  IFS=',' read -r -a items <<< "${raw}"
  for item in "${items[@]}"; do
    cleaned="$(printf '%s' "$item" | tr -cd '0-9')"
    [[ "${cleaned}" =~ ^[0-9]{7,10}$ ]] || return 1
    result+="${result:+,}${cleaned}"
  done
  printf '%s' "${result}"
}

slugify() {
  printf '%s' "$1" \
    | tr '[:upper:]' '[:lower:]' \
    | tr -d 'áéíóúñüÁÉÍÓÚÑÜ' \
    | sed -E 's/[^a-z0-9]+/-/g; s/^-+|-+$//g' \
    | cut -c1-40
}

write_csv() {
  local json_file="$1" csv_file="$2" mode="$3" term="$4" products="$5" rows
  rows="$(python3 - "${json_file}" "${csv_file}" "${mode}" "${term}" "${products}" <<'PY'
import csv
import json
import sys

json_path, csv_path, mode, term, products = sys.argv[1:6]

with open(json_path, "r", encoding="utf-8") as handle:
    content = handle.read().strip()

data = json.loads(content) if content else []
if isinstance(data, dict):
    data = [data]

fields = [
    "fecha_consulta",
    "producto",
    "modo_busqueda",
    "termino_busqueda",
    "codigo_pais",
    "pais",
    "codigo_tienda",
    "tienda",
    "stock",
    "probabilidad",
    "fecha_reposicion",
    "disponibilidad",
    "in_range",
    "home_delivery_in_range",
]

def status(row):
    stock = int(row.get("stock") or 0)
    if stock > 0:
        return "in stock"
    if row.get("inRange"):
        return "out of stock"
    if row.get("homeDeliveryInRange"):
        return "order only"
    return "not sold"

with open(csv_path, "w", encoding="utf-8-sig", newline="") as handle:
    writer = csv.DictWriter(handle, fieldnames=fields)
    writer.writeheader()
    for row in data:
        store = row.get("store") or {}
        writer.writerow({
            "fecha_consulta": row.get("createdAt") or "",
            "producto": row.get("productId") or "",
            "modo_busqueda": mode,
            "termino_busqueda": term,
            "codigo_pais": store.get("countryCode") or "",
            "pais": store.get("country") or "",
            "codigo_tienda": store.get("buCode") or row.get("buCode") or "",
            "tienda": store.get("name") or "",
            "stock": row.get("stock", ""),
            "probabilidad": row.get("probability") or "",
            "fecha_reposicion": row.get("restockDate") or "",
            "disponibilidad": row.get("availability") or status(row),
            "in_range": str(row.get("inRange", "")).lower()
            if row.get("inRange") is not None
            else "",
            "home_delivery_in_range": str(row.get("homeDeliveryInRange", "")).lower()
            if row.get("homeDeliveryInRange") is not None
            else "",
        })

print(len(data))
PY
  )"
  printf '%s' "${rows}"
}

main() {
  need_command python3
  ensure_cli

  printf '\n=== Buscador de disponibilidad IKEA -> CSV ===\n\n'

  local product_input products mode choice country term
  local -a query_args=() product_args=()
  read -r -p "1) Producto de IKEA (ID, varios IDs separados por coma o URL del producto): " product_input
  products="$(normalize_products "${product_input}")" \
    || die "No reconocí el producto. Usa el número de artículo (8 dígitos), una URL de ikea.com o varios IDs separados por coma."

  printf '\n2) ¿Cómo quieres buscar?\n'
  printf '   1) Por país (por ejemplo: es, España, Germany)\n'
  printf '   2) Por provincia / ciudad / nombre de tienda (por ejemplo: Madrid, Berlin, 394)\n'
  read -r -p "Elige 1 o 2: " choice

  case "${choice}" in
    1)
      mode="pais"
      read -r -p "Escribe el país (nombre o código de 2 letras): " term
      country="$(normalize_country "${term}")" \
        || die "País no válido: '${term}'. Usa un código de 2 letras como es, de, fr o un nombre conocido."
      term="${country}"
      query_args=(--country "${country}")
      ;;
    2)
      mode="provincia-ciudad"
      read -r -p "Escribe la provincia, ciudad o tienda (o su código BU): " term
      [[ -n "${term//[[:space:]]/}" ]] || die "Debes escribir una provincia, ciudad o tienda."
      query_args=(--store "${term}")
      info "IKEA no dispone de un filtro oficial por provincia: se buscará tiendas que coincidan con '${term}'."
      ;;
    *)
      die "Opción no válida: '${choice}'."
      ;;
  esac

  mkdir -p "${OUTPUT_DIR}"
  local stamp base json_file csv_file
  stamp="$(date +'%Y%m%d-%H%M%S')"
  base="ikea_${mode}_$(slugify "${term}")_${stamp}"
  json_file="${OUTPUT_DIR}/${base}.json"
  csv_file="${OUTPUT_DIR}/${base}.csv"
  RAW_OUTPUT="$(mktemp)"
  trap 'rm -f "${RAW_OUTPUT}" "${RAW_OUTPUT}.err"' EXIT

  IFS=',' read -r -a product_args <<< "${products}"
  info "Consultando ${products} en ${mode}=${term} ..."
  if ! "${CLI}" stock --json "${query_args[@]}" "${product_args[@]}" >"${RAW_OUTPUT}" 2>"${RAW_OUTPUT}.err"; then
    cat "${RAW_OUTPUT}.err" >&2 || true
    rm -f "${RAW_OUTPUT}.err"
    die "La consulta a ikea-availability falló. Revisa el producto y la conexión."
  fi
  cat "${RAW_OUTPUT}.err" >&2 || true
  rm -f "${RAW_OUTPUT}.err"

  if [[ ! -s "${RAW_OUTPUT}" ]]; then
    printf '[]\n' >"${json_file}"
  else
    cp "${RAW_OUTPUT}" "${json_file}"
  fi

  local rows
  rows="$(write_csv "${json_file}" "${csv_file}" "${mode}" "${term}" "${products}")" \
    || die "No se pudo convertir la respuesta JSON a CSV."

  printf '\n[ok] %s filas guardadas en:\n  %s\n  %s (respuesta JSON original)\n' \
    "${rows}" "${csv_file}" "${json_file}"
}

main "$@"
