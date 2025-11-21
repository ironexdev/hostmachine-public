output "vpc_id" {
  value = digitalocean_vpc.swarm_vpc.id
}

output "lb_ip" {
  value = digitalocean_loadbalancer.public_lb.ip
}

output "db_host" {
  value = digitalocean_database_cluster.postgres.private_host
  sensitive = true
}

output "server_tag_name" {
  value = digitalocean_tag.server_tag.name
}

output "builder_tag_name" {
  value = digitalocean_tag.builder_tag.name
}

output "project_id" {
  value = digitalocean_project.swarm_project.id
}