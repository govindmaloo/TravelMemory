# Step-by-step implementation plan

Work through this checklist **in order**. You implement each step; use this doc and the assistant when you are stuck. Check off items as you go.

**Branch:** Start from `main`, then create your working branch:

```bash
git checkout main
git checkout -b feature/terraform-ansible
```

**Region:** Pick one (e.g. `ap-south-1`) and keep Terraform, Ansible, and AWS CLI consistent.

**Cost:** Stay on **Free Tier** — `t2.micro` only, **no NAT/ALB**, **`terraform destroy`** when done. Read [COST_CONTROL.md](./COST_CONTROL.md) before first `terraform apply`.

---

## Phase 0 — Prerequisites (you)

- [ ] AWS account with CLI configured (`aws sts get-caller-identity --profile default`).
- [ ] Terraform installed (`terraform version` ≥ 1.5 recommended). Installed via `brew install hashicorp/tap/terraform`.
- [ ] Ansible installed (`ansible --version`).
- [ ] EC2 key pair in AWS; private `.pem` on your laptop (`chmod 400`).
- [ ] Your **current public IP** (for SSH security group): `curl -s ifconfig.me`.
- [ ] Fork or clone this repo; do **not** commit `.pem`, `.env`, or `terraform.tfstate`.

### AWS CLI profile — **`default`** (new account)

Use the **`default`** profile with **IAM access keys** in `~/.aws/credentials` (Terraform reads this directly).

**1. Verify the new account:**

```bash
aws sts get-caller-identity --profile default
```

Account should be your **new** account ID (not an old one).

**2. Terraform commands:**

```bash
cd terraform
export AWS_PROFILE=default   # optional if default is already your active profile
terraform plan
terraform apply
```

If you use **`aws login`** instead of access keys, use **`./run.sh plan`** (see `terraform/README.md`).

**3. Optional — persist profile:**

```bash
export AWS_PROFILE=default
```

Add that line to `~/.zshrc` so it persists.

**4. New-account checklist (AWS Console, same account):**

- [ ] IAM user (avoid root for daily use); attach admin or scoped EC2/IAM/VPC permissions for the assignment.
- [ ] For `aws login`: attach managed policy **`SignInLocalDevelopmentAccess`** to your IAM user (if login fails with permission error).
- [ ] Create EC2 **key pair** in `ap-south-1` named **`TMnew`** — save as `TMnew.pem`, `chmod 400` (keep out of git; `*.pem` is gitignored).
- [ ] `chmod 400` on the new `.pem`.

**Repo folders you will create:**

```
terraform/     # Phase 1
ansible/       # Phase 2
docs/          # already started
```

---

## Phase 1 — Terraform (Part 1 of assignment)

### Step 1.1 — Initialize Terraform project ✅ (scaffolded)

**You do:**

- [x] Create `terraform/` with providers, variables, data sources, outputs (see repo).
- [ ] Copy `terraform.tfvars.example` → `terraform.tfvars` and set **`ssh_cidr`** and **`key_name`**.
- [ ] Run:

```bash
cd terraform
terraform init
terraform validate
```

**Assistant helps with:** provider block, variable naming, `terraform validate` errors.

---

### Step 1.2 — Use default VPC (no new VPC, no NAT) ✅

**You do:**

- [x] Add data sources in `terraform/data.tf` (default VPC, subnets, Ubuntu AMI).

**We skip:** `aws_vpc` resource, NAT Gateway, Elastic IP for NAT, custom route tables.

---

### Step 1.3 — Security groups ✅

**You do:**

- [x] `aws_security_group.web` — `terraform/security_groups.tf`
- [x] `aws_security_group.db` — MongoDB from web SG; SSH from web + your `ssh_cidr`

**You run (creates SGs only — free):**

```bash
cd terraform
terraform plan
terraform apply
```

**Screenshot:** `08-sg-web-inbound.png`, `09-sg-db-inbound.png` in AWS console after apply.

---

### Step 1.4 — IAM roles ✅

**You do:**

- [x] `aws_iam_role` + `aws_iam_instance_profile` for web and db — `terraform/iam.tf`
- [x] Attached **`AmazonSSMManagedInstanceCore`** (optional Session Manager; no app AWS API calls needed)

**You run:**

```bash
cd terraform
terraform plan
terraform apply
```

**Screenshot:** `11-iam-role-ec2.png` — IAM → Roles → `travelmemory-dev-web-role` / `db-role`.

---

### Step 1.5 — EC2 instances ✅

**You do:**

- [x] `aws_instance.web` — public IP, web SG, `TMnew` key, `t2.micro`, 8 GiB — `terraform/ec2.tf`
- [x] `aws_instance.db` — **no** public IP, db SG, same key/type/disk
- [x] Outputs: **`web_public_ip`**, `web_private_ip`, `db_private_ip`

**You run:**

```bash
cd terraform
terraform plan
terraform apply
terraform output
```

**Test SSH (after apply, ~1 min boot):**

```bash
ssh -i ~/path/to/TMnew.pem ubuntu@$(terraform output -raw web_public_ip)
```

**Screenshots:** `03-terraform-apply.png`, `04-terraform-output.png`, `05-ec2-instances.png`, `06-ec2-web-details.png`, `07-ec2-db-details.png`

---

### Step 1.6 — Verify and hand off to Ansible

**You do:**

- [ ] Confirm `terraform output web_public_ip` matches EC2 console.
- [ ] Copy IPs into `ansible/inventory/hosts.yml` (from `hosts.example.yml`).
- [ ] Proceed to **Phase 2 — Ansible**.

**Screenshot for report:** `terraform apply` summary, EC2 console, outputs.

**SSH timeout?** Security group allows SSH only from `ssh_cidr`. If your public IP changed:

```bash
curl -4 -s ipv4.icanhazip.com
# Update terraform.tfvars ssh_cidr to THAT_IP/32, then:
terraform apply
```

---

## Phase 2 — Ansible (Part 2 of assignment)

### Step 2.1 — Inventory and SSH to DB via web

**You do:**

- [ ] Create `ansible/ansible.cfg` (disable host key checking for lab only if needed).
- [ ] Create `ansible/inventory/hosts.yml` with groups `web` and `db`.
- [ ] For `db`, set SSH through web (example):

```yaml
# ansible/inventory/hosts.yml (sketch)
all:
  children:
    web:
      hosts:
        web1:
          ansible_host: <web_public_ip>
          ansible_user: ubuntu
          ansible_ssh_private_key_file: ~/.ssh/your-key.pem
    db:
      hosts:
        db1:
          ansible_host: <db_private_ip>
          ansible_user: ubuntu
          ansible_ssh_private_key_file: ~/.ssh/your-key.pem
          ansible_ssh_common_args: '-o ProxyJump=ubuntu@<web_public_ip>'
```

- [ ] Ping test: `ansible web -m ping` then `ansible db -m ping`.

**Assistant helps with:** ProxyJump, permission errors, SG for SSH db←web.

---

### Step 2.2 — Database playbook

**You do:**

- [ ] `ansible/playbooks/db.yml`:
  - Install MongoDB (official package or Ubuntu repo).
  - Bind listen address appropriately; enable auth.
  - Create admin/app user and `travelmemory` database.
- [ ] Run: `ansible-playbook -i inventory/hosts.yml playbooks/db.yml`

**Screenshot:** MongoDB service active, user created (hide passwords).

**Assistant helps with:** Mongo 6/7 on Ubuntu 22.04, `mongosh` user creation tasks.

---

### Step 2.3 — Web server playbook

**You do:**

- [ ] `ansible/playbooks/web.yml`:
  - Install Node.js LTS (NodeSource or nodesource role).
  - Clone TravelMemory repo (your fork URL).
  - `npm install` in `backend/` and `frontend/`.
  - Template `backend/.env` with `MONGO_URI`, `PORT=3000`.
  - Template `frontend/.env` with `REACT_APP_BACKEND_URL`.
  - `npm run build` in frontend.
  - Install/configure Nginx to serve `frontend/build` and proxy `/api` → `http://127.0.0.1:3000/`.
  - PM2 or systemd for `backend/index.js`.
- [ ] Run playbook; open `http://<web_public_ip>/` in browser.

**Screenshot:** App home page, create/view a trip.

**Assistant helps with:** Nginx config, env templates, PM2 startup.

---

### Step 2.4 — Security hardening

**You do:**

- [ ] `ansible/playbooks/hardening.yml`:
  - `ufw` on web: allow 22, 80; default deny.
  - `ufw` on db: allow 22 from web (or disable after setup), 27017 from web IP/SG at OS level optional.
  - `/etc/ssh/sshd_config`: `PermitRootLogin no`, password auth off.
- [ ] Re-run hardening; confirm app still works.

**Screenshot:** `ufw status`, sshd settings.

---

### Step 2.5 — Site playbook

**You do:**

- [ ] `ansible/playbooks/site.yml` imports `db.yml`, `web.yml`, `hardening.yml` in order.
- [ ] Document one-command deploy: `ansible-playbook -i inventory/hosts.yml playbooks/site.yml`.

---

## Phase 3 — Documentation and submission

- [ ] Capture screenshots **as you go** — [SCREENSHOT_CHECKLIST.md](./SCREENSHOT_CHECKLIST.md) (save to `docs/screenshots/`).
- [ ] Fill in [SUBMISSION_REPORT.md](./SUBMISSION_REPORT.md) with your values and embedded screenshots.
- [ ] Export draw.io diagram as `docs/screenshots/27-architecture-diagram.png`.
- [ ] Update root [README.md](../README.md) if you add new scripts or change ports.
- [ ] Push to GitHub on `feature/terraform-ansible`.
- [ ] Submit repo URL on Vlearn (txt/docx/pdf).

---

## When to ask for help

| Symptom | Likely phase |
| --- | --- |
| `terraform plan` errors on VPC/subnet | 1.2 |
| SSH timeout to web | 1.3 / 1.5 — SG or wrong IP |
| Ansible cannot reach db | 2.1 — ProxyJump or db SG |
| App loads, API fails | 2.3 — `MONGO_URI`, Nginx proxy, CORS |
| Mongo connection refused | 2.2 — bindIp, auth, db SG |

---

## Next session with the assistant

Say: **“Let’s do Phase 1 Step 1.1 — scaffold Terraform.”**

We will create files together; you run `terraform init` / `plan` locally and paste errors if any.
