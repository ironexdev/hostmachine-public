# Troubleshooting

## Terraform Errors

### 1/ Domain ... name already exists

**Error Message**

```
Error: Error creating Domain: POST https://api.digitalocean.com/v2/domains: 422 ... domain by-ironex.com: name already exists with digitalocean_domain.main, on main.tf line 87...
```
- This happens when the domain (e.g., `by-ironex.com`) was manually added to the DigitalOcean web panel *before* Terraform tried to create it. Terraform is trying to *create* a resource that already exists.

**Solution**
- You must **import** the existing domain into your Terraform state. This tells Terraform to "adopt" and manage the resource instead of trying to create it.

Run this one-time command (replacing the domain name if necessary):

```sh
bin/tf/import digitalocean_domain.main by-ironex.com
```

After the import is successful, you can run `bin/tf/apply` again.