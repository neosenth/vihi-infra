# Prod Terraform Environment (GKE + Video Pipeline)

This environment provisions:

- Google Kubernetes Engine production cluster in `asia-south1`.
- Prod video pipeline resources on AWS + Cloudflare.
- Prod Google Cloud localization resources.

Dev intentionally keeps its Hetzner cluster. Prod intentionally uses GKE, while the cross-cloud service resources stay aligned with dev.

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
