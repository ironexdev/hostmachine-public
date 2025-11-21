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

resource "digitalocean_vpc" "swarm_vpc" {
  name     = "swarm-vpc"
  region   = var.region
  ip_range = "10.10.0.0/16"
}

resource "digitalocean_tag" "server_tag" {
  name = var.server_tag
}

resource "digitalocean_tag" "builder_tag" {
  name = var.builder_tag
}

resource "digitalocean_domain" "main" {
  name = var.root_domain_name
}

resource "digitalocean_certificate" "cert" {
  name       = "${var.app_subdomain}-${var.root_domain_name}-cert"
  type       = "lets_encrypt"
  domains    = ["${var.app_subdomain}.${var.root_domain_name}"]
  depends_on = [digitalocean_domain.main]
}

resource "digitalocean_loadbalancer" "public_lb" {
  name        = "${var.droplet_name_prefix}-lb"
  region      = var.region
  size        = "lb-small"
  size_unit   = 1
  vpc_uuid    = digitalocean_vpc.swarm_vpc.id
  droplet_tag = digitalocean_tag.server_tag.name

  forwarding_rule {
    entry_port     = 80
    entry_protocol = "http"
    target_port    = var.app_port
    target_protocol = "http"
  }

  forwarding_rule {
    entry_port     = 443
    entry_protocol = "https"
    target_port    = var.app_port
    target_protocol = "http"
    certificate_name = digitalocean_certificate.cert.name
  }

  healthcheck {
    protocol = "http"
    port     = var.app_port
    path     = "/readyz"
  }
}

resource "digitalocean_database_cluster" "postgres" {
  name             = "${var.droplet_name_prefix}-db"
  engine           = "pg"
  version          = "18"
  size             = "db-s-1vcpu-1gb"
  region           = var.region
  node_count       = 1
  storage_size_mib = 10240
  private_network_uuid = digitalocean_vpc.swarm_vpc.id
}

resource "digitalocean_database_db" "main_db" {
  cluster_id = digitalocean_database_cluster.postgres.id
  name       = var.db_name
}

resource "digitalocean_database_user" "main_user" {
  cluster_id = digitalocean_database_cluster.postgres.id
  name       = var.db_user
}

resource "digitalocean_database_firewall" "vpc_access" {
  cluster_id = digitalocean_database_cluster.postgres.id

  # Allow servers (swarm nodes) to access DB
  rule {
    type  = "tag"
    value = digitalocean_tag.server_tag.name
  }

  # Allow builder to access DB (for migrations)
  rule {
    type  = "tag"
    value = digitalocean_tag.builder_tag.name
  }
}

resource "digitalocean_record" "app_record" {
  domain = digitalocean_domain.main.name
  type   = "A"
  name   = var.app_subdomain
  value  = digitalocean_loadbalancer.public_lb.ip
  ttl    = var.dns_ttl
}

resource "digitalocean_record" "dmarc" {
  domain = digitalocean_domain.main.name
  type   = "TXT"
  name   = "_dmarc"
  value  = var.dns_dmarc_value
  ttl    = var.dns_ttl
}

resource "digitalocean_record" "resend_key" {
  domain = digitalocean_domain.main.name
  type   = "TXT"
  name   = "resend_domainkey.mail"
  value  = var.dns_dkim_value
  ttl    = var.dns_ttl
}

resource "digitalocean_record" "ses_mx" {
  domain   = digitalocean_domain.main.name
  type     = "MX"
  name     = "send.mail"
  priority = 10
  value    = var.dns_mx_value
  ttl      = var.dns_ttl
}

resource "digitalocean_record" "ses_spf" {
  domain = digitalocean_domain.main.name
  type   = "TXT"
  name   = "send.mail"
  value  = var.dns_spf_value
  ttl    = var.dns_ttl
}

resource "digitalocean_project" "swarm_project" {
  name        = var.project_name
  description = "Docker Swarm Cluster Resources"
  environment = "Production"

  resources = [
    digitalocean_loadbalancer.public_lb.urn,
    digitalocean_database_cluster.postgres.urn,
    digitalocean_domain.main.urn
  ]
}