data "digitalocean_ssh_key" "main_key" {
  name = var.ssh_key_name
}

# Create the Swarm Manager
resource "digitalocean_droplet" "manager" {
  name     = "${var.droplet_name_prefix}-manager"
  size     = var.droplet_size
  image    = var.droplet_image
  region   = var.region
  vpc_uuid = data.digitalocean_vpc.swarm_vpc.id
  ssh_keys = [data.digitalocean_ssh_key.main_key.id]
  tags     = [data.digitalocean_tag.server_tag.name]
}

# Create the Swarm Workers
resource "digitalocean_droplet" "worker" {
  count    = var.num_workers
  name     = "${var.droplet_name_prefix}-worker-${count.index + 1}"
  size     = var.droplet_size
  image    = var.droplet_image
  region   = var.region
  vpc_uuid = data.digitalocean_vpc.swarm_vpc.id
  ssh_keys = [data.digitalocean_ssh_key.main_key.id]
  tags     = [data.digitalocean_tag.server_tag.name]

  # Make sure workers are only created after manager is fully provisioned
  depends_on = [digitalocean_droplet.manager]
}