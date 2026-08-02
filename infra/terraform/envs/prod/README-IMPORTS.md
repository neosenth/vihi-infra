# envs/prod — importing the hand-made serverless resources

`SERVERLESS_MIGRATION_PLAN.md` Phase 0 created a handful of resources by hand on
**2026-08-02** so the migration could start before the Terraform existed. Phase 3
then declared those same resources in Terraform. Until they are imported,
`terraform plan` proposes to **create** them and `terraform apply` will fail with
`409 ALREADY_EXISTS` (Artifact Registry / Secret Manager) or silently create
*duplicate* budgets and a *second* Neon project.

**Import first. Apply second.** Nothing here is optional.

| Resource | Created by hand | Terraform address |
|---|---|---|
| Artifact Registry repo `vihi` | yes | `module.gcp_artifact_registry[0].google_artifact_registry_repository.this` |
| Secret `SERVICE_JWT_SECRET` | yes | `module.gcp_cloud_run_app[0].google_secret_manager_secret.app["SERVICE_JWT_SECRET"]` |
| Secret `MEDIA_CDN_AUTH_SECRET` | yes | `module.gcp_cloud_run_app[0].google_secret_manager_secret.app["MEDIA_CDN_AUTH_SECRET"]` |
| Budget `vihi-prod ₹900 alert` | yes | `module.gcp_billing_budgets[0].google_billing_budget.this["low"]` |
| Budget `vihi-prod ₹2200 alert` | yes | `module.gcp_billing_budgets[0].google_billing_budget.this["high"]` |
| Neon project `cool-forest-78656543` | yes | `module.neon_project[0].neon_project.this` |
| Neon databases (15) | yes | `module.neon_project[0].neon_database.this["<db>"]` |
| Everything else (Cloud Run, WIF, scheduler, runtime SA) | **no** | created by `apply` |

Facts these IDs are built from:

```
project id      vihi-prod
project number  647350555190
billing account 01A07F-3F3482-CFC833   (INR — budget "units" are rupees)
region          asia-southeast1
neon project    cool-forest-78656543
neon org        org-old-leaf-49137888
neon branch     br-empty-cell-az39od7v   (default branch "main")
neon owner role neondb_owner
```

---

## Option A — one-shot `terraform import` commands (recommended)

Run from `infra/terraform/envs/prod`. Each command is idempotent in the sense
that re-running it after success fails loudly ("Resource already managed"),
which is the behaviour you want.

### GCP

```bash
terraform import \
  'module.gcp_artifact_registry[0].google_artifact_registry_repository.this' \
  'projects/vihi-prod/locations/asia-southeast1/repositories/vihi'

terraform import \
  'module.gcp_cloud_run_app[0].google_secret_manager_secret.app["SERVICE_JWT_SECRET"]' \
  'projects/vihi-prod/secrets/SERVICE_JWT_SECRET'

terraform import \
  'module.gcp_cloud_run_app[0].google_secret_manager_secret.app["MEDIA_CDN_AUTH_SECRET"]' \
  'projects/vihi-prod/secrets/MEDIA_CDN_AUTH_SECRET'

terraform import \
  'module.gcp_billing_budgets[0].google_billing_budget.this["low"]' \
  'billingAccounts/01A07F-3F3482-CFC833/budgets/808e47f6-1590-4c4e-83b3-261ffe54f44e'

terraform import \
  'module.gcp_billing_budgets[0].google_billing_budget.this["high"]' \
  'billingAccounts/01A07F-3F3482-CFC833/budgets/01dfd9b7-3c17-4726-921f-d7130fabe28d'
```

> `low` = ₹900, `high` = ₹2200. The UUIDs are **not** derivable — they were read
> from `gcloud billing budgets list --billing-account=01A07F-3F3482-CFC833`.
> If the budgets are ever recreated by hand, re-read them from there.

### Neon

Requires `neon_api_key` in `terraform.tfvars` (the module is switched off by
`count` without it, and these addresses will not exist).

```bash
terraform import \
  'module.neon_project[0].neon_project.this' \
  'cool-forest-78656543'

for db in vihi_user_db vihi_admin_db vihi_web_db vihi_video_db vihi_interaction_db \
          vihi_chat_db vihi_content_db vihi_feed_db vihi_feed_ml_db vihi_notification_db \
          vihi_share_link_db vihi_booking_db vihi_ai_db vihi_localization_db vihi_verification_db; do
  terraform import \
    "module.neon_project[0].neon_database.this[\"$db\"]" \
    "cool-forest-78656543/br-empty-cell-az39od7v/$db"
done
```

The exact same list is emitted by the config itself once the Neon module is
active, so it never goes stale:

```bash
terraform output -json neon_import_commands | jq -r '.[]'
```

### Optional: the already-enabled APIs

`google_project_service` create is a no-op against an already-enabled API, so
these imports are cosmetic (they only stop the first plan from listing 7
creates). ID format is `<project>/<service>`:

```bash
for api in run artifactregistry secretmanager cloudscheduler iamcredentials sts billingbudgets; do
  terraform import \
    "module.gcp_project_services[0].google_project_service.this[\"$api.googleapis.com\"]" \
    "vihi-prod/$api.googleapis.com"
done
```

### Verify

```bash
terraform plan
```

Expected after a clean import: **zero changes** for the Artifact Registry repo,
both secrets, both budgets, the Neon project and all 15 databases. Everything
still showing `+ create` is genuinely new (Cloud Run service/job, runtime SA,
scheduler tick, WIF pool/provider/deployer SA) — plus the
`gcp_localization_foundation` resources listed under "Known drift" below.

---

## Option B — `import` blocks

`imports.tf.example` holds the same imports as declarative `import` blocks. It is
kept as `.example` **on purpose**: Terraform re-evaluates import blocks on every
plan, and once a resource is in state the block becomes a hard error
(`Resource already managed by Terraform`). So it is a one-shot tool, not config:

```bash
cp imports.tf.example imports.tf
terraform plan       # review: every entry must say "will be imported", not "created"
terraform apply
rm imports.tf        # REQUIRED — leaving it breaks every later plan
```

Option A is preferred precisely because it has no cleanup step to forget.

---

## Known drift that is *not* an import

`module.gcp_localization_foundation` is drifted, and that is expected. The manual
GKE teardown deleted:

- GCS buckets `vihi-prod-localization-speech-staging`, `vihi-prod-localization-glossary`
- service accounts `localization-server@`, `localization-worker@`
- the two `*-runtime-credentials` Secret Manager secrets

Terraform's refresh already notices ("has been deleted") and the next apply
**recreates** them — which is exactly what Phase 3 needs, since the Cloud Run
runtime SA is granted `storage.objectAdmin` on the staging bucket by name. Do
not import anything here and do not edit that module.

---

## Gaps Terraform cannot close

1. **Secret *values*.** Terraform owns the secret *containers* only —
   `google_secret_manager_secret`, never `google_secret_manager_secret_version`.
   The rotated values from Phase 0.3 live in Secret Manager and nowhere else, so
   they can't leak through state or a saved plan file. A from-zero rebuild
   recreates empty secrets that must be populated out of band:
   ```bash
   printf %s "$VALUE" | gcloud secrets versions add SERVICE_JWT_SECRET --data-file=- --project vihi-prod
   ```
2. **Postgres extensions** (`vector`, `postgis`, `pg_trgm`, `pgcrypto`,
   `uuid-ossp`). No Neon Terraform provider models per-database SQL objects.
   They are applied by the service migrations / the `vihi-migrate` job.
3. **The `neondb` default database.** Neon creates it with the project; it is
   deliberately not in `neon_databases` (it is unused by vihi). Adding it would
   mean two resources fighting over one object.
4. **The `neondb_owner` role.** Created implicitly by `neon_project` together
   with the default branch, so it must *not* also be declared as a `neon_role`.
   `neon_roles` stays empty.
5. **The container image.** Terraform references a tag; CI builds and pushes it.
   `ignore_changes` on the container image means the first apply needs an image
   that already exists in Artifact Registry.
