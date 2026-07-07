variable "do_project_id" {
  description = "DigitalOcean project UUID used to bind the cluster"
  type        = string
}

variable "cluster_name" {
  description = "DOKS cluster name"
  type        = string
}

variable "region" {
  description = "DigitalOcean region slug"
  type        = string
}

variable "node_pool_name" {
  description = "Default worker node pool name"
  type        = string
}

variable "node_size" {
  description = "DigitalOcean Droplet size slug for worker nodes"
  type        = string
}

variable "node_count" {
  description = "Number of nodes in the default worker node pool"
  type        = number
}

variable "project_name" {
  description = "Project name for labels and tags"
  type        = string
}

variable "environment" {
  description = "Environment name for labels and tags"
  type        = string
}

variable "extra_tag_values" {
  description = "Additional string tags for DO resources"
  type        = list(string)
  default     = []
}
