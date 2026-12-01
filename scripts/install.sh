#!/usr/bin/env bash
# Installe (ou désinstalle) le skill « conseil » pour Claude Code.
#
# Usage :
#   ./scripts/install.sh                     copie dans ~/.claude/skills/conseil (tous vos projets)
#   ./scripts/install.sh --link              lien symbolique vers ce dépôt (mis à jour par git pull)
#   ./scripts/install.sh --project [DIR]     installe dans DIR/.claude/skills/conseil (DIR = dossier courant par défaut)
#   ./scripts/install.sh --uninstall         supprime le skill personnel (ajouter --project [DIR] pour un projet)
#
# Sans clone :
#   curl -fsSL https://raw.githubusercontent.com/Lutsssss/SCconseil/main/scripts/install.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/Lutsssss/SCconseil/main/scripts/install.sh | bash -s -- --project .
#
# Variables : SCCONSEIL_REF (branche ou tag à télécharger, défaut : main), CLAUDE_CONFIG_DIR (défaut : ~/.claude).

set -euo pipefail

SKILL_NAME="conseil"
REPO="Lutsssss/SCconseil"
REF="${SCCONSEIL_REF:-main}"
RAW_URL="https://raw.githubusercontent.com/${REPO}/${REF}/skills/${SKILL_NAME}/SKILL.md"

mode="copy"
scope="personal"
project_dir=""
uninstall=0

usage() {
  cat <<'USAGE'
Usage : install.sh [--copy | --link] [--project [DIR]] [--uninstall]

  (sans option)      copie dans ~/.claude/skills/conseil (tous vos projets)
  --link             lien symbolique vers le clone du dépôt (mis à jour par git pull)
  --project [DIR]    installe dans DIR/.claude/skills/conseil (DIR = dossier courant par défaut)
  --uninstall        supprime le skill (personnel, ou du projet avec --project)

Variables : SCCONSEIL_REF (branche ou tag à télécharger, défaut : main),
            CLAUDE_CONFIG_DIR (dossier de configuration, défaut : ~/.claude)
USAGE
}
die() { echo "Erreur : $*" >&2; exit 1; }

while [ $# -gt 0 ]; do
  case "$1" in
    --link) mode="link" ;;
    --copy) mode="copy" ;;
    --project)
      scope="project"
      if [ $# -gt 1 ] && [ "${2#-}" = "$2" ]; then project_dir="$2"; shift; fi
      ;;
    --uninstall) uninstall=1 ;;
    -h|--help) usage; exit 0 ;;
    *) die "option inconnue : $1 (voir --help)" ;;
  esac
  shift
done

if [ "$scope" = "project" ]; then
  base="$(cd "${project_dir:-.}" 2>/dev/null && pwd)" || die "dossier de projet introuvable : ${project_dir}"
  target="${base}/.claude/skills/${SKILL_NAME}"
else
  target="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills/${SKILL_NAME}"
fi

if [ "$uninstall" -eq 1 ]; then
  if [ -L "$target" ] || [ -e "$target" ]; then
    rm -rf "$target"
    echo "Skill « ${SKILL_NAME} » supprimé : ${target}"
  else
    echo "Rien à supprimer : ${target} n'existe pas."
  fi
  exit 0
fi

# Source locale si le script est lancé depuis un clone du dépôt, sinon téléchargement.
local_src=""
script_path="${BASH_SOURCE[0]:-}"
if [ -n "$script_path" ] && [ -f "$script_path" ]; then
  repo_root="$(cd "$(dirname "$script_path")/.." && pwd)"
  [ -f "${repo_root}/skills/${SKILL_NAME}/SKILL.md" ] && local_src="${repo_root}/skills/${SKILL_NAME}"
fi

mkdir -p "$(dirname "$target")"

if [ "$mode" = "link" ]; then
  [ -n "$local_src" ] || die "--link nécessite un clone du dépôt (git clone https://github.com/${REPO}.git)."
  rm -rf "$target"
  ln -s "$local_src" "$target"
  echo "Lien créé : ${target} -> ${local_src}"
else
  tmp="$(mktemp)"
  if [ -n "$local_src" ]; then
    cp "${local_src}/SKILL.md" "$tmp"
  else
    command -v curl >/dev/null 2>&1 || { rm -f "$tmp"; die "curl est requis pour télécharger le skill."; }
    curl -fsSL "$RAW_URL" -o "$tmp" || { rm -f "$tmp"; die "téléchargement impossible : ${RAW_URL}"; }
    head -n 1 "$tmp" | grep -q '^---$' || { rm -f "$tmp"; die "fichier téléchargé invalide : ${RAW_URL}"; }
  fi
  [ -L "$target" ] && rm -f "$target"
  mkdir -p "$target"
  [ -f "${target}/SKILL.md" ] && cp "${target}/SKILL.md" "${target}/SKILL.md.bak"
  mv "$tmp" "${target}/SKILL.md"
  chmod 644 "${target}/SKILL.md"
  if [ -f "${target}/SKILL.md.bak" ] && cmp -s "${target}/SKILL.md" "${target}/SKILL.md.bak"; then
    rm -f "${target}/SKILL.md.bak"
  elif [ -f "${target}/SKILL.md.bak" ]; then
    echo "Ancienne version sauvegardée : ${target}/SKILL.md.bak"
  fi
  echo "Skill installé : ${target}/SKILL.md"
fi

echo "Dans Claude Code : /conseil [votre idée]   (si une session ouverte ne le voit pas : /reload-skills)"
