resource "digitalocean_droplet" "builder" {
  name     = "${var.droplet_name_prefix}-builder"
  size     = var.builder_size
  image    = var.builder_image
  region   = var.region

  vpc_uuid = data.digitalocean_vpc.swarm_vpc.id

  ssh_keys = [data.digitalocean_ssh_key.main_key.id]
  tags     = [data.digitalocean_tag.builder_tag.name]
}

output "builder_ip" {
  value = digitalocean_droplet.builder.ipv4_address
}