# Enrol Users

Enrolls users into course batches via Sunbird Admin Enrol API in parallel.

## Prerequisites

- `curl`
- `jq`
- Access to Sunbird environment (`BASE_URL`)
- Admin service account token (`X_AUTHENTICATED_USER_TOKEN`)

## Configuration

Update the following in `create-user-enrolment.sh` before running:

| Variable | Description |
|---|---|
| `BASE_URL` | Sunbird base URL (e.g. `localhost:9000`) |
| `X_AUTHENTICATED_USER_TOKEN` | Admin Keycloak service account token |
| `USERS_PER_BATCH` | Users to enrol per batch (default: `500`) |
| `PARALLEL` | Concurrent requests (default: `50`) |

## Run

```sh
sh create-user-enrolment.sh user-ids.txt batch-ids-details.csv enrolment-results.csv
```

## Input

| File | Description |
|---|---|
| `user-ids.txt` | One user ID per line |
| `batch-ids-details.csv` | `batchId,courseId,name` (first row is header) |

## Output

| File | Description |
|---|---|
| `enrolment-results.csv` | `userId,courseId,batchId,status` |

## Strategy

Each batch gets exactly `USERS_PER_BATCH` users in round-robin order.

**Example:** 200 batches × 500 users = 100,000 total enrolments

Users cycle round-robin:
- user 1 → batch 1
- user 2 → batch 2
- ...
- user 200 → batch 200
- user 201 → batch 1 again
- ...until each batch has 500 users

## Note

Uses admin enrol API (`/v1/course/admin/enroll`) so no individual user tokens are needed — only the admin service account token.
