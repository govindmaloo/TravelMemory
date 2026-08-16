# Ansible — TravelMemory deployment

Deploy MongoDB and the MERN app after Terraform has created EC2 instances.

## Prerequisites

- Terraform applied; note `web_public_ip`, `db_private_ip`, and DB public IP (if used).
- `TMnew.pem` with `chmod 400`.
- Ansible installed (`pip install ansible` or `brew install ansible`).
- Your public IP allowed in web/db security groups (`terraform.tfvars` → `ssh_cidr`).

## Setup

```bash
cp inventory/hosts.example.yml inventory/hosts.yml
# Edit hosts.yml with IPs from: cd ../terraform && terraform output
```

## Deploy

```bash
ansible web -m ping
ansible db -m ping
ansible-playbook playbooks/site.yml
```

## Playbooks

| File | Purpose |
| --- | --- |
| `playbooks/db.yml` | MongoDB 7, auth, app database user |
| `playbooks/web.yml` | Node 20, Nginx, PM2, React build, self-signed HTTPS |
| `playbooks/site.yml` | Runs db then web |

## Verify

- Browser: `https://<web_public_ip>/`
- API: `curl -sk https://<web_public_ip>/trip/`

See [docs/SUBMISSION_REPORT.md](../docs/SUBMISSION_REPORT.md) for full architecture and screenshots.
