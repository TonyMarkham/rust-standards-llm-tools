#!/bin/sh
# Installs this repository's Claude Code skills into a git repository, from
# this repository's files on GitHub. Nothing is installed outside that
# repository.
#
#   curl -fsSL https://raw.githubusercontent.com/TonyMarkham/rust-standards-llm-tools/main/install.sh | sh
#   sh install.sh [--ref <git ref>] [--repo <path>]
#
# Installs into <repo>/.claude/skills/:
#   rust-standards/    the skill
#
# Skill files are overwritten with the versions at <ref>.
#
# Options (or environment variables):
#   --ref <git ref>   branch, tag or commit of rust-standards-llm-tools to
#                     install from (RUST_STANDARDS_LLM_TOOLS_REF, default: main)
#   --repo <path>     the git repository to install into
#                     (RUST_STANDARDS_LLM_TOOLS_REPO, default: the repository
#                     containing the current directory)
#
# RUST_STANDARDS_LLM_TOOLS_BASE_URL replaces
# https://raw.githubusercontent.com/TonyMarkham/rust-standards-llm-tools/<ref>,
# for a mirror or for testing against a local copy (a file:// URL works with
# curl).

set -eu

REPO="TonyMarkham/rust-standards-llm-tools"
SKILLS_DIR=".claude/skills"
REF="${RUST_STANDARDS_LLM_TOOLS_REF:-main}"
TARGET_REPO="${RUST_STANDARDS_LLM_TOOLS_REPO:-.}"

# Every file of every skill, relative to skills/ in this repository. Raw GitHub
# URLs cannot list a directory, so a file missing here is not installed. Keep
# this list the same as $SkillFiles in install.ps1.
SKILL_FILES="
rust-standards/SKILL.md
"

fail() {
  printf 'FAIL: install rust-standards-llm-tools: %s\n' "$1" >&2
  exit 1
}

usage() {
  cat <<EOF
usage: install.sh [--ref <git ref>] [--repo <path>]

  --ref <git ref>   branch, tag or commit of rust-standards-llm-tools to install from (default: main)
  --repo <path>     git repository to install into (default: the current one)

Installs the rust-standards skill into <repo>/${SKILLS_DIR}/.
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --ref)
      [ "$#" -ge 2 ] || fail "--ref needs a branch, tag or commit."
      REF="$2"
      shift 2
      ;;
    --repo)
      [ "$#" -ge 2 ] || fail "--repo needs the path of a git repository."
      TARGET_REPO="$2"
      shift 2
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      fail "unexpected argument '$1'; run with --help for usage."
      ;;
  esac
done

BASE_URL="${RUST_STANDARDS_LLM_TOOLS_BASE_URL:-https://raw.githubusercontent.com/${REPO}/${REF}}"
BASE_URL="${BASE_URL%/}"

command -v git >/dev/null 2>&1 ||
  fail "needs git to find the repository to install into."

REPO_ROOT="$(git -C "$TARGET_REPO" rev-parse --show-toplevel 2>/dev/null)" ||
  fail "'${TARGET_REPO}' is not inside a git repository; run this from your repository or pass --repo <path>."

download() {
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL --retry 3 -o "$2" "$1"
  elif command -v wget >/dev/null 2>&1; then
    wget -q -O "$2" "$1"
  else
    fail "needs curl or wget to download the files; install one and rerun."
  fi
}

TMP_DIR="$(mktemp -d)" || fail "could not create a temporary directory."
trap 'rm -rf "$TMP_DIR"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# Download everything first, so a failed download leaves the repository as it was.
for file in $SKILL_FILES; do
  url="${BASE_URL}/skills/${file}"
  mkdir -p "${TMP_DIR}/skills/$(dirname "$file")" ||
    fail "could not create a temporary directory for ${file}."
  printf '  downloading %s\n' "$url"
  download "$url" "${TMP_DIR}/skills/${file}" ||
    fail "could not download ${url}; check that '${REF}' exists and has skills/${file}."
done

# Install the skill files.
for file in $SKILL_FILES; do
  destination="${REPO_ROOT}/${SKILLS_DIR}/${file}"
  mkdir -p "$(dirname "$destination")" ||
    fail "could not create $(dirname "$destination")."
  cp "${TMP_DIR}/skills/${file}" "$destination" ||
    fail "could not write ${destination}."
done

printf 'PASS: installed rust-standards to %s\n' "${REPO_ROOT}/${SKILLS_DIR}"
