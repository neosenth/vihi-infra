# vihi-infra

Terraform for everything ViHi runs on, plus the AWS Lambda source and image
assets that Terraform ships.

```
terraform/
  envs/prod/     the only environment — root module, tfvars (gitignored), imports doc
  modules/
    gcp/         cloud-run-app, github-wif, artifact-registry, project-services,
                 billing-budgets, localization-foundation
    aws/         video-orchestrator lambda, MediaConvert queue + job template,
                 S3 staging, Rekognition runtime
    cloudflare/  R2 buckets, Queues, the media-auth Worker, DNS
    neon/        Postgres project + the 15 service databases
lambda/          Go source for the video-orchestrator Lambda
images/          image assets referenced by infrastructure
```

## One state file owns three clouds

`terraform/envs/prod` manages GCP **and** the live Cloudflare/AWS media
pipeline — R2 buckets, Queues, the media Worker, the MediaConvert Lambda. That
pipeline is real, in use, and independent of Cloud Run.

**Never run a full `terraform destroy`.** Always read the plan before applying;
a `-target` is usually the right tool.

`aws login` and `gcloud auth application-default login` must both be current.
The AWS provider validates credentials via STS on *every* operation, so an
expired AWS session blocks even a GCP-only change — with an error that does not
obviously say so.

## What it builds

Prod is one scale-to-zero Cloud Run service (`vihi-app`) fronting Neon
Postgres, with the media/video pipeline on Cloudflare + AWS. See
`SERVERLESS_MIGRATION_PLAN.md` in the workspace root for the shape and the
reasoning; `vihi-platform` holds the application image and the deploy pipeline.

## Rules that are easy to get wrong

- **Secrets never enter state or git.** `terraform.tfvars`, `terraform.tfstate*`
  and `kubeconfig*` are gitignored and must stay so. Terraform owns Secret
  Manager secret *containers*; the values are written out of band. A saved
  `tfplan` once leaked every prod secret into git history — that is why
  `tfplan` is ignored too.
- **Domain mappings need a two-stage apply the first time**:
  `terraform apply -target=google_cloud_run_domain_mapping.app`, then a normal
  apply. The DNS records are derived from the mapping's apply-time output, so a
  cold apply fails with *"Invalid for_each argument … known only after apply"*.
- **Resources created by hand must be imported, not recreated** — see
  `terraform/envs/prod/README-IMPORTS.md`.
- **`cloudflare_r2_bucket` silently no-ops on provider 5.22**: it records the
  bucket in state without creating it, and the failure only surfaces later as
  "R2 bucket not found". Create those via the REST API and import.
- **Recreating the Rekognition runtime rotates its IAM access key**, so Secret
  Manager must be updated or AI face-match fails silently.
