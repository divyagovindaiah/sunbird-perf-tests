#!/bin/bash
# Enrolls users into course batches via Sunbird Admin Enrol API in parallel.
#
# Usage:
#   sh create-user-enrolment.sh <USER_IDS_FILE> <BATCH_DETAILS_CSV> <OUTPUT_FILE>
#
# Example:
#   sh create-user-enrolment.sh user-ids.txt batch-ids-details.csv enrolment-results.csv
#
# Inputs:
#   USER_IDS_FILE      — one user ID per line
#   BATCH_DETAILS_CSV  — CSV with columns: batchId,courseId,name (first row is header)
#   OUTPUT_FILE        — file to write enrolment results
#
# Strategy:
#   Each batch gets exactly USERS_PER_BATCH users in round-robin order.
#   e.g. 106 batches × 500 users = 53,000 total enrolments
#   Users cycle round-robin: user 1→batch 1, user 2→batch 2 ... user 106→batch 106,
#   user 107→batch 1 again ... until each batch has USERS_PER_BATCH users.
USERS_PER_BATCH=500

# Number of concurrent API requests per batch.
PARALLEL=50

baseUrl="<BASE_URL>"                         # e.g. localhost:9000
userToken="<X_AUTHENTICATED_USER_TOKEN>"     # Admin service account token (x-authenticated-user-token)

userIdsFile="$1"
batchDetailsFile="$2"
outputFile="$3"

enrolUser() {
	local idx=$1
	local userId=$2
	local courseId=$3
	local batchId=$4

	echo "Enrolling user $idx | userId: $userId | courseId: $courseId | batchId: $batchId"

	local body
	body="{\"request\":{\"courseId\":\"$courseId\",\"userId\":\"$userId\",\"batchId\":\"$batchId\"}}"

	local response
	response=`curl -s --location -X POST \
		http://$baseUrl/v1/course/admin/enroll \
		-H 'Content-Type: application/json' \
		-H 'X-Authenticated-User-Token: '$userToken'' \
		-d "$body"`
	echo "Response for user $idx: $response"

	local status
	status=`echo "$response" | jq -r '.params.status'`
	echo "$userId,$courseId,$batchId,$status" > /tmp/enrol_${idx}.txt
}

start() {
	if [ ! -f "$userIdsFile" ]; then
		echo "Error: user IDs file not found: $userIdsFile"
		exit 1
	fi
	if [ ! -f "$batchDetailsFile" ]; then
		echo "Error: batch details file not found: $batchDetailsFile"
		exit 1
	fi

	# Load user IDs
	local userIds=()
	while IFS= read -r line || [ -n "$line" ]; do
		[ -z "$line" ] && continue
		userIds+=("$line")
	done < "$userIdsFile"
	local totalUsers=${#userIds[@]}

	# Load batch details (skip header)
	local batchIds=()
	local courseIds=()
	while IFS=',' read -r batchId courseId name || [ -n "$batchId" ]; do
		[ "$batchId" = "batchId" ] && continue
		[ -z "$batchId" ] && continue
		batchIds+=("$batchId")
		courseIds+=("$courseId")
	done < "$batchDetailsFile"
	local totalBatches=${#batchIds[@]}

	local totalEnrolments=$((totalBatches * USERS_PER_BATCH))
	echo "Total users: $totalUsers | Total batches: $totalBatches | Users per batch: $USERS_PER_BATCH"
	echo "Total enrolments to create: $totalEnrolments"
	echo "Starting enrolments with $PARALLEL parallel..."

	local i=0
	while [ $i -lt $totalEnrolments ]; do
		local batch=0
		while [ $batch -lt $PARALLEL ] && [ $i -lt $totalEnrolments ]; do
			local idx=$((i + 1))
			local userIdx=$((i % totalUsers))
			local batchIdx=$((i % totalBatches))
			local userId="${userIds[$userIdx]}"
			local batchId="${batchIds[$batchIdx]}"
			local courseId="${courseIds[$batchIdx]}"
			enrolUser $idx "$userId" "$courseId" "$batchId" &
			i=$((i + 1))
			batch=$((batch + 1))
		done
		wait
		echo "Done up to enrolment $i of $totalEnrolments..."
	done

	echo ""
	echo "All enrolments done. Collecting results..."

	rm -f "$outputFile"
	echo "userId,courseId,batchId,status" > "$outputFile"
	local j=1
	while [ $j -le $totalEnrolments ]; do
		if [ -f /tmp/enrol_${j}.txt ]; then
			cat /tmp/enrol_${j}.txt >> "$outputFile"
			rm -f /tmp/enrol_${j}.txt
		fi
		j=$((j + 1))
	done

	echo "Done. $totalEnrolments enrolments created."
	echo "Enrolment results written to: $outputFile"
}

start
