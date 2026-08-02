output "cluster_name" {
  description = "Cluster name"
  value       = var.cluster_name
}

output "network_id" {
  description = "Hetzner private network id"
  value       = hcloud_network.cluster.id
}

output "control_plane_server_id" {
  description = "Control-plane server id"
  value       = hcloud_server.control_plane.id
}

output "control_plane_public_ipv4" {
  description = "Control-plane public IPv4 address"
  value       = hcloud_server.control_plane.ipv4_address
}

output "control_plane_private_ip" {
  description = "Control-plane private IP"
  value       = var.control_plane_private_ip
}

output "worker_server_ids" {
  description = "Worker server ids"
  value       = [for s in hcloud_server.worker : s.id]
}

output "worker_public_ipv4_addresses" {
  description = "Worker public IPv4 addresses"
  value       = [for s in hcloud_server.worker : s.ipv4_address]
}

output "kubeconfig_fetch_command" {
  description = "Command to fetch kubeconfig from control-plane with external API endpoint"
  value       = "ssh root@${hcloud_server.control_plane.ipv4_address} \"sed 's/127.0.0.1/${hcloud_server.control_plane.ipv4_address}/' /etc/rancher/k3s/k3s.yaml\""
}
