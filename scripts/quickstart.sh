#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="005"
SKILL_SLUG="web-state-management-zustand-query"
REPO_URL="https://github.com/vbc-official/web-state-management-zustand-query.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "State Inventory" "List of server resources (API endpoints) and client UI states (modals, filters, selections, persisted preferences)."
  printf '  - %s: %s\n' "Package Versions" "Installed versions of `@tanstack/react-query` (v4/v5) and `zustand` (v4/v5), plus SSR framework if applicable."
  printf '  - %s: %s\n' "Freshness & Offline Needs" "Expected `staleTime`, `gcTime`, polling intervals, and whether mutations require optimistic UI."
  printf '  - %s: %s\n' "Auth & Multi-Tab Rules" "How logout clears caches and whether state must persist to `localStorage` or sync across browser tabs."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Typed query key factory and custom query/mutation hooks."
  printf '%s\n' "2. [ ] Global `QueryClient` configuration with error-aware retry and logout reset."
  printf '%s\n' "3. [ ] Focused Zustand store(s) with atomic selectors and safe persistence."
  printf '%s\n' "4. [ ] Verified optimistic mutation rollback and zero duplicate network fetches."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
