# Workflows

## Scale Up - add a new worker to the Swarm

1/ Update `terraform.tfvars`: Increase the `num_workers` variable.

2/ Run `tf apply -auto-approve -var-file="terraform.tfvars"`

3/ Run `bin/ansible/run` (ansible tasks are idempotent, Ansible first checks server state before doing anything)

## Scale Down - remove a worker from the Swarm

1/ Get Node Name - SSH to the manager and run `docker node ls` to get the exact HOSTNAME of the worker

2/ Run the new remove-swarm-worker.yml

```
bin/ansible/swarm/remove-worker hostmachine-swarm-worker-2
```

3/ Update `terraform.tfvars` - decrease the `num_workers` variable.

4/ Run Terraform apply - it will destroy the worker Droplet with the highest count index (which should be the one that was just drained and removed).

```
tf apply -auto-approve -var-file="terraform.tfvars"
```