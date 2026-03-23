#!/bin/bash
# Creates course batches via Sunbird Batch Create API in parallel.
# One batch is created per course — 1 course = 1 batch.
#
# Usage:
#   sh create-batch-api.sh <COURSE_IDS_FILE> <OUTPUT_FILE>
#
# Example:
#   sh create-batch-api.sh course-ids.txt batch-ids.txt
#
# Inputs:
#   COURSE_IDS_FILE — one course ID per line (e.g. do_214517955187884032181)
#   OUTPUT_FILE     — file to write created batch IDs
#
# Outputs:
#   <OUTPUT_FILE>            — one batchId per line
#   <OUTPUT_FILE>-details.csv — batchId,courseId,name

# Number of concurrent API requests per batch.
PARALLEL=20

CREATED_FOR="<ORG_ID>"               # Organisation ID
CREATED_BY="<CREATOR_USER_ID>"       # Creator user UUID
ENROLLMENT_TYPE="open"
START_DATE="<START_DATE>"            # e.g. 2026-03-18
END_DATE="<END_DATE>"                # e.g. 2026-05-31

baseUrl="<BASE_URL>"                 # e.g. localhost:9000
userToken="<X_AUTHENTICATED_USER_TOKEN>"   # Admin/creator user token

courseIdsFile="$1"
outputFile="$2"

createBatch() {
	local idx=$1
	local courseId=$2

	local name="Perf Batch ${idx}"

	echo "Creating batch $idx | courseId: $courseId | name: $name"

	local body
	body="{\"request\":{\"courseId\":\"$courseId\",\"name\":\"$name\",\"enrollmentType\":\"$ENROLLMENT_TYPE\",\"startDate\":\"$START_DATE\",\"endDate\":\"$END_DATE\",\"createdBy\":\"$CREATED_BY\",\"createdFor\":[\"$CREATED_FOR\"],\"tandc\":true,\"issueCertificate\":true}}"

	local response
	response=`curl -s --location -X POST \
		http://$baseUrl/v1/course/batch/create \
		-H 'Content-Type: application/json' \
		-H 'x-authenticated-user-token: '$userToken'' \
		-d "$body"`
	echo "Response for batch $idx: $response"

	local batchId
	batchId=`echo "$response" | jq -r '.result.batchId'`
	echo "Batch $idx ID: $batchId"

	echo "$batchId" > /tmp/batch_${idx}.txt
	echo "$batchId,$courseId,$name" > /tmp/batch_detail_${idx}.txt
}

start() {
	if [ ! -f "$courseIdsFile" ]; then
		echo "Error: course IDs file not found: $courseIdsFile"
		exit 1
	fi

	local total=0
	local courseIds=()
	while IFS= read -r line || [ -n "$line" ]; do
		[ -z "$line" ] && continue
		courseIds+=("$line")
		total=$((total + 1))
	done < "$courseIdsFile"

	echo "Starting creation of $total batches with $PARALLEL parallel..."

	local i=0
	local batch=0
	while [ $i -lt $total ]; do
		batch=0
		while [ $batch -lt $PARALLEL ] && [ $i -lt $total ]; do
			local idx=$((i + 1))
			createBatch $idx "${courseIds[$i]}" &
			i=$((i + 1))
			batch=$((batch + 1))
		done
		wait
		echo "Batch done. Up to batch $i..."
	done

	echo ""
	echo "All batches created. Collecting IDs..."

	local detailFile="${outputFile%.txt}-details.csv"
	rm -f "$outputFile"
	rm -f "$detailFile"
	echo "batchId,courseId,name" > "$detailFile"

	local j=1
	while [ $j -le $total ]; do
		if [ -f /tmp/batch_${j}.txt ]; then
			cat /tmp/batch_${j}.txt >> "$outputFile"
			rm -f /tmp/batch_${j}.txt
		fi
		if [ -f /tmp/batch_detail_${j}.txt ]; then
			cat /tmp/batch_detail_${j}.txt >> "$detailFile"
			rm -f /tmp/batch_detail_${j}.txt
		fi
		j=$((j + 1))
	done

	echo "Done. $total batches created."
	echo "Batch IDs written to: $outputFile"
	echo "Batch details written to: $detailFile"
}

start
