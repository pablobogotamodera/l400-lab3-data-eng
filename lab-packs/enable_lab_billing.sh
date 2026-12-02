#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# ACME Inc. Retail Modernization — L400 Workshop Emergency Fallback Utility
# Standalone GCP Billing Audit, Multi-Account Linker & Optional API Activator
# Script: scripts/enable_lab_billing.sh
#
# Zero-dependency fallback script (requires only bash, gcloud, and python3).
# Does NOT modify any lab-pack archives, portal code, or repository configs.
# ==============================================================================

export CLOUDSDK_METRICS_ENVIRONMENT="${CLOUDSDK_METRICS_ENVIRONMENT:+$CLOUDSDK_METRICS_ENVIRONMENT }datacloud.jetski"
export CLOUDSDK_CORE_DISABLE_PROMPTS=1

# Terminal styling
BOLD=$'\033[1m'
GREEN=$'\033[0;32m'
CYAN=$'\033[0;36m'
YELLOW=$'\033[1;33m'
RED=$'\033[0;31m'
NC=$'\033[0m'

P1_PROJECT=""
P2_PROJECT=""
P3_PROJECT=""
CUSTOM_PROJECTS=""
TARGET_LDAP=""
BILLING_ACCOUNT=""
ACCOUNT_OVERRIDE=""
DRY_RUN=false
FORCE_RELINK=false
ENABLE_APIS=false
INCLUDE_COMPOSER=false
SKIP_CONFIRM=false

usage() {
  cat <<EOF
${BOLD}ACME Inc. L400 Workshop — Standalone GCP Billing Fallback Utility${NC}

 Audits, links, and verifies an open Cloud Billing account (e.g., Argolis) across
 the 3 L400 GCP lab projects (Part 1, Part 2, Part 3) or explicit project IDs.

${BOLD}USAGE:${NC}
  bash lab-packs/enable_lab_billing.sh [OPTIONS]     # CE cloned repository (run from repo root)
  ./scripts/enable_lab_billing.sh [OPTIONS]          # Instructor repository

${BOLD}OPTIONS:${NC}
  --dry-run, --check            Read-only audit mode: inspect project & billing status without changes
  --billing-account=ID          Explicit Billing Account ID (e.g. 01A2B3-4C5D6E-7F8A9B; auto-detected if omitted)
  --ldap=LDAP                   Target a participant's 3 default projects (l400-agentic-de-p{1,2,3}-<ldap>)
  --p1-project=PROJECT_ID       Explicit Part 1 GCP Project ID override
  --p2-project=PROJECT_ID       Explicit Part 2 GCP Project ID override
  --p3-project=PROJECT_ID       Explicit Part 3 GCP Project ID override
  --projects=ID1[,ID2,...]      Comma-separated list of 1 or more arbitrary GCP Project IDs
  --account=EMAIL               Explicit gcloud account override (auto-disables Cloudtop mTLS for *.altostrat.com)
  --force-relink                Re-link billing even on projects that already report billingEnabled=true
  --enable-apis                 Also activate required Part 1/2/3 billable APIs (compute, dataproc, biglake, etc.)
  --include-composer            When used with --enable-apis, also enable composer.googleapis.com on Parts 2 & 3
  -y, --yes                     Skip interactive confirmation prompt
  -h, --help                    Show this help message

${BOLD}EXAMPLES:${NC}
  # 1. Safe read-only check of your 3 lab projects (no changes)
  bash lab-packs/enable_lab_billing.sh --p1-project=<P1> --p2-project=<P2> --p3-project=<P3> --dry-run

  # 2. CE Self-Service fix (auto-detects open Argolis billing; tries the next account on quota errors)
  bash lab-packs/enable_lab_billing.sh --p1-project=<P1> --p2-project=<P2> --p3-project=<P3> -y

  # 3. Same, and also re-enable the billable lab APIs if an earlier deployment failed before billing
  bash lab-packs/enable_lab_billing.sh --p1-project=<P1> --p2-project=<P2> --p3-project=<P3> --enable-apis -y

  # 4. Instructor-assisted rescue with an explicit billing account and Argolis gcloud identity
  ./scripts/enable_lab_billing.sh \\
    --ldap=jane-ce \\
    --billing-account=01A2B3-4C5D6E-7F8A9B \\
    --account=admin@<your-argolis-org>.altostrat.com
EOF
  exit 0
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run|--check)
      DRY_RUN=true
      shift
      ;;
    --billing-account=*)
      BILLING_ACCOUNT="${1#*=}"
      shift
      ;;
    --billing-account)
      BILLING_ACCOUNT="${2:-}"
      shift 2
      ;;
    --ldap=*)
      TARGET_LDAP="${1#*=}"
      shift
      ;;
    --ldap)
      TARGET_LDAP="${2:-}"
      shift 2
      ;;
    --p1-project=*)
      P1_PROJECT="${1#*=}"
      shift
      ;;
    --p1-project)
      P1_PROJECT="${2:-}"
      shift 2
      ;;
    --p2-project=*)
      P2_PROJECT="${1#*=}"
      shift
      ;;
    --p2-project)
      P2_PROJECT="${2:-}"
      shift 2
      ;;
    --p3-project=*)
      P3_PROJECT="${1#*=}"
      shift
      ;;
    --p3-project)
      P3_PROJECT="${2:-}"
      shift 2
      ;;
    --projects=*)
      CUSTOM_PROJECTS="${1#*=}"
      shift
      ;;
    --projects)
      CUSTOM_PROJECTS="${2:-}"
      shift 2
      ;;
    --account=*|--gcp-account=*)
      ACCOUNT_OVERRIDE="${1#*=}"
      shift
      ;;
    --account|--gcp-account)
      ACCOUNT_OVERRIDE="${2:-}"
      shift 2
      ;;
    --force-relink)
      FORCE_RELINK=true
      shift
      ;;
    --enable-apis)
      ENABLE_APIS=true
      shift
      ;;
    --include-composer)
      INCLUDE_COMPOSER=true
      shift
      ;;
    -y|--yes)
      SKIP_CONFIRM=true
      shift
      ;;
    -h|--help)
      usage
      ;;
    *)
      echo -e "${RED}[ERROR] Unknown option: $1${NC}" >&2
      echo -e "Run with ${BOLD}--help${NC} for usage examples." >&2
      exit 1
      ;;
  esac
done

normalize_billing_id() {
  local raw="${1:-}"
  raw="$(echo "${raw}" | tr -d '[:space:]')"
  raw="${raw#billingAccounts/}"
  echo "${raw}"
}

BILLING_ACCOUNT="$(normalize_billing_id "${BILLING_ACCOUNT}")"

# ------------------------------------------------------------------------------
# 1. Validate CLI Tooling, Active gcloud Account & Argolis Cloudtop mTLS Guard
# ------------------------------------------------------------------------------
if ! command -v gcloud &>/dev/null; then
  echo -e "${RED}[ERROR] 'gcloud' CLI is not installed or not in PATH.${NC}" >&2
  exit 1
fi
if ! command -v python3 &>/dev/null; then
  echo -e "${RED}[ERROR] 'python3' is required for JSON parsing but was not found in PATH.${NC}" >&2
  exit 1
fi

if [[ -n "${ACCOUNT_OVERRIDE}" ]]; then
  ACTIVE_ACCOUNT="${ACCOUNT_OVERRIDE}"
  export CLOUDSDK_CORE_ACCOUNT="${ACTIVE_ACCOUNT}"
else
  ACTIVE_ACCOUNT="$(gcloud config get-value account 2>/dev/null | tr -d '[:space:]' || true)"
  if [[ -z "${ACTIVE_ACCOUNT}" || "${ACTIVE_ACCOUNT}" == "(unset)" ]]; then
    ACTIVE_ACCOUNT="$(gcloud auth list --filter="status:ACTIVE" --format="value(account)" 2>/dev/null | head -n 1 | tr -d '[:space:]' || true)"
  fi
fi

if [[ -z "${ACTIVE_ACCOUNT}" || "${ACTIVE_ACCOUNT}" == "(unset)" ]]; then
  echo -e "${RED}[ERROR] No active gcloud authenticated account detected.${NC}" >&2
  echo -e "Please authenticate first: ${BOLD}gcloud auth login${NC}" >&2
  exit 1
fi

# Prevent Cloudtop corp client-certificate mTLS conflicts when using *.altostrat.com Argolis identities
ACTIVE_ACCOUNT_LOWER="$(echo "${ACTIVE_ACCOUNT}" | tr '[:upper:]' '[:lower:]')"
if [[ "${ACTIVE_ACCOUNT_LOWER}" == *"altostrat.com"* ]]; then
  export CLOUDSDK_CONTEXT_AWARE_USE_CLIENT_CERTIFICATE="false"
fi

# Detect any secondary authenticated *.altostrat.com account in case user is currently on @google.com
ALT_ARGOLIS_ACCOUNT=""
if [[ "${ACTIVE_ACCOUNT_LOWER}" != *"altostrat.com"* ]]; then
  ALT_ARGOLIS_ACCOUNT="$(gcloud auth list --format="value(account)" 2>/dev/null | grep -i "altostrat\.com" | head -n 1 | tr -d '[:space:]' || true)"
fi

echo -e "\n${BOLD}${CYAN}================================================================================${NC}"
echo -e "${BOLD}${CYAN}     ACME INC. — L400 LAB BILLING AUDIT & FALLBACK RECOVERY UTILITY             ${NC}"
echo -e "${BOLD}${CYAN}================================================================================${NC}"
echo -e "  • Active gcloud Identity : ${GREEN}${ACTIVE_ACCOUNT}${NC}"
if [[ "${DRY_RUN}" == "true" ]]; then
  echo -e "  • Execution Mode         : ${CYAN}READ-ONLY AUDIT (--dry-run)${NC}"
else
  echo -e "  • Execution Mode         : ${YELLOW}LINK & VERIFY BILLING$( [[ "${ENABLE_APIS}" == "true" ]] && echo " + ENABLE BILLABLE APIS" || true )${NC}"
fi
if [[ -n "${ALT_ARGOLIS_ACCOUNT}" ]]; then
  echo -e "  • Argolis Auth Detected  : ${YELLOW}${ALT_ARGOLIS_ACCOUNT}${NC} (tip: pass ${BOLD}--account=${ALT_ARGOLIS_ACCOUNT}${NC} if targeting Argolis)"
fi

# ------------------------------------------------------------------------------
# 2. Resolve Target Projects (Flags -> .lab-env.json -> .env -> Argolis/Corp LDAP)
# ------------------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

RESOLVED_TARGETS_RAW="$(
  CLI_P1="${P1_PROJECT}" \
  CLI_P2="${P2_PROJECT}" \
  CLI_P3="${P3_PROJECT}" \
  CLI_CUSTOM="${CUSTOM_PROJECTS}" \
  CLI_LDAP="${TARGET_LDAP}" \
  ACTIVE_ACC="${ACTIVE_ACCOUNT}" \
  CALLER_PWD="${PWD}" \
  SCRIPT_LOC="${SCRIPT_DIR}" \
  python3 -c '
import json, os, pathlib, re, sys

def extract_ldap(acc: str) -> str:
    acc = (acc or "").strip().lower()
    if "@" not in acc:
        base = acc
    else:
        user, domain = acc.split("@", 1)
        if "altostrat.com" in domain:
            parts = domain.split(".")
            base = parts[0] if parts[0] != "altostrat" else user
        else:
            base = user
    cleaned = re.sub(r"[^a-z0-9-]+", "-", base).strip("-")
    return cleaned or "ce-user"

def cap30(proj: str) -> str:
    return (proj or "").strip()[:30].rstrip("-")

custom_raw = os.environ.get("CLI_CUSTOM", "").strip()
if custom_raw:
    items = [p.strip() for p in custom_raw.split(",") if p.strip()]
    for idx, pid in enumerate(items, 1):
        print(f"Proj {idx}|custom|{pid}")
    sys.exit(0)

p1 = os.environ.get("CLI_P1", "").strip()
p2 = os.environ.get("CLI_P2", "").strip()
p3 = os.environ.get("CLI_P3", "").strip()
cli_ldap = os.environ.get("CLI_LDAP", "").strip()

if cli_ldap:
    ldap = extract_ldap(cli_ldap)
    p1 = p1 or cap30(f"l400-agentic-de-p1-{ldap}")
    p2 = p2 or cap30(f"l400-agentic-de-p2-{ldap}")
    p3 = p3 or cap30(f"l400-agentic-de-p3-{ldap}")
else:
    cwd = pathlib.Path(os.environ.get("CALLER_PWD", "."))
    sdir = pathlib.Path(os.environ.get("SCRIPT_LOC", "."))
    repo_root = sdir.parent

    # Only read workspace manifests from non-portal student workspaces (or explicit caller CWD)
    manifest_dirs = [cwd]
    if not (repo_root / "app" / "main.py").exists():
        manifest_dirs.append(repo_root)

    seen = set()
    for base in manifest_dirs:
        for rel in ("lab-packs/.lab-env.json", ".lab-env.json"):
            cand = (base / rel).resolve()
            if cand in seen or not cand.is_file():
                continue
            seen.add(cand)
            # Skip instructor repo manifests if caller CWD happens to be the portal repo
            if (cand.parent.parent / "app" / "main.py").exists() or (cand.parent / "app" / "main.py").exists():
                continue
            try:
                data = json.loads(cand.read_text(encoding="utf-8"))
                if isinstance(data, dict):
                    p1 = p1 or str(data.get("p1_project") or "").strip()
                    p2 = p2 or str(data.get("p2_project") or "").strip()
                    p3 = p3 or str(data.get("p3_project") or "").strip()
            except Exception:
                pass

        env_cand = (base / ".env").resolve()
        if env_cand not in seen and env_cand.is_file() and not (base / "app" / "main.py").exists():
            seen.add(env_cand)
            try:
                for raw_ln in env_cand.read_text(encoding="utf-8").splitlines():
                    ln = raw_ln.strip()
                    if not ln or ln.startswith("#") or "=" not in ln:
                        continue
                    if ln.startswith("export "):
                        ln = ln[7:].strip()
                    k, v = ln.split("=", 1)
                    k = k.strip()
                    v = v.strip().strip(chr(39) + chr(34))
                    if "your-gcp-project-id" in v or not v:
                        continue
                    if k == "P1_PROJECT_ID" and not p1:
                        p1 = v
                    elif k == "P2_PROJECT_ID" and not p2:
                        p2 = v
                    elif k == "P3_PROJECT_ID" and not p3:
                        p3 = v
            except Exception:
                pass

    ldap = extract_ldap(os.environ.get("ACTIVE_ACC", ""))
    p1 = p1 or cap30(f"l400-agentic-de-p1-{ldap}")
    p2 = p2 or cap30(f"l400-agentic-de-p2-{ldap}")
    p3 = p3 or cap30(f"l400-agentic-de-p3-{ldap}")

print(f"Part 1|part1|{p1}")
print(f"Part 2|part2|{p2}")
print(f"Part 3|part3|{p3}")
'
)"

declare -a TARGET_LABELS=()
declare -a TARGET_KINDS=()
declare -a TARGET_PROJECTS=()

while IFS='|' read -r lbl knd prj; do
  [[ -z "${prj}" ]] && continue
  TARGET_LABELS+=("${lbl}")
  TARGET_KINDS+=("${knd}")
  TARGET_PROJECTS+=("${prj}")
done <<< "${RESOLVED_TARGETS_RAW}"

if [[ "${#TARGET_PROJECTS[@]}" -eq 0 ]]; then
  echo -e "${RED}[ERROR] Could not resolve any target GCP Project IDs.${NC}" >&2
  exit 1
fi

# ------------------------------------------------------------------------------
# Helper: Inspect Project Lifecycle & Cloud Billing Status
# Outputs: LIFECYCLE|BILLING_ENABLED(true/false)|BILLING_ACCOUNT_ID|DETAIL
# ------------------------------------------------------------------------------
extract_short_err() {
  local err_file="$1"
  ERR_FILE="${err_file}" python3 -c '
import os, pathlib
p = pathlib.Path(os.environ["ERR_FILE"])
if not p.is_file():
    print("")
    raise SystemExit(0)
lines = [ln.strip() for ln in p.read_text(encoding="utf-8", errors="replace").splitlines() if ln.strip()]
non_warn = [ln for ln in lines if not ln.startswith("WARNING:")]
pool = non_warn or lines
prio = [ln for ln in pool if any(tok in ln for tok in ("ERROR", "PERMISSION_DENIED", "NOT_FOUND", "FAILED_PRECONDITION", "RESOURCE_EXHAUSTED"))]
chosen = prio[-1] if prio else (pool[-1] if pool else "")
print(chosen.replace("|", "/")[:180])
'
}

inspect_project_billing() {
  local proj="$1"
  local proj_json=""
  local bill_json=""
  local err_msg=""

  if ! proj_json="$(gcloud projects describe "${proj}" --format=json 2>/tmp/l400_bill_err.$$ )"; then
    err_msg="$(extract_short_err "/tmp/l400_bill_err.$$")"
    rm -f "/tmp/l400_bill_err.$$"
    echo "MISSING_OR_DENIED|false|-|${err_msg:-Project not found or permission denied}"
    return 0
  fi
  rm -f "/tmp/l400_bill_err.$$"

  local lifecycle
  lifecycle="$(PROJ_JSON="${proj_json}" python3 -c '
import json, os
try:
    d = json.loads(os.environ["PROJ_JSON"])
    print(d.get("lifecycleState", "UNKNOWN"))
except Exception:
    print("UNKNOWN")
')"

  if [[ "${lifecycle}" != "ACTIVE" ]]; then
    echo "${lifecycle}|false|-|Project lifecycleState is ${lifecycle}"
    return 0
  fi

  if ! bill_json="$(gcloud billing projects describe "${proj}" --format=json 2>/tmp/l400_bill_err.$$ )"; then
    err_msg="$(extract_short_err "/tmp/l400_bill_err.$$")"
    rm -f "/tmp/l400_bill_err.$$"
    echo "ACTIVE|false|-|${err_msg:-Unable to read billing info}"
    return 0
  fi
  rm -f "/tmp/l400_bill_err.$$"

  BILL_JSON="${bill_json}" python3 -c '
import json, os
try:
    d = json.loads(os.environ["BILL_JSON"])
    enabled = bool(d.get("billingEnabled", False))
    acct = str(d.get("billingAccountName") or "").strip()
    if acct.startswith("billingAccounts/"):
        acct = acct[len("billingAccounts/"):]
    en_str = "true" if enabled else "false"
    acct_str = acct if acct else "-"
    print(f"ACTIVE|{en_str}|{acct_str}|OK")
except Exception as exc:
    print(f"ACTIVE|false|-|Parse error: {exc}")
'
}

print_audit_header() {
  echo ""
  printf "  ${BOLD}%-8s | %-32s | %-18s | %-16s | %-24s${NC}\n" "TARGET" "GCP PROJECT ID" "LIFECYCLE" "BILLING ENABLED" "BILLING ACCOUNT"
  echo -e "  ---------+----------------------------------+--------------------+------------------+-------------------------"
}

print_audit_row() {
  local lbl="$1"
  local prj="$2"
  local life="$3"
  local ben="$4"
  local bacct="$5"

  local life_pad=""
  printf -v life_pad "%-18s" "${life:0:18}"
  local life_disp=""
  local ben_disp=""
  if [[ "${life}" == "ACTIVE" ]]; then
    life_disp="${GREEN}${life_pad}${NC}"
  else
    life_disp="${RED}${life_pad}${NC}"
  fi

  if [[ "${ben}" == "true" ]]; then
    ben_disp="${GREEN}✔ YES (true)    ${NC}"
  else
    ben_disp="${RED}✗ NO  (false)   ${NC}"
  fi

  printf "  %-8s | %-32s | %b | %b | %-24s\n" "${lbl}" "${prj}" "${life_disp}" "${ben_disp}" "${bacct}"
}

# ------------------------------------------------------------------------------
# 3. Pre-Flight Billing Audit Across All Target Projects
# ------------------------------------------------------------------------------
echo -e "\n${BOLD}[1/4] Auditing Project Lifecycle & Billing Status...${NC}"

declare -a INITIAL_LIFECYCLE=()
declare -a INITIAL_ENABLED=()
declare -a INITIAL_ACCT=()
declare -a INITIAL_DETAIL=()

NEEDS_LINK_COUNT=0
MISSING_PROJ_COUNT=0

print_audit_header
for i in "${!TARGET_PROJECTS[@]}"; do
  lbl="${TARGET_LABELS[$i]}"
  prj="${TARGET_PROJECTS[$i]}"
  IFS='|' read -r life ben bacct det <<< "$(inspect_project_billing "${prj}")"
  INITIAL_LIFECYCLE+=("${life}")
  INITIAL_ENABLED+=("${ben}")
  INITIAL_ACCT+=("${bacct}")
  INITIAL_DETAIL+=("${det}")

  print_audit_row "${lbl}" "${prj}" "${life}" "${ben}" "${bacct}"

  if [[ "${life}" != "ACTIVE" ]]; then
    MISSING_PROJ_COUNT=$((MISSING_PROJ_COUNT + 1))
  elif [[ "${ben}" != "true" || "${FORCE_RELINK}" == "true" ]]; then
    NEEDS_LINK_COUNT=$((NEEDS_LINK_COUNT + 1))
  fi
done
echo ""

if [[ "${MISSING_PROJ_COUNT}" -gt 0 ]]; then
  echo -e "${YELLOW}  ⚠ Note: ${MISSING_PROJ_COUNT} project(s) could not be accessed or do not exist yet under '${ACTIVE_ACCOUNT}'.${NC}"
  for i in "${!TARGET_PROJECTS[@]}"; do
    if [[ "${INITIAL_LIFECYCLE[$i]}" != "ACTIVE" ]]; then
      echo -e "    - ${BOLD}${TARGET_PROJECTS[$i]}${NC}: ${INITIAL_DETAIL[$i]}"
    fi
  done
  if [[ -n "${ALT_ARGOLIS_ACCOUNT}" ]]; then
    echo -e "    ${CYAN}Tip: Your active account is '${ACTIVE_ACCOUNT}', while '${ALT_ARGOLIS_ACCOUNT}' is also logged in.${NC}"
    echo -e "    ${CYAN}Try re-running with: --account=${ALT_ARGOLIS_ACCOUNT}${NC}"
  fi
  echo ""
fi

if [[ "${DRY_RUN}" == "true" ]]; then
  if [[ "${MISSING_PROJ_COUNT}" -eq 0 && "${NEEDS_LINK_COUNT}" -eq 0 ]]; then
    echo -e "${BOLD}${GREEN}✔ DRY-RUN PASS: All ${#TARGET_PROJECTS[@]} target project(s) are ACTIVE with billingEnabled=true.${NC}\n"
    exit 0
  else
    echo -e "${BOLD}${YELLOW}⚠ DRY-RUN ACTION NEEDED: ${NEEDS_LINK_COUNT} unbilled project(s), ${MISSING_PROJ_COUNT} missing/inaccessible project(s).${NC}"
    echo -e "  Re-run without ${BOLD}--dry-run${NC} to link an open billing account.\n"
    exit 2
  fi
fi

# ------------------------------------------------------------------------------
# 4. Discover & Link Open Billing Account(s) Where Needed
# ------------------------------------------------------------------------------
if [[ "${NEEDS_LINK_COUNT}" -eq 0 && "${MISSING_PROJ_COUNT}" -eq 0 ]]; then
  echo -e "${GREEN}✔ All ${#TARGET_PROJECTS[@]} target project(s) already have billingEnabled=true (skipping billing link step).${NC}"
elif [[ "${NEEDS_LINK_COUNT}" -gt 0 ]]; then
  echo -e "${BOLD}[2/4] Resolving Candidate Open Billing Account(s)...${NC}"

  declare -a CANDIDATE_BILLING_IDS=()
  declare -a CANDIDATE_BILLING_NAMES=()

  if [[ -n "${BILLING_ACCOUNT}" ]]; then
    CANDIDATE_BILLING_IDS+=("${BILLING_ACCOUNT}")
    CANDIDATE_BILLING_NAMES+=("Explicit CLI Override")
    echo -e "  • Using explicit billing account: ${CYAN}${BILLING_ACCOUNT}${NC}"
  else
    OPEN_ACCOUNTS_RAW="$(
      gcloud billing accounts list --filter="open=true" --format=json 2>/dev/null | python3 -c '
import json, sys
try:
    items = json.load(sys.stdin)
    for it in items:
        if not isinstance(it, dict) or not it.get("open", False):
            continue
        name = str(it.get("name") or "").strip()
        if name.startswith("billingAccounts/"):
            name = name[len("billingAccounts/"):]
        disp = str(it.get("displayName") or "Open Billing Account").replace("|", "/")
        if name:
            print(f"{name}|{disp}")
except Exception:
    pass
' || true
    )"

    while IFS='|' read -r bid bname; do
      [[ -z "${bid}" ]] && continue
      CANDIDATE_BILLING_IDS+=("${bid}")
      CANDIDATE_BILLING_NAMES+=("${bname}")
    done <<< "${OPEN_ACCOUNTS_RAW}"

    if [[ "${#CANDIDATE_BILLING_IDS[@]}" -eq 0 ]]; then
      echo -e "${RED}[ERROR] No open Cloud Billing accounts (open=true) found for '${ACTIVE_ACCOUNT}'.${NC}" >&2
      if [[ -n "${ALT_ARGOLIS_ACCOUNT}" ]]; then
        echo -e "${YELLOW}  • Detected authenticated Argolis account '${ALT_ARGOLIS_ACCOUNT}'. Re-run with:${NC}" >&2
        echo -e "    ${BOLD}$0 --account=${ALT_ARGOLIS_ACCOUNT}${NC}" >&2
      else
        echo -e "${YELLOW}  • Verify you have Billing Account User / Administrator access in Cloud Console (https://console.cloud.google.com/billing),${NC}" >&2
        echo -e "${YELLOW}    or pass --billing-account=01XXXX-XXXXXX-XXXXXX explicitly.${NC}" >&2
      fi
      exit 1
    fi

    echo -e "  • Discovered ${GREEN}${#CANDIDATE_BILLING_IDS[@]}${NC} open billing account(s):"
    for idx in "${!CANDIDATE_BILLING_IDS[@]}"; do
      echo -e "    [$((idx + 1))] ${CYAN}${CANDIDATE_BILLING_IDS[$idx]}${NC} (${CANDIDATE_BILLING_NAMES[$idx]})"
    done
  fi

  if [[ "${SKIP_CONFIRM}" != "true" ]]; then
    echo ""
    read -r -p "Link open billing account to ${NEEDS_LINK_COUNT} target project(s)? [Y/n] " confirm_resp
    confirm_resp="${confirm_resp:-Y}"
    if [[ ! "${confirm_resp}" =~ ^([yY][eE][sS]|[yY])$ ]]; then
      echo -e "${YELLOW}Cancelled by user — no changes were made.${NC}"
      exit 0
    fi
  fi

  echo -e "\n${BOLD}[3/4] Linking Billing & Verifying billingEnabled=true...${NC}"
  QUOTA_HIT_ACCT=""

  for i in "${!TARGET_PROJECTS[@]}"; do
    lbl="${TARGET_LABELS[$i]}"
    prj="${TARGET_PROJECTS[$i]}"

    if [[ "${INITIAL_LIFECYCLE[$i]}" != "ACTIVE" ]]; then
      echo -e "  • [${lbl}] ${YELLOW}Skipping '${prj}' (project is not ACTIVE).${NC}"
      continue
    fi
    if [[ "${INITIAL_ENABLED[$i]}" == "true" && "${FORCE_RELINK}" != "true" ]]; then
      echo -e "  • [${lbl}] ${GREEN}✔ '${prj}' already linked to ${INITIAL_ACCT[$i]}.${NC}"
      continue
    fi

    linked_ok=false
    for b_idx in "${!CANDIDATE_BILLING_IDS[@]}"; do
      cand_id="${CANDIDATE_BILLING_IDS[$b_idx]}"
      cand_name="${CANDIDATE_BILLING_NAMES[$b_idx]}"
      echo -e "  • [${lbl}] Linking ${BOLD}${prj}${NC} -> ${CYAN}${cand_id}${NC} (${cand_name})..."

      if gcloud billing projects link "${prj}" --billing-account="${cand_id}" --quiet >/dev/null 2>/tmp/l400_link_err.$$; then
        rm -f "/tmp/l400_link_err.$$"
        # Poll up to 3 attempts for billingEnabled=true propagation
        for poll_try in 1 2 3; do
          IFS='|' read -r _p_life p_ben p_acct _p_det <<< "$(inspect_project_billing "${prj}")"
          if [[ "${p_ben}" == "true" ]]; then
            echo -e "    ${GREEN}✔ Verified billingEnabled=true on '${prj}' (account: ${p_acct}).${NC}"
            linked_ok=true
            break
          fi
          sleep 3
        done
        if [[ "${linked_ok}" == "true" ]]; then
          break
        else
          echo -e "    ${YELLOW}⚠ Link command succeeded on '${prj}', but billingEnabled has not yet reported true.${NC}"
        fi
      else
        link_err="$(extract_short_err "/tmp/l400_link_err.$$")"
        rm -f "/tmp/l400_link_err.$$"
        echo -e "    ${YELLOW}⚠ Failed linking '${prj}' to ${cand_id}: ${link_err}${NC}"
        if echo "${link_err}" | grep -Eqi "quota|maximum number of projects|RESOURCE_EXHAUSTED|FAILED_PRECONDITION"; then
          [[ -z "${QUOTA_HIT_ACCT}" ]] && QUOTA_HIT_ACCT="${cand_id}"
          if [[ $((b_idx + 1)) -lt "${#CANDIDATE_BILLING_IDS[@]}" ]]; then
            echo -e "    ${CYAN}↳ Quota reached on ${cand_id}; automatically trying next open billing account...${NC}"
          fi
        fi
      fi
    done

    if [[ "${linked_ok}" != "true" ]]; then
      echo -e "    ${RED}✗ Could not enable billing on '${prj}'.${NC}"
    fi
  done

  if [[ -n "${QUOTA_HIT_ACCT}" ]]; then
    echo -e "\n${YELLOW}${BOLD}  [Argolis Billing Quota Recovery Tip]${NC}"
    echo -e "  Billing account ${CYAN}${QUOTA_HIT_ACCT}${NC} reported a project-attachment quota limit."
    echo -e "  Currently linked projects on ${CYAN}${QUOTA_HIT_ACCT}${NC} (up to 15 shown):"
    gcloud billing projects list --billing-account="${QUOTA_HIT_ACCT}" --limit=15 --format="table(projectId,billingEnabled)" 2>/dev/null | sed 's/^/    /' || true
    echo -e "  To free slots for your 3 L400 projects, unlink any old unused sandbox project:"
    echo -e "    ${BOLD}gcloud billing projects unlink <OLD_UNUSED_PROJECT_ID>${NC}"
    echo -e "  Then re-run this script."
  fi
fi

# ------------------------------------------------------------------------------
# 5. Optional Billable API Activation (--enable-apis)
# ------------------------------------------------------------------------------
enable_apis_for_project() {
  local kind="$1"
  local proj="$2"

  local -a foundation_apis=(
    "cloudresourcemanager.googleapis.com"
    "serviceusage.googleapis.com"
    "iam.googleapis.com"
    "storage.googleapis.com"
    "bigquery.googleapis.com"
    "logging.googleapis.com"
    "monitoring.googleapis.com"
  )

  if [[ "${kind}" == "part3" || "${kind}" == "custom" ]]; then
    foundation_apis+=(
      "bigquerystorage.googleapis.com"
      "biglake.googleapis.com"
      "bigqueryconnection.googleapis.com"
      "dataplex.googleapis.com"
      "datacatalog.googleapis.com"
      "bigquerydatapolicy.googleapis.com"
      "datalineage.googleapis.com"
    )
  fi

  echo -e "    - Enabling foundational APIs (${#foundation_apis[@]}) on ${BOLD}${proj}${NC}..."
  gcloud services enable "${foundation_apis[@]}" --project="${proj}" --quiet

  echo -e "    - Enabling Compute Engine API (compute.googleapis.com) with billing propagation retry..."
  local compute_ok=false
  for attempt in 1 2 3 4 5; do
    if gcloud services enable compute.googleapis.com --project="${proj}" --quiet 2>/dev/null; then
      if gcloud compute regions list --project="${proj}" --limit=1 --quiet &>/dev/null; then
        compute_ok=true
        break
      fi
    fi
    echo -e "      ${YELLOW}[Attempt ${attempt}/5] Waiting 15s for Compute Engine / billing propagation...${NC}"
    sleep 15
  done
  if [[ "${compute_ok}" != "true" ]]; then
    gcloud services enable compute.googleapis.com --project="${proj}" --quiet
  fi

  local -a workload_apis=("dataproc.googleapis.com")
  if [[ "${INCLUDE_COMPOSER}" == "true" && ( "${kind}" == "part2" || "${kind}" == "part3" || "${kind}" == "custom" ) ]]; then
    workload_apis+=("composer.googleapis.com")
  fi

  echo -e "    - Enabling workload APIs (${workload_apis[*]}) on ${BOLD}${proj}${NC}..."
  for attempt in 1 2 3; do
    if gcloud services enable "${workload_apis[@]}" --project="${proj}" --quiet 2>/dev/null; then
      break
    fi
    sleep 10
  done
}

if [[ "${ENABLE_APIS}" == "true" ]]; then
  echo -e "\n${BOLD}[4/4] Activating Required Foundation & Billable APIs (--enable-apis)...${NC}"
  for i in "${!TARGET_PROJECTS[@]}"; do
    lbl="${TARGET_LABELS[$i]}"
    knd="${TARGET_KINDS[$i]}"
    prj="${TARGET_PROJECTS[$i]}"
    IFS='|' read -r cur_life cur_ben _cur_acct _cur_det <<< "$(inspect_project_billing "${prj}")"
    if [[ "${cur_life}" != "ACTIVE" || "${cur_ben}" != "true" ]]; then
      echo -e "  • [${lbl}] ${YELLOW}Skipping API activation on '${prj}' (billingEnabled is not true).${NC}"
      continue
    fi
    echo -e "  • [${lbl}] Activating APIs for ${CYAN}${prj}${NC} (${knd})..."
    enable_apis_for_project "${knd}" "${prj}"
    echo -e "    ${GREEN}✔ APIs active on '${prj}'.${NC}"
  done
else
  echo -e "\n${BOLD}[4/4] Final Billing Verification Summary (pass --enable-apis to also enable APIs)...${NC}"
fi

# ------------------------------------------------------------------------------
# 6. Final Verification Audit Table & Exit Code
# ------------------------------------------------------------------------------
FINAL_FAILURES=0
print_audit_header
for i in "${!TARGET_PROJECTS[@]}"; do
  lbl="${TARGET_LABELS[$i]}"
  prj="${TARGET_PROJECTS[$i]}"
  IFS='|' read -r f_life f_ben f_bacct _f_det <<< "$(inspect_project_billing "${prj}")"
  print_audit_row "${lbl}" "${prj}" "${f_life}" "${f_ben}" "${f_bacct}"
  if [[ "${f_life}" != "ACTIVE" || "${f_ben}" != "true" ]]; then
    FINAL_FAILURES=$((FINAL_FAILURES + 1))
  fi
done
echo ""

# Projects that do not exist yet cannot be linked here; deploy-all-labs.sh creates them.
# Point the CE at the exact --billing-account to pass so creation + linking succeed on the next run.
if [[ "${MISSING_PROJ_COUNT}" -gt 0 ]]; then
  HINT_BILLING_ID="${BILLING_ACCOUNT}"
  if [[ -z "${HINT_BILLING_ID}" ]]; then
    HINT_BILLING_ID="$(gcloud billing accounts list --filter="open=true" --format="value(name)" 2>/dev/null | head -n 1 | sed 's#^billingAccounts/##' | tr -d '[:space:]' || true)"
  fi
  HINT_P_FLAGS=""
  for i in "${!TARGET_PROJECTS[@]}"; do
    case "${TARGET_KINDS[$i]}" in
      part1) HINT_P_FLAGS+=" --p1-project=${TARGET_PROJECTS[$i]}" ;;
      part2) HINT_P_FLAGS+=" --p2-project=${TARGET_PROJECTS[$i]}" ;;
      part3) HINT_P_FLAGS+=" --p3-project=${TARGET_PROJECTS[$i]}" ;;
    esac
  done
  [[ -z "${HINT_P_FLAGS}" ]] && HINT_P_FLAGS=" --p1-project=<P1> --p2-project=<P2> --p3-project=<P3>"
  echo -e "${YELLOW}${BOLD}  [Projects Not Created Yet]${NC}"
  echo -e "  ${MISSING_PROJ_COUNT} project(s) do not exist yet (or are not visible to '${ACTIVE_ACCOUNT}'). Create them by re-running"
  echo -e "  the master provisioner from your repository root with an explicit billing account:"
  echo -e "    ${BOLD}cd lab-packs && ./deploy-all-labs.sh${HINT_P_FLAGS} --region=<REGION> --billing-account=${HINT_BILLING_ID:-<BILLING_ACCOUNT_ID>}${NC}"
  echo ""
fi

if [[ "${FINAL_FAILURES}" -eq 0 ]]; then
  echo -e "${BOLD}${GREEN}🎉 SUCCESS: All ${#TARGET_PROJECTS[@]} target GCP project(s) have active billing enabled!${NC}"
  echo -e "  • If initial lab deployment was interrupted before finishing, re-run ${BOLD}./deploy-all-labs.sh${NC} — it will reuse these billed projects.\n"
  exit 0
else
  echo -e "${BOLD}${RED}✗ INCOMPLETE: ${FINAL_FAILURES} of ${#TARGET_PROJECTS[@]} target GCP project(s) still do not have active billing.${NC}\n"
  exit 2
fi
