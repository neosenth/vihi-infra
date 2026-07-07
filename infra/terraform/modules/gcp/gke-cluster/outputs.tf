locals {
  kubeconfig_context = "gke_${var.project_id}_${var.region}_${var.cluster_name}"
}

output "cluster_id" {
  description = "GKE cluster resource ID."
  value       = google_container_cluster.this.id
}

output "cluster_name" {
  description = "GKE cluster name."
  value       = google_container_cluster.this.name
}

output "cluster_region" {
  description = "GCP region where the cluster is deployed."
  value       = google_container_cluster.this.location
}

output "cluster_endpoint" {
  description = "Kubernetes API endpoint."
  value       = google_container_cluster.this.endpoint
  sensitive   = true
}

output "cluster_version" {
  description = "Resolved GKE control-plane version."
  value       = google_container_cluster.this.master_version
}

output "network_name" {
  description = "Dedicated GKE VPC name."
  value       = google_compute_network.cluster.name
}

output "subnet_name" {
  description = "Dedicated GKE subnet name."
  value       = google_compute_subnetwork.cluster.name
}

output "node_pool_name" {
  description = "GKE worker node pool name."
  value       = google_container_node_pool.workers.name
}

output "node_service_account_email" {
  description = "GKE node service account email."
  value       = google_service_account.nodes.email
}

output "gcloud_get_credentials_command" {
  description = "Command to configure kubectl credentials for the GKE cluster."
  value       = "gcloud container clusters get-credentials ${google_container_cluster.this.name} --region ${google_container_cluster.this.location} --project ${var.project_id}"
}

output "kubeconfig_raw" {
  description = "Kubeconfig using gke-gcloud-auth-plugin exec authentication."
  value = yamlencode({
    apiVersion      = "v1"
    kind            = "Config"
    current-context = local.kubeconfig_context
    clusters = [
      {
        name = local.kubeconfig_context
        cluster = {
          certificate-authority-data = google_container_cluster.this.master_auth[0].cluster_ca_certificate
          server                     = "https://${google_container_cluster.this.endpoint}"
        }
      }
    ]
    contexts = [
      {
        name = local.kubeconfig_context
        context = {
          cluster = local.kubeconfig_context
          user    = local.kubeconfig_context
        }
      }
    ]
    users = [
      {
        name = local.kubeconfig_context
        user = {
          exec = {
            apiVersion         = "client.authentication.k8s.io/v1beta1"
            command            = "gke-gcloud-auth-plugin"
            provideClusterInfo = true
            installHint        = "Install gke-gcloud-auth-plugin with: gcloud components install gke-gcloud-auth-plugin"
          }
        }
      }
    ]
  })
  sensitive = true
}
