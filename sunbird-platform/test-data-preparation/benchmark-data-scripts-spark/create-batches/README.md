# Create Batches

Creates course batches via Sunbird Batch Create API. One batch per course.

## Prerequisites

- `curl`
- `jq`
- Access to Sunbird environment (`BASE_URL`)
- Admin/creator user token (`X_AUTHENTICATED_USER_TOKEN`)

## Configuration

Update the following in `create-batch-api.sh` before running:

| Variable | Description |
|---|---|
| `BASE_URL` | Sunbird base URL (e.g. `localhost:9000`) |
| `X_AUTHENTICATED_USER_TOKEN` | Admin/creator Keycloak user token |
| `CREATED_FOR` | Organisation ID |
| `CREATED_BY` | Creator user UUID |
| `START_DATE` | Batch start date (e.g. `2026-03-18`) |
| `END_DATE` | Batch end date (e.g. `2026-05-31`) |
| `PARALLEL` | Concurrent requests (default: `20`) |

## Run

```sh
sh create-batch-api.sh course-ids.txt batch-ids.txt
```

## Input

| File | Description |
|---|---|
| `course-ids.txt` | One course ID per line |

## Output

| File | Description |
|---|---|
| `batch-ids.txt` | One batchId per line |
| `batch-ids-details.csv` | `batchId,courseId,name` |

## Batch Pattern

| Field | Pattern | Example |
|---|---|---|
| `name` | `Perf Batch {n}` | `Perf Batch 1` |
| `enrollmentType` | `open` | `open` |
| `issueCertificate` | `true` | `true` |
