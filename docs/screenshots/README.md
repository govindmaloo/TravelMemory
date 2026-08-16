# Screenshots for assignment submission

PNG files follow [SCREENSHOT_CHECKLIST.md](../SCREENSHOT_CHECKLIST.md).  
Embed these in your PDF report ([SUBMISSION_REPORT.md](../SUBMISSION_REPORT.md)) or commit to GitHub for evaluators.

**Do not commit:** passwords, full `MONGO_URI` with credentials, or private keys.

**Current app URL:** `https://13.234.119.106/` · `http://13.234.119.106/`

---

## Phase 1 — Terraform (captured)

| File | Description |
| --- | --- |
| [00-terraform-tfvars.png](./00-terraform-tfvars.png) | `terraform.tfvars` — region, ssh_cidr, key pair |
| [02-terraform-plan.png](./02-terraform-plan.png) | `terraform plan` — security groups |
| [02b-terraform-plan-data-sources.png](./02b-terraform-plan-data-sources.png) | Plan — VPC, subnets, AMI data sources |
| [02c-terraform-plan-iam-profiles.png](./02c-terraform-plan-iam-profiles.png) | Plan — IAM instance profiles |
| [02d-terraform-plan-iam-roles.png](./02d-terraform-plan-iam-roles.png) | Plan — IAM roles + SSM |
| [02e-terraform-plan-ec2.png](./02e-terraform-plan-ec2.png) | Plan — web + DB EC2 |
| [03a-terraform-apply-security-groups.png](./03a-terraform-apply-security-groups.png) | Apply — security groups |
| [03b-terraform-apply-iam.png](./03b-terraform-apply-iam.png) | Apply — IAM roles/profiles |
| [03-terraform-apply.png](./03-terraform-apply.png) | Apply complete + outputs |
| [04-terraform-output.png](./04-terraform-output.png) | `terraform output` |
| [05-ec2-instances.png](./05-ec2-instances.png) | EC2 console — both instances running |
| [06-ssh-web-verify.png](./06-ssh-web-verify.png) | SSH login to web EC2 |
| [08-security-groups-list.png](./08-security-groups-list.png) | VPC security groups list |
| [11-iam-role-ec2.png](./11-iam-role-ec2.png) | IAM roles for web and DB |

---

## Phase 2 — Ansible (captured)

| File | Description |
| --- | --- |
| [13-ansible-ping.png](./13-ansible-ping.png) | `ansible web/db -m ping` — SUCCESS |
| [15-ansible-db-playbook.png](./15-ansible-db-playbook.png) | `db.yml` — MongoDB installed and configured |
| [17-ansible-web-playbook.png](./17-ansible-web-playbook.png) | `web.yml` — PLAY RECAP (23 ok, 14 changed) |
| [16-mongodb-status.png](./16-mongodb-status.png) | `mongod` active + database collections |
| [18-pm2-nginx-status.png](./18-pm2-nginx-status.png) | PM2 online, Nginx test OK, ports 80/443/3000 |

---

## Phase 3 — Working application (captured)

| File | Description |
| --- | --- |
| [22-app-home-browser.png](./22-app-home-browser.png) | Browser — Travel Memory home (HTTPS) |
| [24-app-trip-created.png](./24-app-trip-created.png) | Trip list with saved experiences |
| [24b-app-trip-details.png](./24b-app-trip-details.png) | Trip detail page (Bhimtal) |

---

## Still optional

| File | When |
| --- | --- |
| `27-architecture-diagram.png` | Export from `docs/TravelMemory-terraform-architecture.drawio` |
| `30-terraform-destroy.png` | After `terraform destroy` (cleanup) |
| `23-app-add-trip.png` | Add Experience form (if you capture separately) |
| `25-browser-network-tab.png` | DevTools Network tab showing `/trip` API 200 |
