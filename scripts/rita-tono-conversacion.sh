#!/usr/bin/env bash
# Conversación de 5 turnos contra un endpoint de Rita, arrastrando el historial
# para revisar que recuerde lo dicho y no repita la misma fórmula cada turno.
# Uso: scripts/rita-tono-conversacion.sh <base-url> <archivo-salida> [prefijo-sesion]
set -uo pipefail

BASE="${1:?falta la base url}"
OUT="${2:?falta el archivo de salida}"
TAG="${3:-conv}"

TURNS=(
  "hola"
  "tengo 34 años y quiero empezar a ahorrar para mi retiro"
  "me da miedo que se caiga todo"
  "y cuánto tiempo tendría que dejarlo ahí?"
  "va, gracias"
)

history='[]'
: > "$OUT"

i=0
for t in "${TURNS[@]}"; do
  i=$((i + 1))
  history=$(jq -c --arg c "$t" '. + [{role:"user",content:$c}]' <<<"$history")
  payload=$(jq -nc --argjson m "$history" --arg s "$TAG" '{messages:$m,sessionKey:$s}')

  reply=$(curl -s --max-time 180 \
    -X POST "$BASE/api/chat" \
    -H 'Content-Type: application/json' \
    -H 'Origin: https://retirobtc.mx' \
    -d "$payload")

  history=$(jq -c --arg c "$reply" '. + [{role:"assistant",content:$c}]' <<<"$history")

  {
    echo "── Turno $i ──"
    echo "Tú:   $t"
    echo "Rita: $reply"
    echo
  } >> "$OUT"

  echo "[$i/5] $t"
  sleep 2
done

echo "listo: $OUT"
