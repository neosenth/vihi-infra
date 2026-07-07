variable "bucket_name" {
  description = "S3 bucket that will store the Lambda artifact"
  type        = string
}

variable "object_key" {
  description = "S3 object key for the Lambda artifact zip"
  type        = string
}

variable "source_dir" {
  description = "Path to Lambda source directory where build command runs"
  type        = string
}

variable "build_command" {
  description = "Command that produces the artifact zip"
  type        = string
  default     = "make zip"
}

variable "artifact_filename" {
  description = "Artifact filename produced by build command"
  type        = string
  default     = "orchestrator.zip"
}

variable "source_glob" {
  description = "Glob pattern used to hash source files and trigger rebuilds"
  type        = string
  default     = "**/*"
}
