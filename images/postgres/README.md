# Custom Postgres Image (CloudNativePG)

This image extends the CloudNativePG PostgreSQL base image with:

- `timescaledb`
- `pgvector`
- `postgis`

## Build and Push

Default publish target for this repo:

- `codesark/postgresql-hybrid-17:latest`
- `codesark/postgresql-hybrid-17:<versioned-tag>`

```bash
./infra/images/postgres/build-push.sh
```

Then update `imageName` in:

- `k8s/data/postgres/base/cluster.yaml`

## Notes

- Keep the final runtime user as UID `26` (`postgres`) for CloudNativePG compatibility.
- Script pushes both `latest` and a versioned tag by default.
