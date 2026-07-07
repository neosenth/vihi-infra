# Dev Terraform Environment (Hetzner + Video Pipeline)

This environment provisions:
- Hetzner-based Kubernetes cluster (`1` control-plane + `2` workers) via `kube-hetzner` module.
- Dev video pipeline resources on AWS + Cloudflare (same architecture as prod, isolated names).

## Quick start

1. Create dev tfvars from example:
   - `cp terraform.tfvars.example terraform.tfvars`
2. Fill required secrets:
   - `hcloud_token`
   - `cloudflare_api_token`
   - either `hcloud_ssh_public_key` / `hcloud_ssh_private_key` OR key files (`hcloud-ssh-key.pub` / `hcloud-ssh-key`)
   - `aws_video_lambda_environment` secrets (`R2_*`, `SERVICE_JWT_SECRET`)
3. Verify callback target is dev:
   - `aws_video_lambda_environment.GATEWAY_BASE_URL = "https://api.dev.vihi.neosenth.com"`
4. Run one command that does both phases automatically:
   - `./apply-with-snapshot-bootstrap.sh`
   - Phase 1 ensures MicroOS snapshots exist.
   - Phase 2 applies full cluster + pipeline.

Manual fallback (if needed):
- Phase 1 only:
  - `terraform apply -target=terraform_data.kube_hetzner_microos_snapshots -var='hcloud_enable_cluster=false'`
- Phase 2 full:
  - `terraform apply -var='hcloud_enable_cluster=true'`

## Post-deploy checks

- Cluster:
  - Write kubeconfig: `terraform output -raw kubeconfig_raw > kubeconfig.yaml`
  - Confirm nodes: `kubectl get nodes`.
- Video pipeline:
  - Upload one test video into `cloudflare_r2_input_bucket_name`.
  - Validate one submit + one finalize flow.
  - Validate outputs in `cloudflare_r2_final_bucket_name`.
  - Validate media serving from `media.dev.vihi.neosenth.com`.
