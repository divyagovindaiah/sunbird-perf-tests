#!/bin/bash
# Creates users via Sunbird User Create API in parallel batches.
#
# Usage:
#   sh create-user-api.sh <OUTPUT_FILE>
#
# Example:
#   sh create-user-api.sh user-ids.txt
#
# Outputs:
#   <OUTPUT_FILE>          — one userId per line
#   <OUTPUT_FILE>-login.csv — userId,userName,email,password

START_IDX=1      # start from perfuser1
END_IDX=10000    # create up to perfuser10000

# Number of concurrent API requests per batch.
# Increase PARALLEL to reduce total time — but don't set too high to avoid overwhelming the server.
#
# Time estimates for 10,000 users (assuming ~2s per API call):
#   PARALLEL=1  → ~5.5 hours  (one by one, sequential)
#   PARALLEL=10 → ~30 mins    (10 users at a time)
#   PARALLEL=50 → ~7 mins     (50 users at a time) [recommended]
PARALLEL=50

CHANNEL="<CHANNEL>"

baseUrl="<BASE_URL>"          # e.g. localhost:9000
apiKey="<API_KEY>"            # Bearer API key (Authorization header)

outputFile="$1"

createUser() {
	local idx=$1

	local firstName="Perf User ${idx}"
	local lastName=""
	local userName="perfuser${idx}"
	local email="perfuser${idx}@yopmail.com"
	local password="Perf${idx}@123"

	echo "Creating user $idx | userName: $userName | email: $email | password: $password"

	local body
	body="{\"request\":{\"firstName\":\"$firstName\",\"lastName\":\"$lastName\",\"email\":\"$email\",\"userName\":\"$userName\",\"password\":\"$password\",\"emailVerified\":true,\"dob\":\"2001\",\"channel\":\"$CHANNEL\",\"roles\":[\"PUBLIC\"]}}"

	local response
	response=`curl -s --location -X POST \
		http://$baseUrl/v1/user/create \
		-H 'Content-Type: application/json' \
		-H 'Authorization: Bearer '$apiKey'' \
		-d "$body"`
	echo "Response for user $idx: $response"

	local userId
	userId=`echo "$response" | jq '.result.userId'`
	userId="${userId%\"}"
	userId="${userId#\"}"
	echo "User $idx ID: $userId"

	echo "$userId" > /tmp/user_${idx}.txt
	echo "$userId,$userName,$email,$password" > /tmp/user_login_${idx}.txt
}

start() {
	local total=`expr $END_IDX - $START_IDX + 1`
	echo "Starting creation of $total users (idx $START_IDX to $END_IDX) with $PARALLEL parallel..."
	local i=$START_IDX
	while [ $i -le $END_IDX ]; do
		local batch=0
		while [ $batch -lt $PARALLEL ] && [ $i -le $END_IDX ]; do
			createUser $i &
			i=`expr $i + 1`
			batch=`expr $batch + 1`
		done
		wait
		echo "Batch done. Up to user $((i-1))..."
	done

	echo ""
	echo "All users created. Collecting IDs..."

	local loginFile="${outputFile%.txt}-login.csv"
	local j=$START_IDX
	rm -f "$outputFile"
	rm -f "$loginFile"
	echo "userId,userName,email,password" > "$loginFile"
	while [ $j -le $END_IDX ]; do
		if [ -f /tmp/user_${j}.txt ]; then
			cat /tmp/user_${j}.txt >> "$outputFile"
			rm -f /tmp/user_${j}.txt
		fi
		if [ -f /tmp/user_login_${j}.txt ]; then
			cat /tmp/user_login_${j}.txt >> "$loginFile"
			rm -f /tmp/user_login_${j}.txt
		fi
		j=`expr $j + 1`
	done

	echo "Done. $total users created."
	echo "User IDs written to: $outputFile"
	echo "Login credentials written to: $loginFile"
}

start
