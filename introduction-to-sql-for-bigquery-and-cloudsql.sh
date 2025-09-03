#!/bin/bash
set -e

# 1. Setup environment
# =========================
echo "[INFO] Setting up environment..."

gcloud auth list

export ZONE=$(gcloud compute project-info describe --format="value(commonInstanceMetadata.items[google-compute-default-zone])")
export REGION=$(gcloud compute project-info describe --format="value(commonInstanceMetadata.items[google-compute-default-region])")
gcloud config set compute/region "$REGION"

export PROJECT_ID=$(gcloud info --format='value(config.project)')
export BUCKET_NAME=$PROJECT_ID

echo "[INFO] Project: $PROJECT_ID"
echo "[INFO] Region : $REGION"
echo "[INFO] Zone   : $ZONE"

# 2. Run BigQuery queries
# =========================
echo "[INFO] Running BigQuery queries..."

# Start station counts
bq query --use_legacy_sql=false --format=csv > start_station_data.csv \
'SELECT start_station_name, COUNT(*) AS num
 FROM `bigquery-public-data.london_bicycles.cycle_hire`
 GROUP BY start_station_name
 ORDER BY num DESC'

# End station counts
bq query --use_legacy_sql=false --format=csv > end_station_data.csv \
'SELECT end_station_name, COUNT(*) AS num
 FROM `bigquery-public-data.london_bicycles.cycle_hire`
 GROUP BY end_station_name
 ORDER BY num DESC'

echo "[INFO] CSV files generated: start_station_data.csv, end_station_data.csv"

# 3. Create Cloud Storage bucket & upload
# =========================
echo "[INFO] Creating Cloud Storage bucket..."
gsutil mb -l $REGION gs://$BUCKET_NAME || echo "[WARN] Bucket may already exist"

echo "[INFO] Uploading CSV files to bucket..."
gsutil cp start_station_data.csv gs://$BUCKET_NAME/
gsutil cp end_station_data.csv gs://$BUCKET_NAME/

# 4. Create Cloud SQL instance
# =========================
echo "[INFO] Creating Cloud SQL instance..."
gcloud sql instances create my-demo \
    --database-version=MYSQL_8_0 \
    --tier=db-n1-standard-2 \
    --region=$REGION \
    --root-password=Password \
    --quiet

# 5. Create database inside Cloud SQL
# =========================
echo "[INFO] Creating database inside Cloud SQL..."
gcloud sql databases create bike --instance=my-demo

echo "[INFO] Lab completed successfully!"
echo "[NEXT] Go to Cloud SQL Console → Import CSVs from Cloud Storage into tables (london1 & london2)."
