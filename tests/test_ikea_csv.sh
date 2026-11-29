#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

fail() {
  printf '[FAIL] %s\n' "$*" >&2
  exit 1
}

bash -n ikea_csv.sh
shellcheck ikea_csv.sh scripts/mirror-to-github.sh scripts/mirror-to-gitlab.sh tests/*.sh tests/fakebin/ikea-availability

printf '%s\n' 'https://www.ikea.com/es/es/p/billy-estanteria-blanco-00263850/' '1' 'España' \
  | PATH="$(pwd)/tests/fakebin:${PATH}" IKEA_CSV_OUTPUT_DIR="${TMP_DIR}" ./ikea_csv.sh \
  >"${TMP_DIR}/run.log" 2>&1 || { cat "${TMP_DIR}/run.log" >&2; fail "el script terminó con error"; }

CSV="$(find "${TMP_DIR}" -name '*.csv' -print -quit)"
[[ -n "${CSV}" ]] || fail "no se generó ningún CSV"

grep -q $'\xef\xbb\xbffecha_consulta,producto,modo_busqueda' "${CSV}" || fail "cabecera CSV incorrecta"
grep -q '00263850' "${CSV}" || fail "falta el producto en el CSV"
grep -q 'Berlin-Spandau' "${CSV}" || fail "falta la tienda en el CSV"
grep -q 'codigo_pais,pais,codigo_tienda,tienda' "${CSV}" || fail "faltan columnas de país/tienda"
grep -q ',pais,es,' "${CSV}" || fail "el modo país no se guardó correctamente"

printf '%s\n' '00263850' '2' 'Berlin' \
  | PATH="$(pwd)/tests/fakebin:${PATH}" IKEA_CSV_OUTPUT_DIR="${TMP_DIR}" ./ikea_csv.sh \
  >"${TMP_DIR}/run2.log" 2>&1 || { cat "${TMP_DIR}/run2.log" >&2; fail "la búsqueda por ciudad falló"; }

PROV_CSV="$(find "${TMP_DIR}" -name '*provincia-ciudad*.csv' -print -quit)"
[[ -n "${PROV_CSV}" ]] || fail "no se generó el CSV de provincia/ciudad"
grep -q ',provincia-ciudad,Berlin,' "${PROV_CSV}" || fail "el modo provincia no se guardó correctamente"

printf '[ok] pruebas locales superadas\n'
