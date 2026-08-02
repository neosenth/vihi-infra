# Terraform Layout

Terraform roots are environment-scoped:

- `envs/dev` - development root module with Hetzner Kubernetes
- `envs/prod` - production root module with Google Kubernetes Engine
- `modules` - reusable module library

Run Terraform commands from the root module you are working on:

- core infra: `envs/dev` or `envs/prod`
- localization resources are managed inside `envs/dev` and `envs/prod`
- reusable Google Cloud localization module lives at `modules/gcp/localization-foundation`
