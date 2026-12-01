#!/usr/bin/env bash
# Construit dist/conseil.zip, à importer dans claude.ai (Customize → Skills → Upload a skill).
# claude.ai n'accepte que les champs name, description, license, compatibility,
# metadata et allowed-tools : tout autre champ ajouté plus tard serait retiré de la copie.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
src="${root}/skills/conseil/SKILL.md"
out="${root}/dist/conseil.zip"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

command -v zip >/dev/null 2>&1 || { echo "Erreur : la commande zip est requise." >&2; exit 1; }

mkdir -p "${work}/conseil" "${root}/dist"
awk '
  NR == 1 && $0 == "---" { infm = 1; print; next }
  infm && $0 == "---"    { infm = 0; print; next }
  infm && /^[A-Za-z_-]+:/ {
    key = $0; sub(/:.*/, "", key)
    keep = (key ~ /^(name|description|license|compatibility|metadata|allowed-tools)$/)
  }
  infm && !keep { next }
  { print }
' "$src" > "${work}/conseil/SKILL.md"

rm -f "$out"
(cd "$work" && zip -qr "$out" conseil)
echo "Archive prête : ${out}"
