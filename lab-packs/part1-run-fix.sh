#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Part 1 Task 3 (Step 3) — Upload & Run Your Fix on Managed Spark Serverless 2.3
# Validates the local working copy and Spark setting, stages the script to GCS,
# and submits the Managed Spark Serverless 2.3 batch.
# ==============================================================================

PROJECT_ID=""
REGION="us-central1"
SPARK_SETTING=""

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
    --region)
      if [[ $# -ge 2 ]]; then
        REGION="$2"
        shift 2
      else
        REGION=""
        shift
      fi
      ;;
    --region=*)
      REGION="${1#*=}"
      shift
      ;;
    --spark-setting)
      if [[ $# -ge 2 ]]; then
        SPARK_SETTING="$2"
        shift 2
      else
        SPARK_SETTING=""
        shift
      fi
      ;;
    --spark-setting=*)
      SPARK_SETTING="${1#*=}"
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

if [ ! -s src/part1/orders_enrichment_fixed.py ]; then
  echo "✗ src/part1/orders_enrichment_fixed.py is missing or empty. Run the Step 1 command and save your changes first."
  exit 1
fi

if [ -f lab-packs/part1-troubleshoot/scripts/orders_enrichment.py ] && cmp -s src/part1/orders_enrichment_fixed.py lab-packs/part1-troubleshoot/scripts/orders_enrichment.py; then
  echo "✗ src/part1/orders_enrichment_fixed.py is still identical to the customer's script. Make the 5 required changes first."
  exit 1
fi

if [[ -z "${SPARK_SETTING}" || "${SPARK_SETTING}" == *TODO* || "${SPARK_SETTING}" != *=* || ! "${SPARK_SETTING}" =~ ^[A-Za-z0-9._-]+=[A-Za-z0-9._-]+$ ]]; then
  echo "✗ The Spark setting is not filled in. Type it in the Step 3 box on the portal (spark.sql.ansi.enabled=<boolean>), click Copy Command, and re-run."
  exit 1
fi

if [[ -z "${PROJECT_ID}" || ! "${PROJECT_ID}" =~ ^[a-z0-9][a-z0-9-]{2,62}$ ]]; then
  echo "✗ Invalid --project-id '${PROJECT_ID}'. Check the Project ID on the portal and re-run."
  exit 1
fi

if [[ -z "${REGION}" || ! "${REGION}" =~ ^[a-z0-9-]+$ ]]; then
  echo "✗ Invalid --region '${REGION}'. Check the Region on the portal and re-run."
  exit 1
fi

echo "+ gcloud storage cp src/part1/orders_enrichment_fixed.py gs://${PROJECT_ID}-lakehouse-warehouse/scripts/orders_enrichment_fixed.py"
gcloud storage cp src/part1/orders_enrichment_fixed.py "gs://${PROJECT_ID}-lakehouse-warehouse/scripts/orders_enrichment_fixed.py"

echo "+ gcloud dataproc batches submit pyspark gs://${PROJECT_ID}-lakehouse-warehouse/scripts/orders_enrichment_fixed.py --project=${PROJECT_ID} --region=${REGION} --version=2.3 --subnet=acme-spark-subnet --service-account=sa-dataproc-serverless@${PROJECT_ID}.iam.gserviceaccount.com --properties=\"dataproc.tier=premium,spark.dataproc.engine=lightningEngine,spark.dataproc.lightningEngine.runtime=native,${SPARK_SETTING},spark.eventLog.enabled=true,spark.eventLog.dir=gs://${PROJECT_ID}-spark-event-logs\" -- gs://${PROJECT_ID}-raw-landing/orders_raw/ gs://${PROJECT_ID}-lakehouse-warehouse"
gcloud dataproc batches submit pyspark "gs://${PROJECT_ID}-lakehouse-warehouse/scripts/orders_enrichment_fixed.py" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --version=2.3 \
  --subnet=acme-spark-subnet \
  --service-account="sa-dataproc-serverless@${PROJECT_ID}.iam.gserviceaccount.com" \
  --properties="dataproc.tier=premium,spark.dataproc.engine=lightningEngine,spark.dataproc.lightningEngine.runtime=native,${SPARK_SETTING},spark.eventLog.enabled=true,spark.eventLog.dir=gs://${PROJECT_ID}-spark-event-logs" \
  -- "gs://${PROJECT_ID}-raw-landing/orders_raw/" "gs://${PROJECT_ID}-lakehouse-warehouse"
