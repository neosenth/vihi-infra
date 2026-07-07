variable "cluster_name" {
  description = "Cluster name prefix for Hetzner resources"
  type        = string
}

variable "location" {
  description = "Hetzner location (for example fsn1, nbg1, hel1)"
  type        = string
  default     = "fsn1"
}

variable "control_plane_server_type" {
  description = "Hetzner server type for control-plane node"
  type        = string
  default     = "cx32"
}

variable "worker_server_type" {
  description = "Hetzner server type for worker nodes"
  type        = string
  default     = "cx32"
}

variable "control_plane_count" {
  description = "Number of control-plane nodes (current bootstrap supports 1)"
  type        = number
  default     = 1

  validation {
    condition     = var.control_plane_count == 1
    error_message = "control_plane_count must be 1 for this module bootstrap flow."
  }
}

variable "worker_count" {
  description = "Number of worker nodes"
  type        = number
  default     = 2

  validation {
    condition     = var.worker_count >= 1
    error_message = "worker_count must be >= 1."
  }
}

variable "ssh_public_key" {
  description = "SSH public key contents to register in Hetzner"
  type        = string
}

variable "k3s_version" {
  description = "Optional K3s version (empty means latest stable from installer)"
  type        = string
  default     = ""
}

variable "k3s_cluster_token" {
  description = "Shared K3s cluster join token"
  type        = string
  sensitive   = true
}

variable "network_cidr" {
  description = "Private network CIDR for cluster"
  type        = string
  default     = "10.40.0.0/16"
}

variable "subnet_cidr" {
  description = "Subnet CIDR for servers"
  type        = string
  default     = "10.40.1.0/24"
}

variable "control_plane_private_ip" {
  description = "Static private IP for control-plane node inside subnet"
  type        = string
  default     = "10.40.1.10"
}

variable "worker_private_ip_start" {
  description = "Starting host index offset for worker private IPs"
  type        = number
  default     = 20
}

variable "image" {
  description = "Hetzner image slug"
  type        = string
  default     = "ubuntu-24.04"
}

