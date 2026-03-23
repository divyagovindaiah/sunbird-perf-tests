# Create Users

Creates 10,000 perf test users via Sunbird User Create API.

## Prerequisites

- `curl`
- `jq`
- Access to Sunbird environment (`BASE_URL`)
- API key (`API_KEY`)

## Configuration

Update the following in `create-user-api.sh` before running:

| Variable | Description |
|---|---|
| `BASE_URL` | Sunbird base URL (e.g. `localhost:9000`) |
| `API_KEY` | Bearer API key for `Authorization` header |
| `CHANNEL` | Sunbird channel (e.g. `sunbird`) |
| `START_IDX` | Start index (default: `1`) |
| `END_IDX` | End index (default: `10000`) |
| `PARALLEL` | Concurrent requests (default: `50`) |

## Run

```sh
sh create-user-api.sh user-ids.txt
```

## Output

| File | Description |
|---|---|
| `user-ids.txt` | One userId per line |
| `user-ids-login.csv` | `userId,userName,email,password` |

## User Pattern

| Field | Pattern | Example |
|---|---|---|
| `firstName` | `Perf User {n}` | `Perf User 1` |
| `userName` | `perfuser{n}` | `perfuser1` |
| `email` | `perfuser{n}@yopmail.com` | `perfuser1@yopmail.com` |
| `password` | `Perf{n}@123` | `Perf1@123` |

## Time Estimate

| PARALLEL | Time for 10,000 users |
|---|---|
| 1 | ~5.5 hours |
| 10 | ~30 mins |
| 50 | ~7 mins (recommended) |
