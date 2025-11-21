terraform {
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = "~> 2.0"
    }
  }
}

provider "digitalocean" {
  token = var.do_token
}

# --- Data Lookups ---

data "digitalocean_vpc" "swarm_vpc" {
  name = "swarm-vpc"
}

data "digitalocean_tag" "server_tag" {
  name = var.server_tag
}

data "digitalocean_tag" "builder_tag" {
  name = var.builder_tag
}

data "digitalocean_loadbalancer" "public_lb" {
  name = "${var.droplet_name_prefix}-lb"
}

data "digitalocean_project" "swarm_project" {
  name = var.project_name
}

data "digitalocean_database_cluster" "postgres" {
  name = "${var.droplet_name_prefix}-db"
}

# --- Firewall ---

resource "digitalocean_firewall" "swarm_fw" {
  name = "swarm-firewall"
  tags = [data.digitalocean_tag.server_tag.name, data.digitalocean_tag.builder_tag.name]

  # Allow traffic from the Load Balancer
  inbound_rule {
    protocol                  = "tcp"
    port_range                = var.app_port
    source_load_balancer_uids = [data.digitalocean_loadbalancer.public_lb.id]
  }

  # Docker Swarm ports (Internal VPC only)
  inbound_rule {
    protocol         = "tcp"
    port_range       = "2377"
    source_addresses = [data.digitalocean_vpc.swarm_vpc.ip_range]
  }
  inbound_rule {
    protocol         = "tcp"
    port_range       = "7946"
    source_addresses = [data.digitalocean_vpc.swarm_vpc.ip_range]
  }
  inbound_rule {
    protocol         = "udp"
    port_range       = "7946"
    source_addresses = [data.digitalocean_vpc.swarm_vpc.ip_range]
  }
  inbound_rule {
    protocol         = "udp"
    port_range       = "4789"
    source_addresses = [data.digitalocean_vpc.swarm_vpc.ip_range]
  }

  # SSH Access
  inbound_rule {
    protocol         = "tcp"
    port_range       = "22"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }

  # Outbound
  outbound_rule {
    protocol              = "tcp"
    port_range            = "1-65535"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }
  outbound_rule {
    protocol              = "udp"
    port_range            = "1-65535"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }
  outbound_rule {
    protocol              = "icmp"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }
}

# --- Project Assignment ---

resource "digitalocean_project_resources" "droplets" {
  project = data.digitalocean_project.swarm_project.id
  resources = concat(
    [digitalocean_droplet.manager.urn],
    digitalocean_droplet.worker.*.urn,
    [digitalocean_droplet.builder.urn]
  )
}