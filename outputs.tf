output "swarm_manager_public_ip" {
  description = "Public IP of the Swarm manager"
  value       = digitalocean_droplet.manager.ipv4_address
}

output "swarm_manager_private_ip" {
  description = "Private IP of the Swarm manager"
  value       = digitalocean_droplet.manager.ipv4_address_private
}

output "swarm_worker_public_ips" {
  description = "List of public IPs for the Swarm workers"
  value       = digitalocean_droplet.worker.*.ipv4_address
}

output "step_1_get_join_token_command" {
  description = "Run this command locally to get the worker join token"
  value = "doctl compute ssh ${digitalocean_droplet.manager.id} --ssh-key-path ${var.ssh_private_key_path} --ssh-command 'docker swarm join-token worker -q'"
}

output "step_2_join_command_template" {
  description = "Use this template to join workers (replace <TOKEN>)"
  value = "docker swarm join --token <TOKEN> ${digitalocean_droplet.manager.ipv4_address_private}:2377"
}

output "load_balancer_ip" {
  description = "Public IP of the Load Balancer."
  value       = data.digitalocean_loadbalancer.public_lb.ip
}

output "db_host" {
  description = "Database cluster private host"
  value       = data.digitalocean_database_cluster.postgres.private_host
  sensitive   = true
}

output "db_port" {
  description = "Database cluster port"
  value       = data.digitalocean_database_cluster.postgres.port
  sensitive   = true
}

output "db_name" {
  description = "Database name"
  value       = data.digitalocean_database_cluster.postgres.database
  sensitive   = true
}

output "db_user" {
  description = "Database username"
  value       = data.digitalocean_database_cluster.postgres.user
  sensitive   = true
}

output "db_password" {
  description = "Database user password"
  value       = data.digitalocean_database_cluster.postgres.password
  sensitive   = true
}