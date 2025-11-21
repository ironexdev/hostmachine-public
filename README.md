# Hostmachine

Terraform and Ansible scripts to provision and configure a Docker Swarm cluster on DigitalOcean.

Project uses a **Split State** architecture:
1.  **Persistent Layer (`persistent/`):** Resources rarely destroyed (VPC, Database, Load Balancer, Domain, Certificates).
2.  **Ephemeral Layer (Root):** Resources destroyed and recreated at will (Swarm Manager/Worker Droplets, Firewall, Builder).

## How To Use 🚀

### 1. Provision Persistent Infrastructure
Run once to setup Network, DB, and SSL.

```sh
# Initialize the persistent state
bin/tf/persistent/init

# Apply changes (Uses root terraform.tfvars)
bin/tf/persistent/apply
````

### 2\. Provision Ephemeral Infrastructure

Run to create Droplets and Firewall rules.

```sh
# Initialize the ephemeral state
bin/tf/init

# Apply changes
bin/tf/apply
```

### 3\. Update GitHub Configuration ⚠️

**Critical Step:** Re-creating the Manager Droplet changes the IP address.

* Retrieve `swarm_manager_public_ip` from Terraform output.
* Update `DEPLOY_HOST` variable in GitHub Settings \> Environments \> `production`.
* Verify `DEPLOY_KEY` secret matches the private key defined in `terraform.tfvars`.

### 4\. Configure Cluster (Ansible)

Installs Docker, creates users, initializes Swarm, and installs **Self-Hosted GitHub Runner**.

```sh
bin/ansible/init
```

### 5\. Deploy Application

Trigger GitHub Action to build and deploy stack to the new Swarm.

* Push commit to `master`.
* Or trigger workflow manually via GitHub Actions.

## Requirements & Configuration ✔️

### Local Tools

Required local tools:

* **Terraform:** [Official install instructions](https://developer.hashicorp.com/terraform/tutorials/aws-get-started/install-cli)
* **Ansible & Dependencies:**

```sh
# Install Ansible
sudo apt update
sudo apt install software-properties-common
sudo add-apt-repository --yes --update ppa:ansible/ansible
sudo apt install ansible

# Install Ansible DigitalOcean collection
ansible-galaxy collection install digitalocean.cloud

# Install Python dependencies
sudo apt install python3-pip python3.12-venv
python3 -m venv .venv
.venv/bin/pip install pydo
```

### Project Configuration

1.  **Terraform Variables:** Copy `example.terraform.tfvars` to `terraform.tfvars` and fill in values.

  * `do_token`: DigitalOcean API token.
  * `ssh_key_name`: Name of SSH key in DigitalOcean.
  * `ssh_private_key_path`: Local path to private key (e.g., `/home/user/.ssh/id_ed25519`).
  * **Domain & SSL:** Configure `root_domain_name` and `app_subdomain`.

2.  **Ansible Environment:**

  * Edit `bin/env`:
    * `GITHUB_OWNER`: GitHub Username or Org.
    * `GITHUB_REPO`: Repository name.
  * Create `bin/env.secret` (Ignored by Git):
    * `export DO_TOKEN="your_do_token"`
    * `export GITHUB_PAT="ghp_your_personal_access_token"` (Must have `repo` scope).

## Command Reference (Shell Scripts) ⚙️

### Terraform (Persistent Layer)

* `bin/tf/persistent/init`: Initializes Terraform for persistent layer.
* `bin/tf/persistent/apply`: Applies changes using root `terraform.tfvars`.
* `bin/tf/persistent/destroy`: Destroys persistent resources (DB, LB, VPC). **Use with caution.**

### Terraform (Ephemeral Layer)

* `bin/tf/init`: Initializes Terraform for ephemeral layer.
* `bin/tf/apply`: Provisions Droplets, Builder, and Firewall.
* `bin/tf/destroy`: Destroys Droplets and Firewall (keeps DB/LB intact).

### Ansible

* `bin/ansible/init`: Runs main `init.yml` setup routine.
* `bin/ansible/test`: Runs connectivity test.
* `bin/ansible/remove-worker <hostname>`: Drains and removes worker node.

## Ansible Routines ⚙️

Playbooks located in `ansible/routines/`.

* `init.yml`: Main playbook. Imports routines in order:
  * `setup-server.yml`: Installs Docker, `jq`, and system prerequisites on Swarm nodes.
  * `setup-builder.yml`: Installs Docker and tools on Builder node.
  * `add-deployer-user.yml`: Creates `deployer` user with Docker access.
  * `configure-swarm.yml`: Initializes Swarm and joins workers.
  * `install-runner.yml`: Installs and registers GitHub Actions Runner on Builder.
* `remove-swarm-worker.yml`: Safely drains and removes worker node.

## Terraform Files ⚙️

**Persistent (`persistent/`):**

* `main.tf`: Defines VPC, Database, Load Balancer, Domain, and Certificates.
* `outputs.tf`: Exports VPC ID, LB IP, and DB Host for ephemeral layer usage.

**Ephemeral (Root):**

* `main.tf`: Lookups persistent resources via `data` sources; defines Firewall and Project assignment.
* `droplets.tf`: Defines Manager and Worker droplets, attached to persistent VPC.
* `builder.tf`: Defines persistent Build Server.
* `variables.tf`: Input variables shared by both layers.