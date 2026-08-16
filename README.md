# Travel Memory

A MERN stack app to record and share travel experiences. This repository contains the application source plus **documentation and automation for the HeroX assignment: deploy TravelMemory on AWS using Terraform and Ansible**.

**Upstream app:** [UnpredictablePrashant/TravelMemory](https://github.com/UnpredictablePrashant/TravelMemory)

---

## Assignment overview

| Part | Tool | What you build |
| --- | --- | --- |
| **1** | **Terraform** | EC2 (web + database), security groups, IAM roles, outputs (web public IP) |
| **2** | **Ansible** | MongoDB on DB server, Node/React on web server, hardening |
| **Report** | Markdown + screenshots | How components interact; demo of working app |

Full brief: [docs/assignment.md](./docs/assignment.md)

**Cost-optimized approach (this repo):** use the **default VPC**, **no NAT Gateway**, separate web/DB EC2 tiers with **security groups**. Rationale: [docs/ARCHITECTURE.md](./docs/ARCHITECTURE.md).

**Step-by-step checklist:** [docs/IMPLEMENTATION_PLAN.md](./docs/IMPLEMENTATION_PLAN.md)

**Report template (Vlearn):** [docs/SUBMISSION_REPORT.md](./docs/SUBMISSION_REPORT.md)

**Screenshot checklist:** [docs/SCREENSHOT_CHECKLIST.md](./docs/SCREENSHOT_CHECKLIST.md) — save PNGs to `docs/screenshots/`

**Submission report (fill name/GitHub, export to PDF):** [docs/SUBMISSION_REPORT.md](./docs/SUBMISSION_REPORT.md)

**Architecture diagram:** [docs/TravelMemory-terraform-architecture.drawio](./docs/TravelMemory-terraform-architecture.drawio) — open in [draw.io](https://app.diagrams.net/).

### Submission screenshots

**Terraform:** [02-terraform-plan](./docs/screenshots/02-terraform-plan.png) · [03-terraform-apply](./docs/screenshots/03-terraform-apply.png) · [04-terraform-output](./docs/screenshots/04-terraform-output.png) · [05-ec2-instances](./docs/screenshots/05-ec2-instances.png)

**Ansible:** [13-ansible-ping](./docs/screenshots/13-ansible-ping.png) · [15-ansible-db-playbook](./docs/screenshots/15-ansible-db-playbook.png) · [17-ansible-web-playbook](./docs/screenshots/17-ansible-web-playbook.png) · [18-pm2-nginx-status](./docs/screenshots/18-pm2-nginx-status.png)

**App demo:** [22-app-home-browser](./docs/screenshots/22-app-home-browser.png) · [24-app-trip-created](./docs/screenshots/24-app-trip-created.png) · [24b-app-trip-details](./docs/screenshots/24b-app-trip-details.png)

**Cleanup:** [30-terraform-destroy](./docs/screenshots/30-terraform-destroy.png)

Full index: [docs/screenshots/README.md](./docs/screenshots/README.md)

---

## Repository layout

```
TravelMemory/
├── backend/                 # Express + Mongoose API
├── frontend/                # React UI
├── docs/                    # Assignment + plan + architecture + report template
├── terraform/               # (you create) AWS infrastructure
├── ansible/                 # (you create) playbooks and inventory
└── README.md
```

### Planned after Phase 1 (Terraform)

```
terraform/
├── providers.tf
├── variables.tf
├── main.tf
├── outputs.tf
├── terraform.tfvars.example
└── README.md                # optional short module notes
```

### Planned after Phase 2 (Ansible)

```
ansible/
├── ansible.cfg
├── inventory/
│   ├── hosts.example.yml
│   └── hosts.yml            # from terraform output (gitignored)
├── group_vars/all.yml
├── playbooks/
│   ├── site.yml
│   ├── db.yml
│   └── web.yml
├── templates/
└── README.md
```

---

## Getting started (local development)

Run the MERN app on your laptop before touching AWS.

### Backend

1. Create a MongoDB database (local MongoDB or [MongoDB Atlas](https://www.mongodb.com/atlas) for dev only).
2. In `backend/`, create `.env`:

```env
MONGO_URI='YOUR_MONGODB_CONNECTION_STRING'
PORT=3000
```

3. Install and start:

```bash
cd backend
npm install
node index.js
```

### Frontend

1. In `frontend/`, create `.env`:

```env
REACT_APP_BACKEND_URL=http://localhost:3000
```

2. Install and start:

```bash
cd frontend
npm install
npm start
```

Open [http://localhost:3000](http://localhost:3000) (React dev server). The API should match the port in `REACT_APP_BACKEND_URL`.

### Sample trip JSON (API / seed data)

```json
{
  "tripName": "Incredible India",
  "startDateOfJourney": "19-03-2022",
  "endDateOfJourney": "27-03-2022",
  "nameOfHotels": "Hotel Namaste, Backpackers Club",
  "placesVisited": "Delhi, Kolkata, Chennai, Mumbai",
  "totalCost": 800000,
  "tripType": "leisure",
  "experience": "Lorem ipsum…",
  "image": "https://example.com/image.jpg",
  "shortDescription": "India is a wonderful country with rich culture and good people.",
  "featured": true
}
```

---

## AWS deployment (assignment workflow)

### Branch

```bash
git checkout main
git checkout -b feature/terraform-ansible
```

Previous work (EC2 + ALB + boto3 scripts) lives on `feature/aws-setup-guide` — **not** used for this assignment.

### Prerequisites

- AWS CLI configured — profile **`default`**, region **`ap-south-1`** (see [docs/IMPLEMENTATION_PLAN.md](./docs/IMPLEMENTATION_PLAN.md) Phase 0).
- Terraform and Ansible installed
- EC2 key pair created **in the new account**; keep the `.pem` file **outside git** (see `.gitignore`)

### High-level flow

1. **Terraform** — provision web + DB EC2, SGs, IAM; note `web_public_ip`.
2. **Ansible** — install MongoDB on DB; install Node, clone app, Nginx, PM2 on web.
3. **Verify** — browser → `http://<web_public_ip>/` → create a trip.
4. **Document** — fill [docs/SUBMISSION_REPORT.md](./docs/SUBMISSION_REPORT.md), add screenshots.
5. **Submit** — push to GitHub; upload repo URL to Vlearn.
6. **Cleanup** — `terraform destroy` when finished.

Detailed steps: [docs/IMPLEMENTATION_PLAN.md](./docs/IMPLEMENTATION_PLAN.md)

### Target architecture (summary)

```
Browser ──HTTP:80──▶ Web EC2 (Nginx + React + Node)
                         │
                         └──MongoDB:27017──▶ DB EC2 (MongoDB, SG locked to web)
```

Both instances in the **default VPC**. **No NAT Gateway.** SSH to web from your IP; Ansible reaches DB over private IP (often via SSH jump through web).

---

## Application configuration (AWS)

On the **web server** after Ansible:

| Variable | Example | Purpose |
| --- | --- | --- |
| `MONGO_URI` | `mongodb://user:pass@<db_private_ip>:27017/travelmemory?authSource=admin` | Backend → MongoDB |
| `PORT` | `3000` | Express listen port |
| `REACT_APP_BACKEND_URL` | `/api` or full URL | Frontend API base (set before `npm run build`) |

On the **database server:** MongoDB listens on private IP; auth enabled; database `travelmemory`.

Relevant source files:

- `backend/conn.js` — reads `MONGO_URI`
- `frontend/src/url.js` — reads `REACT_APP_BACKEND_URL`

---

## Security notes

- Do **not** commit: `.pem` keys, `.env`, `terraform.tfstate`, passwords.
- Restrict SSH (port 22) to **your public IP** in the web security group.
- Do not expose MongoDB (27017) to `0.0.0.0/0`.
- Disable root SSH login and use key-based auth (Ansible hardening playbook).

---

## Cost notes

| Resource | This project |
| --- | --- |
| Default VPC | Free |
| NAT Gateway | **Not used** (avoid ~$32+/month) |
| ALB | **Not used** |
| 2 × `t2.micro` | Free tier if you **stop** or **destroy** when not in use |
| EBS | 8 GiB × 2 (minimal) |

**Rules:** No NAT, no ALB, no larger instance types. **`terraform destroy`** after submission. Details: **[docs/COST_CONTROL.md](./docs/COST_CONTROL.md)**.

---

## Submission checklist

- [x] `terraform/` scripts in GitHub
- [x] `ansible/` playbooks in GitHub
- [x] Terraform output includes **web public IP** (`13.234.119.106`)
- [x] MongoDB runs on **DB EC2** (not Atlas)
- [x] [docs/SUBMISSION_REPORT.md](./docs/SUBMISSION_REPORT.md) completed — **fill §1 name, batch, GitHub URL before Vlearn**
- [x] Screenshots in [docs/screenshots/](./docs/screenshots/) — Terraform, Ansible, app demo
- [ ] Export report to PDF and upload to Vlearn
- [ ] Repository URL submitted on Vlearn (txt/docx/pdf)
- [x] `terraform destroy` completed — see `docs/screenshots/30-terraform-destroy.png`

---

## Learning path — next step

Open [docs/IMPLEMENTATION_PLAN.md](./docs/IMPLEMENTATION_PLAN.md) **Phase 1, Step 1.1**.

When ready, ask: **“Let’s do Phase 1 Step 1.1 — scaffold Terraform.”**

---

## License

See [LICENSE](./LICENSE).
