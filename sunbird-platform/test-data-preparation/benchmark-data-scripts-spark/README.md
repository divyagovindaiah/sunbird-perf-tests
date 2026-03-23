# Benchmark Data Scripts

Scripts to create benchmark test data for Sunbird platform API performance testing.

## Overview

| Step | Script | Description |
|---|---|---|
| 1 | `create-users/` | Create 10,000 perf test users via User Create API |
| 2 | `create-batches/` | Create batches for courses via Batch Create API |
| 3 | `enrol-users/` | Enrol users into batches via Admin Enrol API |

## Prerequisites

- `curl`
- `jq`
- Access to Sunbird environment
- API key and admin Keycloak token

## Folder Structure

```
benchmark-data-scripts-spark/
├── README.md
├── create-users/
│   ├── create-user-api.sh
│   └── README.md
├── create-batches/
│   ├── create-batch-api.sh
│   └── README.md
└── enrol-users/
    ├── create-user-enrolment.sh
    └── README.md
```

## Step 1 — Create Users

Creates 10,000 perf test users (`perfuser1` to `perfuser10000`).

```sh
cd create-users
sh create-user-api.sh user-ids.txt
```

Outputs:
- `user-ids.txt` — one userId per line
- `user-ids-login.csv` — `userId,userName,email,password`

See [create-users/README.md](create-users/README.md) for configuration.

## Step 2 — Create Batches

Creates one batch per course (e.g. 200 courses = 200 batches).

```sh
cd create-batches
sh create-batch-api.sh course-ids.txt batch-ids.txt
```

Outputs:
- `batch-ids.txt` — one batchId per line
- `batch-ids-details.csv` — `batchId,courseId,name`

See [create-batches/README.md](create-batches/README.md) for configuration.

## Step 3 — Enrol Users

Enrolls users into batches (500 users per batch, round-robin).

```sh
cd enrol-users
sh create-user-enrolment.sh user-ids.txt batch-ids-details.csv enrolment-results.csv
```

Output:
- `enrolment-results.csv` — `userId,courseId,batchId,status`

See [enrol-users/README.md](enrol-users/README.md) for configuration.

## Target Data

| Entity | Count |
|---|---|
| Users | 10,000 |
| Courses | 200 |
| Batches | 200 (1 per course) |
| Enrolments | 100,000 (500 users × 200 batches) |
