# Prod Terraform Environment (Cloud Run + Video Pipeline)

This environment provisions:

- **Serverless platform** (`SERVERLESS_MIGRATION_PLAN.md` Phase 3): Cloud Run
  service `vihi-app` + job `vihi-migrate` + Cloud Scheduler tick in
  `asia-southeast1`, Artifact Registry, GitHub Actions Workload Identity
  Federation, INR billing budgets, and the Neon Postgres project (15 databases).
- Prod video pipeline resources on AWS + Cloudflare.
- Prod Google Cloud localization resources (Speech staging + glossary buckets).

**GKE is gone.** The cluster was torn down on 2026-08-02 and
`module "gke_cluster"` was removed from both config and state; the surviving
`gke_*` variables only carry shared project/region values. Sections below that
mention `kubectl`, Flux or the platform bootstrap describe the retired topology
and are kept for history until Phase 5 tombstones them.

## Before your first apply: IMPORT

Several resources were created by hand on 2026-08-02 (Artifact Registry repo,
two Secret Manager secrets, two billing budgets, the Neon project and its 15
databases). They are declared in Terraform but **not yet in state** — importing
them is mandatory or the apply fails with `409 ALREADY_EXISTS` / creates
duplicates. Exact commands: **[README-IMPORTS.md](./README-IMPORTS.md)**.

## Serverless-specific notes

- **Cost invariants.** `cloud_run_min_instances = 0`, `cloud_run_max_instances = 1`,
  and CPU throttling between requests (`cpu_idle = true`, hardcoded in
  `modules/gcp/cloud-run-app`). Changing any of these turns a ~$3/mo bill into a
  ~$100+/mo one. The Cloud Scheduler tick is the sanctioned way to give
  background workers CPU.
- **Terraform owns shape, CI owns contents.** The container image is
  `ignore_changes`d so `gcloud run deploy` from GitHub Actions never fights a
  plan. The first apply still needs a real image pushed to Artifact Registry.
- **Secrets.** Terraform manages secret *containers* only, never versions —
  values are written straight into Secret Manager and never enter state or a
  saved plan file (a `tfplan` is a zip of the full state; treat it as secret).
- **Neon.** Requires `neon_api_key` (org API key) in the gitignored
  `terraform.tfvars`. Without it `module.neon_project` is `count = 0` and
  everything else still plans; `DB_HOST` then falls back to `neon_db_host_pooled`.
- Uses the community `kislerdm/neon` provider — there is no first-party Neon
  provider. Extensions (`vector`, `postgis`, …) are not modellable and come from
  the service migrations.

Dev intentionally kept its Hetzner cluster and has since been torn down as well.

## Quick Start

1. Create prod tfvars from the example:
   - `cp terraform.tfvars.example terraform.tfvars`
2. Fill required secrets and IDs:
   - `cloudflare_api_token`
   - `cloudflare_account_id`
   - `cloudflare_zone_id`
   - `gcp_project_id`
   - `aws_video_lambda_environment` secrets (`R2_*`, `SERVICE_JWT_SECRET`)
   - optional `gke_master_authorized_cidr_blocks` if you have stable operator/VPN/CI egress CIDRs
3. Verify the callback target is prod:
   - `aws_video_lambda_environment.GATEWAY_BASE_URL = "https://api.vihi.neosenth.com"`
4. Initialize and review:
   - `terraform init`
   - `terraform plan`
5. Apply:
   - `terraform apply`

## Cluster Access

Use either Terraform's generated kubeconfig:

- `terraform output -raw kubeconfig_raw > kubeconfig.yaml`

Or use Google Cloud credentials directly:

- `terraform output -raw gcloud_get_credentials_command`
- Run the printed `gcloud container clusters get-credentials ...` command.

The generated kubeconfig uses `gke-gcloud-auth-plugin`; install it with:

- `gcloud components install gke-gcloud-auth-plugin`

## Post-Deploy Platform Bootstrap

After the GKE cluster is ready and `kubectl` points at prod:

1. Go to the platform ops repo:
   - `cd ../../../../../B-vihi-platform-ops`
2. Apply secrets:
   - `make secrets ENV=prod`
3. Install platform components:
   - `make install ENV=prod`
4. Verify:
   - `make verify ENV=prod`

## Post-Deploy Checks

- Cluster:
  - `kubectl get nodes`
  - `kubectl get storageclass`
- Gateway:
  - `kubectl get gateway -n networking`
  - `kubectl get svc -n gateway-system`
- Platform:
  - `kubectl get clusters.postgresql.cnpg.io -n data`
  - `kubectl get sts -n cache`
  - `kubectl get sts -n messaging`
  - `kubectl get pods -n flux-system`
- Video pipeline:
  - Upload one test video into `cloudflare_r2_input_bucket_name`.
  - Validate one submit + one finalize flow.
  - Validate outputs in `cloudflare_r2_final_bucket_name`.
  - Validate media serving from `media.prod.vihi.neosenth.com`.
