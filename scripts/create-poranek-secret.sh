#!/usr/bin/env bash
# Creates health/poranek (never committed): the Garmin Personal API key and a
# generated page password, printed once. Get the key at
# https://connect.garmin.com/app/settings/personalApiToken
# Re-run when the key expires (a year at most). Needs kubectl and openssl.
set -euo pipefail

read -rsp "Garmin Personal API key: " key; echo
[ -n "$key" ] || { echo "Empty key" >&2; exit 1; }
password="$(openssl rand -hex 12)"

kubectl create namespace health --dry-run=client -o yaml | kubectl apply -f -
# Through stdin, so the key never shows up in the process list.
kubectl apply -f - <<YAML
apiVersion: v1
kind: Secret
metadata:
  name: poranek
  namespace: health
data:
  GARMIN_PERSONAL_API_KEY: $(printf '%s' "$key" | base64 | tr -d '\n')
  PORANEK_PASSWORD: $(printf '%s' "$password" | base64 | tr -d '\n')
YAML
kubectl -n health rollout restart deployment/poranek 2>/dev/null || true

echo "https://poranek.homelab.kacperjarocki.dev  username: anything  password: $password"
