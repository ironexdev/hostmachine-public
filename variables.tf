variable "do_token" {
  type      = string
  sensitive = true
}

variable "region" {
  type    = string
  default = "nyc3"
}

variable "droplet_name_prefix" {
  type    = string
  default = "hostmachine-swarm"
}

variable "server_tag" {
  type    = string
  default = "hostmachine-server"
}

variable "builder_tag" {
  type    = string
  default = "hostmachine-builder"
}

variable "droplet_size" {
  type    = string
  default = "s-1vcpu-1gb"
}

variable "droplet_image" {
  type    = string
  default = "ubuntu-24-04-x64"
}

variable "ssh_key_name" {
  type    = string
  default = "localhost"
}

variable "ssh_private_key_path" {
  type    = string
  default = "/home/ironex/.ssh/id_ed25519"
}

variable "num_workers" {
  type    = number
  default = 2
}

variable "app_port" {
  type    = number
  default = 3000
}

variable "project_name" {
  type    = string
  default = "hostmachine"
}

variable "builder_size" {
  type    = string
  default = "s-2vcpu-2gb"
}

variable "builder_image" {
  type    = string
  default = "ubuntu-24-04-x64"
}

variable "db_name" {
  type    = string
  default = "app_db"
}

variable "db_user" {
  type    = string
  default = "app_user"
}

variable "root_domain_name" {
  type    = string
  default = "by-ironex.com"
}

variable "app_subdomain" {
  type    = string
  default = "relentless"
}

variable "dns_ttl" {
  type    = number
  default = 300
}

variable "dns_dmarc_value" {
  type = string
}

variable "dns_dkim_value" {
  type = string
}

variable "dns_mx_value" {
  type = string
}

variable "dns_spf_value" {
  type = string
}