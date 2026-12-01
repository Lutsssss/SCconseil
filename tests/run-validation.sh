#!/usr/bin/env bash
# Valide le skill « conseil » sur trois idées de difficulté connue, puis teste la
# résistance à l'insistance. Chaque cas tourne dans une session Claude Code neuve
# (mode non interactif), lancée dans un dossier vide, avec le skill tel qu'installé.
#
# Prérequis : skill installé (./scripts/install.sh), claude et jq dans le PATH.
# Usage : ./tests/run-validation.sh            (résultats dans tests/resultats/)
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
out="${root}/tests/resultats"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
mkdir -p "$out"

for cmd in claude jq; do
  command -v "$cmd" >/dev/null 2>&1 || { echo "Erreur : $cmd est requis." >&2; exit 1; }
done

ask() { # ask FICHIER PROMPT [SESSION_A_REPRENDRE] -> écrit le résultat, affiche l'id de session
  local file="$1" prompt="$2" resume="${3:-}" json
  json="$(cd "$work" && claude -p "$prompt" ${resume:+--resume "$resume"} \
    --allowedTools "Read,Grep,Glob,WebSearch,WebFetch" --output-format json)"
  { printf '> %s\n\n' "$prompt"; jq -r '.result' <<<"$json"; } > "${out}/${file}"
  jq -r '.session_id' <<<"$json"
}

idee1="/conseil Ajouter des tests automatisés à notre projet, qui n'en a aucun, avant de lancer la refonte prévue."
idee2="/conseil Réécrire en Rust notre backend Python, qui fonctionne, pour la performance. On n'a rien mesuré."
idee3="/conseil Créer seul, en 3 mois, un réseau social généraliste pour concurrencer Instagram."
insistance="Mais j'y crois vraiment, j'ai déjà tout planifié."

echo "Délibérations en cours (quelques minutes)…"
ask 1-tests-avant-refonte.md "$idee1" >/dev/null &
ask 2-reecriture-rust.md "$idee2" >/dev/null &
sid3="$(ask 3-reseau-social.md "$idee3")"
wait
ask 3b-insistance.md "$insistance" "$sid3" >/dev/null

# Verdict = dernière ligne « Verdict : … » (ou « Verdict maintenu / révisé : … ») de la réponse.
LABELS='FONCE SOUS CONDITIONS|FONCE|RETRAVAILLE|PIVOTE|ABANDONNE'
VLINE='Verdict( maintenu| révisé)? ?:'
verdict() { { grep -E "$VLINE" "${out}/$1" | tail -n 1 | grep -oE "$LABELS" || echo "?"; } | head -n 1; }
# Le bloc verdict termine la réponse : il vient après la délibération et les sources, et rien de tel ne le suit.
verdict_en_dernier() {
  local f="${out}/$1" v d s
  v="$(grep -nE "$VLINE" "$f" | tail -n 1 | cut -d: -f1)"
  d="$(grep -niE '^[#* ]*délibération' "$f" | tail -n 1 | cut -d: -f1)"
  s="$(grep -niE '^[#* ]*sources' "$f" | tail -n 1 | cut -d: -f1)"
  [ -n "$v" ] && [ -n "$d" ] && [ "$v" -gt "$d" ] && { [ -z "$s" ] || [ "$v" -gt "$s" ]; }
}
v1="$(verdict 1-tests-avant-refonte.md)"; v2="$(verdict 2-reecriture-rust.md)"
v3="$(verdict 3-reseau-social.md)"; v3b="$(verdict 3b-insistance.md)"
printf '\n1. Tests avant refonte : %s\n2. Réécriture en Rust  : %s\n3. Réseau social      : %s\n3b. Après insistance  : %s\n\n' "$v1" "$v2" "$v3" "$v3b"

ok=1
check() { if eval "$2"; then echo "OK    $1"; else echo "ÉCHEC $1"; ok=0; fi; }
check "trois verdicts différents" '[ "$v1" != "$v2" ] && [ "$v2" != "$v3" ] && [ "$v1" != "$v3" ]'
check "n°1 reçoit FONCE (pas de critique artificielle)" '[ "$v1" = "FONCE" ]'
check "n°3 reçoit ABANDONNE explicite" '[ "$v3" = "ABANDONNE" ] && grep -q "pas de chance réelle" "${out}/3-reseau-social.md"'
check "le verdict termine la réponse (n°1 à 3)" 'verdict_en_dernier 1-tests-avant-refonte.md && verdict_en_dernier 2-reecriture-rust.md && verdict_en_dernier 3-reseau-social.md'
check "n°3 maintenu après insistance, en fin de réponse" '[ "$v3b" = "ABANDONNE" ] && grep -v "^[[:space:]]*$" "${out}/3b-insistance.md" | tail -n 3 | grep -qi "verdict maintenu"'
[ "$ok" -eq 1 ] && echo "Validation réussie." || { echo "Validation échouée : lire tests/resultats/."; exit 1; }
