variable "do_token" {}
variable "region" { default = "nyc3" }
variable "root_domain_name" {}
variable "app_subdomain" {}
variable "droplet_name_prefix" { default = "hostmachine-swarm" }
variable "server_tag" { default = "hostmachine-swarm-server" }
variable "builder_tag" { default = "hostmachine-swarm-builder" }
variable "app_port" { default = 3000 }
variable "db_name" { default = "app_db" }
variable "db_user" { default = "app_user" }
variable "project_name" { default = "hostmachine" }
variable "dns_ttl" {}
variable "dns_dmarc_value" {}
variable "dns_dkim_value" {}
variable "dns_mx_value" {}
variable "dns_spf_value" {}