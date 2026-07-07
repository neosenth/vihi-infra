terraform {
  required_providers {
    digitalocean = {
      source = "digitalocean/digitalocean"
    }
  }
}

data "digitalocean_kubernetes_versions" "available" {}

resource "digitalocean_kubernetes_cluster" "this" {
  name    = var.cluster_name
  region  = var.region
  version = data.digitalocean_kubernetes_versions.available.latest_version

  # Lightweight production baseline without control-plane HA.
  ha = false

  tags = concat([
    "env:${var.environment}",
    "project:${var.project_name}",
    "managed-by:terraform"
  ], var.extra_tag_values)

  node_pool {
    name       = var.node_pool_name
    size       = var.node_size
    node_count = var.node_count
    labels = {
      role    = "worker"
      env     = var.environment
      project = var.project_name
    }
  }
}

resource "digitalocean_project_resources" "cluster_binding" {
  project = var.do_project_id
  resources = [
    digitalocean_kubernetes_cluster.this.urn
  ]
}
