output "repository_id" {
  description = "Artifact Registry repository ID."
  value       = google_artifact_registry_repository.this.repository_id
}

output "repository_name" {
  description = "Fully qualified Artifact Registry repository resource name."
  value       = google_artifact_registry_repository.this.name
}

output "location" {
  description = "Artifact Registry location."
  value       = google_artifact_registry_repository.this.location
}

output "docker_registry_host" {
  description = "Docker registry host used by `docker login` / `gcloud auth configure-docker`."
  value       = "${google_artifact_registry_repository.this.location}-docker.pkg.dev"
}

output "docker_repository_url" {
  description = "Base image path; append /<image>:<tag>."
  value       = "${google_artifact_registry_repository.this.location}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.this.repository_id}"
}
