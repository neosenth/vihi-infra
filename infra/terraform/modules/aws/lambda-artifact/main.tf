terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

locals {
  tracked_files = sort([
    for file in fileset(var.source_dir, var.source_glob) : file
    if file != var.artifact_filename &&
    file != "bootstrap" &&
    !startswith(file, ".git/")
  ])
  source_hash   = sha256(join("", [for file in local.tracked_files : filesha256("${var.source_dir}/${file}")]))
  artifact_path = "${var.source_dir}/${var.artifact_filename}"
}

resource "terraform_data" "build" {
  triggers_replace = [
    local.source_hash,
    var.build_command,
    var.source_dir,
  ]

  provisioner "local-exec" {
    working_dir = var.source_dir
    interpreter = ["/bin/bash", "-c"]
    command     = "set -euo pipefail; ${var.build_command}"
  }
}

resource "aws_s3_object" "artifact" {
  bucket       = var.bucket_name
  key          = var.object_key
  source       = local.artifact_path
  content_type = "application/zip"

  metadata = {
    build_hash = local.source_hash
  }

  depends_on = [terraform_data.build]
}
