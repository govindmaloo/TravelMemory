# Terraform — TravelMemory (Phase 1)

Infrastructure for the HeroX assignment: **default VPC**, **no NAT Gateway** (see [../docs/ARCHITECTURE.md](../docs/ARCHITECTURE.md)).

**Cost:** [../docs/COST_CONTROL.md](../docs/COST_CONTROL.md) — Free Tier defaults (`t2.micro`, 8 GiB disks). Run `terraform destroy` when not working.

## Prerequisites

- Terraform ≥ 1.5 (`terraform version`)
- AWS **`default`** profile with **valid access keys** for your new account in `~/.aws/credentials`:

  ```bash
  aws sts get-caller-identity --profile default
  export AWS_PROFILE=default
  ```

## Quick start

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars — set ssh_cidr and key_name

terraform init
terraform validate
terraform plan
terraform apply
```

## If you use `aws login` instead of access keys

Bare `terraform plan` will fail. Use the fallback wrapper:

```bash
aws login --profile default
./run.sh plan
./run.sh apply
```

## File layout (Step 1.1 → 1.6)

| File | Step | Purpose |
| --- | --- | --- |
| `providers.tf` | 1.1 | Terraform + AWS provider |
| `variables.tf` | 1.1 | Input variables |
| `data.tf` | 1.2 | Default VPC, subnets, Ubuntu AMI |
| `main.tf` | 1.1 | Provider (`profile = default`) |
| `security_groups.tf` | 1.3 | Web + DB security groups ✅ |
| `iam.tf` | 1.4 | IAM roles + instance profiles ✅ |
| `ec2.tf` | 1.5 | Web + DB instances ✅ |
| `outputs.tf` | 1.6 | VPC/subnet outputs; EC2 IPs after 1.5 |
| `run.sh` | — | Optional: `aws login` sessions only |

## Commands

```bash
export AWS_PROFILE=default
terraform init      # download AWS provider (once)
terraform fmt       # format .tf files
terraform validate  # syntax check
terraform plan      # preview changes
terraform apply     # create resources
terraform destroy   # tear down when finished
```

## Profile and region

In `terraform.tfvars`:

- `aws_profile` = `default`
- `aws_region` = `ap-south-1`

## Next step

**Step 1.6** — run `terraform apply`, SSH test, then **Phase 2 Ansible**. Say: *“Phase 2 Ansible inventory”* when ready.
