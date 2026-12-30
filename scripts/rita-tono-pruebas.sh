#!/usr/bin/env bash
# Corre los 8 mensajes de prueba de tono contra un endpoint de Rita y guarda
# cada respuesta en un archivo. Uso:
#   scripts/rita-tono-pruebas.sh <base-url> <carpeta-salida> [prefijo-sesion]
set -uo pipefail

BASE="${1:?falta la base url, ej. https://retirobtc-agents.vercel.app}"
OUT="${2:?falta la carpeta de salida}"
TAG="${3:-run}"

mkdir -p "$OUT"

PROMPTS=(
  "hola"
  "qué es esto?"
  "bitcoin sustituye mi afore?"
  "me da miedo que se caiga todo"
  "cuánto le meto al mes?"
  "qué es eso de la regla del 4%?"
  "esto es una estafa?"
  "va, gracias"
)

i=0
for p in "${PROMPTS[@]}"; do
  i=$((i + 1))
  payload=$(jq -nc --arg c "$p" --arg s "${TAG}-${i}" \
    '{messages:[{role:"user",content:$c}],sessionKey:$s}')

  # Cada turno es una conversación limpia: aquí medimos la respuesta a un
  # mensaje suelto, no la memoria (eso va en la prueba de 5 turnos).
  body=$(curl -s --max-time 180 \
    -X POST "$BASE/api/chat" \
    -H 'Content-Type: application/json' \
    -H 'Origin: https://retirobtc.mx' \
    -d "$payload")

  {
    echo "### $i. $p"
    echo
    echo "$body"
  } > "$OUT/$(printf '%02d' "$i").txt"

  echo "[$i/8] $p -> $(printf '%s' "$body" | wc -c) bytes"
  sleep 2
done

echo "listo: $OUT"
