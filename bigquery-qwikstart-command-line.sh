#!/bin/bash
set -e

# GSP071 - BigQuery: Qwik Start - Command Line
# Author: haf0g 

PROJECT_ID=$(gcloud config get-value project)
echo " Using project: $PROJECT_ID"

#  Examine Shakespeare public dataset schema
echo " Examining Shakespeare dataset schema..."
bq show bigquery-public-data:samples.shakespeare

#  Run queries on public dataset
echo " Querying for words containing 'raisin'..."
bq query --use_legacy_sql=false \
'SELECT
   word,
   SUM(word_count) AS count
 FROM
   `bigquery-public-data`.samples.shakespeare
 WHERE
   word LIKE "%raisin%"
 GROUP BY
   word'

echo " Searching for exact word 'huzzah'..."
bq query --use_legacy_sql=false \
'SELECT
   word
 FROM
   `bigquery-public-data`.samples.shakespeare
 WHERE
   word = "huzzah"'

#  Create dataset
echo " Creating dataset 'babynames'..."
bq mk babynames

#  Download and unzip names data
echo " Downloading baby names dataset..."
wget http://www.ssa.gov/OACT/babynames/names.zip
unzip names.zip

#  Load yob2010.txt into BigQuery
echo " Loading data into babynames.names2010..."
bq load babynames.names2010 yob2010.txt \
name:string,gender:string,count:integer

#  Run queries on custom dataset
echo " Top 5 most popular girls names (2010)..."
bq query "SELECT name,count FROM babynames.names2010 WHERE gender = 'F' ORDER BY count DESC LIMIT 5"

echo " Top 5 most unusual boys names (2010)..."
bq query "SELECT name,count FROM babynames.names2010 WHERE gender = 'M' ORDER BY count ASC LIMIT 5"

#  Cleanup
echo " Cleanup is optional"
echo " Waiting 60s before cleanup..."
sleep 60
echo " Removing dataset 'babynames' and all its tables..."S
#bq rm -r -f babynames
echo " = Lab completed successfully!"
