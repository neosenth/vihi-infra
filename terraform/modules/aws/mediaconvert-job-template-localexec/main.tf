terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

data "aws_region" "current" {}

data "aws_caller_identity" "current" {}

locals {
  settings_file_path = "${path.module}/templates/job_template_settings.json"
  settings_hash      = filesha256(local.settings_file_path)
}

resource "terraform_data" "upsert_job_template" {
  triggers_replace = [
    var.template_name,
    var.category,
    var.description,
    local.settings_hash,
    var.queue_arn,
    data.aws_region.current.region,
  ]

  provisioner "local-exec" {
    interpreter = ["/bin/bash", "-c"]
    command     = <<-EOT
      set -euo pipefail

      REGION="${data.aws_region.current.region}"
      TEMPLATE_NAME="${var.template_name}"
      SETTINGS_FILE="${local.settings_file_path}"
      CATEGORY="${var.category}"
      DESCRIPTION="${var.description}"
      QUEUE_ARN="${var.queue_arn}"

      ENDPOINT_URL="$(aws mediaconvert describe-endpoints --region "$REGION" --max-results 1 --query 'Endpoints[0].Url' --output text)"

      EXTRA_ARGS=(--settings "file://$SETTINGS_FILE" --category "$CATEGORY" --description "$DESCRIPTION")
      if [ -n "$QUEUE_ARN" ]; then
        EXTRA_ARGS+=(--queue "$QUEUE_ARN")
      fi

      if aws mediaconvert get-job-template --region "$REGION" --endpoint-url "$ENDPOINT_URL" --name "$TEMPLATE_NAME" >/dev/null 2>&1; then
        aws mediaconvert update-job-template \
          --region "$REGION" \
          --endpoint-url "$ENDPOINT_URL" \
          --name "$TEMPLATE_NAME" \
          "$${EXTRA_ARGS[@]}" >/dev/null
      else
        aws mediaconvert create-job-template \
          --region "$REGION" \
          --endpoint-url "$ENDPOINT_URL" \
          --name "$TEMPLATE_NAME" \
          "$${EXTRA_ARGS[@]}" >/dev/null
      fi
    EOT
  }
}
