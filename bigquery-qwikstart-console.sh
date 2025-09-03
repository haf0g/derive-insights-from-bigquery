#!/bin/bash

# Set your project ID (optional if already set in Cloud Shell)
PROJECT_ID=$(gcloud config get-value project)
echo "Using project: $PROJECT_ID"

# Query a public dataset
echo "Querying public dataset 'samples.natality'..."
bq query --use_legacy_sql=false \
"
#standardSQL
SELECT
  weight_pounds, state, year, gestation_weeks
FROM
  \`bigquery-public-data.samples.natality\`
ORDER BY weight_pounds DESC
LIMIT 10;
"

# Create a new dataset
echo "Creating dataset 'babynames'..."
bq mk babynames

# Load data into a new table from GCS
echo "Loading data into 'babynames.names_2014'..."
bq load --autodetect --source_format=CSV babynames.names_2014 \
gs://spls/gsp072/baby-names/yob2014.txt \
name:string,gender:string,count:integer

# Preview first 5 rows (optional)
echo "Previewing first 5 rows of 'names_2014'..."
bq query --use_legacy_sql=false \
"
#standardSQL
SELECT *
FROM \`babynames.names_2014\`
LIMIT 5;
"

# Query custom dataset: top 5 boys' names
echo "Querying top 5 boys' names..."
bq query --use_legacy_sql=false \
"
#standardSQL
SELECT
  name, count
FROM
  \`babynames.names_2014\`
WHERE
  gender = 'M'
ORDER BY count DESC
LIMIT 5;
"

echo "Lab completed!"
