# TravelMemory — Terraform + Ansible architecture (cost-optimized)

This document describes the **target architecture** for the current assignment. It is optimized for **learning and low cost** while still meeting the spirit of the brief (separate web and database tiers, Terraform, Ansible, security groups, IAM).

## Design choice: default VPC, no NAT Gateway

| Assignment text | Our approach | Why |
| --- | --- | --- |
| New VPC + public/private subnets + NAT | **Default VPC** + existing subnets | No NAT cost (~$32+/month + data processing); default VPC already has an Internet Gateway and route tables. |
| DB in private subnet | **DB EC2 in default VPC**, locked down with **security groups** | MongoDB is not exposed to the internet; only the web server SG can reach port **27017**. |
| SSH to both instances | **SSH to web from your IP**; reach DB via **private IP** (Ansible over SSH through web as jump host, or temporary SSH rule during setup) | Matches “web accessible from your IP”; DB stays off the public internet. |

Document this table in your submission report so evaluators understand the trade-off.

## High-level diagram

Open **[TravelMemory-terraform-architecture.drawio](./TravelMemory-terraform-architecture.drawio)** in [draw.io](https://app.diagrams.net/).

## Components

```
Internet
   │
   ▼ HTTP :80 (and optional :443)
┌──────────────────────────────────────────────────────────┐
│  AWS Default VPC (ap-south-1 or your region)             │
│                                                          │
│  ┌─────────────────────────┐    ┌─────────────────────┐  │
│  │ Web EC2 (public subnet) │    │ DB EC2 (same VPC)   │  │
│  │  - Nginx (static React) │    │  - MongoDB          │  │
│  │  - Node/Express :3000   │───▶│  - :27017           │  │
│  │  - PM2 or systemd       │    │  (SG: web SG only)  │  │
│  └─────────────────────────┘    └─────────────────────┘  │
│         ▲ SSH :22 (your IP only)                         │
└─────────┼────────────────────────────────────────────────┘
          │
     You (Ansible control node / browser)
```

## Traffic flows

1. **User → Web:** Browser hits `http://<web_public_ip>/` → Nginx serves React build; `/api` (or direct port) proxied to Node on `127.0.0.1:3000`.
2. **Web → DB:** Node uses `MONGO_URI` pointing to DB **private IP** (e.g. `mongodb://user:pass@10.x.x.x:27017/travelmemory`).
3. **You → Web:** SSH and Ansible (inventory host `web`).
4. **You → DB:** SSH to DB **private IP** via ProxyJump through web, or Ansible `ansible_host` with `ProxyCommand` / `ProxyJump`.

## Security groups (planned)

### Web server SG (`travelmemory-web-sg`)

| Direction | Port | Source | Purpose |
| --- | --- | --- | --- |
| Inbound | 22 | Your public IP `/32` | SSH / Ansible |
| Inbound | 80 | `0.0.0.0/0` | HTTP (demo) |
| Inbound | 443 | `0.0.0.0/0` | HTTPS (optional later) |
| Outbound | All | `0.0.0.0/0` | apt, npm, git clone |

### Database SG (`travelmemory-db-sg`)

| Direction | Port | Source | Purpose |
| --- | --- | --- | --- |
| Inbound | 27017 | Web SG id | MongoDB from app only |
| Inbound | 22 | Web SG id **or** your IP during setup | Ansible / admin SSH |
| Outbound | All | `0.0.0.0/0` | apt install MongoDB packages |

## IAM (minimal)

- **Web instance profile:** optional CloudWatch logs; no broad S3/admin policies.
- **DB instance profile:** same minimal pattern unless you add SSM Session Manager later.

## Terraform outputs (required + useful)

| Output | Used by |
| --- | --- |
| `web_public_ip` | Browser, SSH, submission |
| `web_private_ip` | Ansible, debugging |
| `db_private_ip` | `MONGO_URI`, Ansible DB host |
| `web_instance_id`, `db_instance_id` | AWS console, inventory |

## Ansible layout (planned)

```
ansible/
  inventory/
    hosts.yml          # from Terraform outputs (you fill IPs)
  group_vars/
    all.yml
    web.yml
    db.yml
  playbooks/
    site.yml           # imports db + web + hardening
    db.yml             # MongoDB install + users
    web.yml            # Node, clone, build, PM2/nginx
    hardening.yml      # ufw, sshd
  ansible.cfg
```

## Application wiring

| Setting | Location | Example |
| --- | --- | --- |
| `MONGO_URI` | Web `backend/.env` | `mongodb://traveluser:***@<db_private_ip>:27017/travelmemory?authSource=admin` |
| `PORT` | Web `backend/.env` | `3000` |
| `REACT_APP_BACKEND_URL` | Web `frontend/.env` before build | `http://<web_public_ip>/api` or `/api` if same-origin via Nginx |

**Port note:** Upstream README uses `PORT=3001`; we standardize on **3000** for Node and Nginx proxy to match common Express defaults.

## Cost estimate (rough)

| Resource | Typical cost |
| --- | --- |
| Default VPC | Free |
| NAT Gateway | **Not used** (saved ~$32+/month) |
| ALB / custom VPC | **Not used** |
| 2 × `t2.micro` EC2 | Free tier eligible **only if** combined runtime ≤ ~750 h/month (see [COST_CONTROL.md](./COST_CONTROL.md)) |
| 2 × 8 GiB EBS root | Usually within 30 GiB-month free tier (first 12 months) |

**Teardown:** `terraform destroy` when not demoing. Stop instances between lab sessions if you keep infra up.

Full guide: **[COST_CONTROL.md](./COST_CONTROL.md)**.

## Optional “full assignment” upgrade path

If an instructor requires a **literal** private subnet + NAT:

1. Add a custom VPC module in `terraform/vpc.tf`.
2. Add NAT Gateway + EIP in public subnet.
3. Move DB to private subnet route table (default route → NAT).
4. Update this doc and the draw.io diagram.

We can do that in a later step if required; the [IMPLEMENTATION_PLAN.md](./IMPLEMENTATION_PLAN.md) starts with the simpler path.
