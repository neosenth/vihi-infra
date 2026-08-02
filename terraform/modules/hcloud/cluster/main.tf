terraform {
  required_providers {
    hcloud = {
      source = "hetznercloud/hcloud"
    }
  }
}

locals {
  install_version_export = var.k3s_version != "" ? "export INSTALL_K3S_VERSION='${var.k3s_version}'" : ""
}

resource "hcloud_ssh_key" "cluster" {
  name       = "${var.cluster_name}-ssh"
  public_key = trimspace(var.ssh_public_key)
}

resource "hcloud_network" "cluster" {
  name     = "${var.cluster_name}-net"
  ip_range = var.network_cidr
}

resource "hcloud_network_subnet" "cluster" {
  type         = "cloud"
  network_id   = hcloud_network.cluster.id
  network_zone = "eu-central"
  ip_range     = var.subnet_cidr
}

resource "hcloud_firewall" "cluster" {
  name = "${var.cluster_name}-fw"

  # SSH access for operators.
  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "22"
    source_ips = ["0.0.0.0/0", "::/0"]
  }

  # Kubernetes API from anywhere; tighten later if you have fixed office/VPN CIDRs.
  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "6443"
    source_ips = ["0.0.0.0/0", "::/0"]
  }

  # Allow all east-west traffic in the private subnet.
  rule {
    direction       = "in"
    protocol        = "tcp"
    port            = "any"
    source_ips      = [var.subnet_cidr]
    destination_ips = [var.subnet_cidr]
  }

  rule {
    direction       = "in"
    protocol        = "udp"
    port            = "any"
    source_ips      = [var.subnet_cidr]
    destination_ips = [var.subnet_cidr]
  }

  # Egress open for package pulls, image pulls, and cluster operations.
  rule {
    direction       = "out"
    protocol        = "tcp"
    port            = "any"
    source_ips      = [var.subnet_cidr]
    destination_ips = ["0.0.0.0/0", "::/0"]
  }

  rule {
    direction       = "out"
    protocol        = "udp"
    port            = "any"
    source_ips      = [var.subnet_cidr]
    destination_ips = ["0.0.0.0/0", "::/0"]
  }
}

resource "hcloud_server" "control_plane" {
  name        = "${var.cluster_name}-cp-1"
  image       = var.image
  server_type = var.control_plane_server_type
  location    = var.location
  ssh_keys    = [hcloud_ssh_key.cluster.id]
  firewall_ids = [
    hcloud_firewall.cluster.id
  ]
  user_data = templatefile("${path.module}/templates/control-plane-cloud-init.tftpl", {
    k3s_cluster_token      = var.k3s_cluster_token
    install_version_export = local.install_version_export
  })
  network {
    network_id = hcloud_network.cluster.id
    ip         = var.control_plane_private_ip
  }

  depends_on = [hcloud_network_subnet.cluster]
}

resource "hcloud_server" "worker" {
  count       = var.worker_count
  name        = "${var.cluster_name}-worker-${count.index + 1}"
  image       = var.image
  server_type = var.worker_server_type
  location    = var.location
  ssh_keys    = [hcloud_ssh_key.cluster.id]
  firewall_ids = [
    hcloud_firewall.cluster.id
  ]
  user_data = templatefile("${path.module}/templates/worker-cloud-init.tftpl", {
    control_plane_private_ip = var.control_plane_private_ip
    k3s_cluster_token        = var.k3s_cluster_token
    install_version_export   = local.install_version_export
  })
  network {
    network_id = hcloud_network.cluster.id
    ip         = cidrhost(var.subnet_cidr, var.worker_private_ip_start + count.index)
  }

  depends_on = [hcloud_server.control_plane]
}
