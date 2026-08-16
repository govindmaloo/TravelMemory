# Cost control — keep spend near zero

This assignment can run on **AWS Free Tier** if you follow these rules. Your Terraform layout is already optimized: **default VPC**, **no NAT Gateway**, **no ALB**, **no custom VPC**.

## What we use (low / free)

| Resource | Cost | Notes |
| --- | --- | --- |
| Default VPC, subnets, IGW | **$0** | Already exists in every account |
| NAT Gateway | **$0** | **Not used** (~$32+/month saved) |
| Application Load Balancer | **$0** | **Not used** |
| 2 × `t2.micro` EC2 | **Free tier*** | Only while total hours stay within limit |
| EBS root volumes (8 GiB each) | **Free tier*** | 30 GiB-month free (first 12 months) |
| Elastic IP (unattached) | **Avoid** | ~$0.005/hr if not attached to running instance |
| Data transfer out | Usually tiny | Demo traffic is negligible |

\*See **Free tier math** below — two VMs running 24/7 can exceed 750 h/month.

## Free tier math (important)

For a **new account** (first 12 months), EC2 Free Tier includes roughly **750 hours per month** of **`t2.micro`** (or `t3.micro`) **combined**, not 750 hours **per** instance.

| Scenario | Approx. EC2 hours/month | Free tier? |
| --- | --- | --- |
| **1** instance 24/7 | ~720 h | Usually **yes** |
| **2** instances 24/7 | ~1,440 h | **No** — ~690 h billable at ~$0.0116/hr in ap-south-1 |
| **2** instances, 8 h/day on lab days only (~15 days) | ~240 h | **Yes** |

**Assignment needs 2 instances**, so:

1. **Stop** web + db when you are not working (`terraform apply` only when needed, or stop instances in console).
2. Run **`terraform destroy`** when the assignment is submitted.
3. Do not leave instances running overnight during the project unless you accept a small bill.

## Terraform defaults (minimum cost)

In `terraform/variables.tf`:

- `instance_type` = **`t2.micro`** (Free Tier eligible; do not use larger types).
- `root_volume_size` = **`8`** GiB (enough for Ubuntu + Node + Mongo; 2 × 8 = 16 GiB < 30 GiB free).

Do **not** add without need: NAT, ALB, larger disks, second Elastic IP, extra EBS volumes.

## Daily workflow (recommended)

### While building the assignment

```bash
export AWS_PROFILE=default
cd terraform

# Only when actively working:
terraform apply

# End of session — destroy everything (best for cost):
terraform destroy
```

### If you need to keep infra between sessions (avoid re-apply)

Stop instances (no compute charge; small EBS storage remains):

```bash
# After apply, save instance IDs from: terraform output
aws ec2 stop-instances --region ap-south-1 \
  --instance-ids i-xxxxxxxx i-yyyyyyyy \
  --profile default

# Before next lab:
aws ec2 start-instances --region ap-south-1 \
  --instance-ids i-xxxxxxxx i-yyyyyyyy \
  --profile default
```

**Note:** Public IP may change after stop/start unless you add an Elastic IP (usually unnecessary for this assignment).

### When finished (submit + teardown)

```bash
cd terraform
terraform destroy
```

Confirm in EC2 console: **0 running instances**.

## AWS Budget alert (optional, free)

1. AWS Console → **Billing** → **Budgets** → Create budget.
2. **Cost budget** → $1 or $5/month → email alert at 80% and 100%.

Uses no paid AWS services; helps catch mistakes early.

## Check current spend

```bash
aws ce get-cost-and-usage \
  --time-period Start=2026-08-01,End=2026-08-31 \
  --granularity MONTHLY \
  --metrics UnblendedCost \
  --profile default
```

Or: Billing → **Free Tier** in the console.

## What we will never add in this repo (unless you ask)

- NAT Gateway  
- Application Load Balancer  
- RDS / DocumentDB (MongoDB runs on EC2 per assignment)  
- Larger instance types (`t3.small`, etc.)  
- Multiple redundant instances beyond web + db  

## Related docs

- [ARCHITECTURE.md](./ARCHITECTURE.md) — no-NAT design  
- [IMPLEMENTATION_PLAN.md](./IMPLEMENTATION_PLAN.md) — step-by-step build  
- [terraform/README.md](../terraform/README.md) — Terraform commands  
