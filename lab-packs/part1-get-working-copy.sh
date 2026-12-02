#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Part 1 Task 3 (Step 1) — Get Your Working Copy
# Copies ACME's customer script from your project's warehouse bucket into
# src/part1/orders_enrichment_fixed.py without ever overwriting existing edits.
# ==============================================================================

PROJECT_ID=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --project-id)
      if [[ $# -ge 2 ]]; then
        PROJECT_ID="$2"
        shift 2
      else
        PROJECT_ID=""
        shift
      fi
      ;;
    --project-id=*)
      PROJECT_ID="${1#*=}"
      shift
      ;;
    *)
      shift
      ;;
  esac
done

if repo_top="$(git rev-parse --show-toplevel 2>/dev/null)" && [ -n "${repo_top}" ]; then
  cd "${repo_top}"
fi

if [ ! -d lab-evaluation-verifier ]; then
  echo "✗ Open a terminal inside your l400-agentic-data-eng clone, then re-run."
  exit 1
fi

if [ -s src/part1/orders_enrichment_fixed.py ]; then
  echo "✓ src/part1/orders_enrichment_fixed.py already exists — keeping your edits (nothing overwritten)."
  exit 0
fi

if [[ -z "${PROJECT_ID}" || ! "${PROJECT_ID}" =~ ^[a-z0-9][a-z0-9-]{2,62}$ ]]; then
  echo "✗ Could not copy the customer's script. Check --project-id and your gcloud login, then re-run."
  exit 1
fi

mkdir -p src/part1
echo "+ gcloud storage cp gs://${PROJECT_ID}-lakehouse-warehouse/scripts/orders_enrichment.py src/part1/orders_enrichment_fixed.py"
if gcloud storage cp "gs://${PROJECT_ID}-lakehouse-warehouse/scripts/orders_enrichment.py" src/part1/orders_enrichment_fixed.py; then
  echo "✓ Created src/part1/orders_enrichment_fixed.py from the customer's script. Next: make the 5 required changes (Step 2 on the portal)."
else
  if [ ! -s src/part1/orders_enrichment_fixed.py ]; then
    rm -f src/part1/orders_enrichment_fixed.py
  fi
  echo "✗ Could not copy the customer's script. Check --project-id and your gcloud login, then re-run."
  exit 1
fi
