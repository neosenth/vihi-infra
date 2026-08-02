output "cluster_id" {
  description = "DigitalOcean Kubernetes cluster ID"
  value       = digitalocean_kubernetes_cluster.this.id
}

output "cluster_name" {
  description = "DigitalOcean Kubernetes cluster name"
  value       = digitalocean_kubernetes_cluster.this.name
}

output "cluster_region" {
  description = "DigitalOcean region where the cluster is deployed"
  value       = digitalocean_kubernetes_cluster.this.region
}

output "cluster_endpoint" {
  description = "Kubernetes API endpoint"
  value       = digitalocean_kubernetes_cluster.this.endpoint
}

output "cluster_version" {
  description = "Resolved Kubernetes version"
  value       = digitalocean_kubernetes_cluster.this.version
}

output "kubeconfig_raw" {
  description = "Raw kubeconfig for the cluster"
  value       = digitalocean_kubernetes_cluster.this.kube_config[0].raw_config
  sensitive   = true
}
