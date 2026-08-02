variable "project_id" {
  description = "Existing GCP project ID that will host the GKE cluster."
  type        = string
}

variable "project_name" {
  description = "Project name used in labels."
  type        = string
}

variable "environment" {
  description = "Environment name used in labels."
  type        = string
}

variable "labels" {
  description = "Additional labels applied to supported GKE resources."
  type        = map(string)
  default     = {}
}

variable "enabled_services" {
  description = "GCP services/APIs to enable for the GKE cluster foundation."
  type        = list(string)
  default = [
    "compute.googleapis.com",
    "container.googleapis.com",
    "iam.googleapis.com",
  ]
}

variable "cluster_name" {
  description = "GKE cluster name."
  type        = string
}

variable "region" {
  description = "GCP region for the regional GKE control plane."
  type        = string
}

variable "zones" {
  description = "Zones used by the regional node pool."
  type        = list(string)

  validation {
    condition     = length(var.zones) >= 2
    error_message = "zones must include at least two zones for production."
  }
}

variable "network_name" {
  description = "Name for the dedicated GKE VPC."
  type        = string
}

variable "subnet_name" {
  description = "Name for the dedicated GKE subnet."
  type        = string
}

variable "subnet_cidr" {
  description = "Primary subnet CIDR for GKE nodes."
  type        = string
}

variable "pods_range_name" {
  description = "Secondary range name for pod IPs."
  type        = string
}

variable "pods_cidr" {
  description = "Secondary CIDR range for pod IPs."
  type        = string
}

variable "services_range_name" {
  description = "Secondary range name for service IPs."
  type        = string
}

variable "services_cidr" {
  description = "Secondary CIDR range for service IPs."
  type        = string
}

variable "router_name" {
  description = "Cloud Router name for private node egress."
  type        = string
}

variable "nat_name" {
  description = "Cloud NAT name for private node egress."
  type        = string
}

variable "master_ipv4_cidr_block" {
  description = "RFC1918 /28 CIDR block for the private GKE control plane."
  type        = string
}

variable "master_authorized_cidr_blocks" {
  description = "CIDR blocks allowed to access the public GKE control-plane endpoint. Leave empty to disable CIDR allowlisting."
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
  default = []
}

variable "enable_private_endpoint" {
  description = "When true, expose only the private GKE control-plane endpoint."
  type        = bool
  default     = false
}

variable "deletion_protection" {
  description = "GKE deletion protection flag."
  type        = bool
  default     = true
}

variable "release_channel" {
  description = "GKE release channel."
  type        = string
  default     = "REGULAR"

  validation {
    condition     = contains(["RAPID", "REGULAR", "STABLE"], var.release_channel)
    error_message = "release_channel must be RAPID, REGULAR, or STABLE."
  }
}

variable "maintenance_start_time" {
  description = "RFC3339 start time for the recurring GKE maintenance window. GKE requires enough recurring availability for auto-upgrades."
  type        = string
  default     = "2026-01-01T18:30:00Z"
}

variable "maintenance_end_time" {
  description = "RFC3339 end time for the recurring GKE maintenance window. Must leave at least 4 contiguous hours per occurrence."
  type        = string
  default     = "2026-01-01T22:30:00Z"
}

variable "maintenance_recurrence" {
  description = "RFC5545 recurrence for the GKE maintenance window. Daily 4-hour default satisfies GKE's 48h-per-32d requirement."
  type        = string
  default     = "FREQ=DAILY"
}

variable "node_service_account_id" {
  description = "Account ID for the GKE node service account."
  type        = string
  default     = "gke-prod-nodes"
}

variable "node_service_account_roles" {
  description = "Project IAM roles granted to the GKE node service account."
  type        = list(string)
  default = [
    "roles/container.defaultNodeServiceAccount",
  ]
}

variable "node_pool_name" {
  description = "Managed worker node pool name."
  type        = string
  default     = "workers"
}

variable "node_machine_type" {
  description = "Machine type for worker nodes."
  type        = string
  default     = "e2-standard-4"
}

variable "node_disk_type" {
  description = "Persistent disk type for worker nodes."
  type        = string
  default     = "pd-balanced"
}

variable "node_disk_size_gb" {
  description = "Worker node boot disk size in GB."
  type        = number
  default     = 100
}

variable "node_image_type" {
  description = "GKE node image type."
  type        = string
  default     = "COS_CONTAINERD"
}

variable "node_count" {
  description = "Initial worker nodes per zone."
  type        = number
  default     = 1
}

variable "node_min_count" {
  description = "Minimum total worker nodes across the regional node pool."
  type        = number
  default     = 1
}

variable "node_max_count" {
  description = "Maximum total worker nodes across the regional node pool."
  type        = number
  default     = 3
}

variable "node_tags" {
  description = "Network tags applied to worker nodes."
  type        = list(string)
  default     = []
}

variable "node_enable_secure_boot" {
  description = "Enable secure boot for shielded GKE worker nodes."
  type        = bool
  default     = true
}

variable "node_upgrade_max_surge" {
  description = "Maximum surge nodes during node pool upgrades."
  type        = number
  default     = 1
}

variable "node_upgrade_max_unavailable" {
  description = "Maximum unavailable nodes during node pool upgrades."
  type        = number
  default     = 0
}
