# Screenshot checklist — Terraform + Ansible assignment

Use this list when capturing evidence for your **report**, **Vlearn submission**, and **GitHub repo**. The assignment requires screenshots or a video of the **working MERN application** plus documentation of the process.

**Tip:** Take screenshots **as you complete each step** — do not wait until the end.

Store files in `docs/screenshots/` using the filenames below (or embed them in your PDF report).

---

## Phase 0 — AWS account & tools


| #   | Filename (suggested)       | What to capture                                                                           | When                 |
| --- | -------------------------- | ----------------------------------------------------------------------------------------- | -------------------- |
| 0.1 | `00-aws-identity.png`      | Terminal: `aws sts get-caller-identity --profile default` showing **Account** and **Arn** | After AWS configured |
| 0.2 | `00-terraform-version.png` | Terminal: `terraform version` and `terraform validate` success                            | After Step 1.1       |
| 0.3 | `00-ansible-version.png`   | Terminal: `ansible --version`                                                             | Before Ansible phase |


---



## Phase 1 — Terraform (AWS Console + CLI)



### CLI / Terraform


| #   | Filename                  | What to capture                                                       | When         |
| --- | ------------------------- | --------------------------------------------------------------------- | ------------ |
| 1.1 | `01-terraform-init.png`   | `terraform init` — “Terraform has been successfully initialized”      | Step 1.1     |
| 1.2 | `02-terraform-plan.png`   | `terraform plan` — summary showing resources to create (SG, EC2, IAM) | Before apply |
| 1.3 | `03-terraform-apply.png`  | `terraform apply` — **Apply complete!** and `web_public_ip` output    | After apply  |
| 1.4 | `04-terraform-output.png` | `terraform output` — all outputs (public/private IPs)                 | After apply  |




### AWS Console — EC2


| #   | Filename                 | What to capture                                                                          | When        |
| --- | ------------------------ | ---------------------------------------------------------------------------------------- | ----------- |
| 1.5 | `05-ec2-instances.png`   | **EC2 → Instances** — both instances **running**, names/tags visible (`Project`, web/db) | After apply |
| 1.6 | `06-ec2-web-details.png` | Web instance detail — **Public IPv4**, subnet, instance type `t2.micro`, key pair        | After apply |
| 1.7 | `07-ec2-db-details.png`  | DB instance detail — **Private IPv4**, no public IP (or only private), `t2.micro`        | After apply |




### AWS Console — Security


| #    | Filename                | What to capture                                                      | When           |
| ---- | ----------------------- | -------------------------------------------------------------------- | -------------- |
| 1.8  | `08-sg-web-inbound.png` | **Security Groups → web SG → Inbound rules** — 22 (your IP), 80, 443 | After Step 1.3 |
| 1.9  | `09-sg-db-inbound.png`  | **DB SG → Inbound** — 27017 from web SG, SSH from web/your IP        | After Step 1.3 |
| 1.10 | `10-key-pair.png`       | **EC2 → Key pairs** — `TMnew` in **ap-south-1**                      | Phase 0        |




### AWS Console — IAM (if created)


| #    | Filename              | What to capture                                           | When           |
| ---- | --------------------- | --------------------------------------------------------- | -------------- |
| 1.11 | `11-iam-role-ec2.png` | **IAM → Roles** — EC2 instance role(s) attached to web/db | After Step 1.4 |




### AWS Console — Network (default VPC)


| #    | Filename             | What to capture                                                   | When        |
| ---- | -------------------- | ----------------------------------------------------------------- | ----------- |
| 1.12 | `12-vpc-default.png` | **VPC → Your VPCs** — default VPC in use (optional: subnets list) | After apply |


---



## Phase 2 — Ansible (terminal + servers)


| #   | Filename                      | What to capture                                                                                                                 | When                  |
| --- | ----------------------------- | ------------------------------------------------------------------------------------------------------------------------------- | --------------------- |
| 2.1 | `13-ansible-ping-web.png`     | `ansible web -m ping` — **SUCCESS**                                                                                             | After inventory setup |
| 2.2 | `14-ansible-ping-db.png`      | `ansible db -m ping` — **SUCCESS** (via ProxyJump)                                                                              | After inventory setup |
| 2.3 | `15-ansible-db-playbook.png`  | `ansible-playbook ... db.yml` — play recap, no failed tasks                                                                     | After MongoDB setup   |
| 2.4 | `16-mongodb-status.png`       | SSH on DB: `systemctl status mongod` active (running)                                                                           | After db.yml          |
| 2.5 | `17-ansible-web-playbook.png` | `ansible-playbook ... web.yml` — successful run                                                                                 | After app deploy      |
| 2.6 | `18-pm2-or-systemd.png`       | Web server: `pm2 list` or `systemctl status` — Node backend running                                                             | After web.yml         |
| 2.7 | `19-nginx-test.png`           | Web: `sudo nginx -t` — syntax ok                                                                                                | After Nginx config    |
| 2.8 | `20-hardening-ufw.png`        | `sudo ufw status` on web (and db if used)                                                                                       | After hardening.yml   |
| 2.9 | `21-env-masked.png`           | Web: `backend/.env` or frontend `.env` with **secrets blurred** — show keys only (`MONGO_URI`, `PORT`, `REACT_APP_BACKEND_URL`) | For report            |


---



## Phase 3 — Working application (required by assignment)


| #   | Filename                     | What to capture                                                                    | When            |
| --- | ---------------------------- | ---------------------------------------------------------------------------------- | --------------- |
| 3.1 | `22-app-home-browser.png`    | Browser — `http://<web_public_ip>/` — Travel Memory home page; **URL bar visible** | Final demo      |
| 3.2 | `23-app-add-trip.png`        | **Add experience** form filled or trip list                                        | Final demo      |
| 3.3 | `24-app-trip-created.png`    | Trip visible on home / details after save                                          | Final demo      |
| 3.4 | `25-browser-network-tab.png` | DevTools **Network** — API call to `/api/...` or backend URL, status **200**       | Final demo      |
| 3.5 | `26-curl-api.png`            | Terminal: `curl http://<web_public_ip>/api/trip/` — JSON response                  | Optional backup |


---



## Phase 4 — Architecture & repo (documentation)


| #   | Filename                      | What to capture                                                                | When                  |
| --- | ----------------------------- | ------------------------------------------------------------------------------ | --------------------- |
| 4.1 | `27-architecture-diagram.png` | Export from `docs/TravelMemory-terraform-architecture.drawio`                  | Report                |
| 4.2 | `28-github-repo.png`          | GitHub — repo root showing `terraform/`, `ansible/`, `docs/`                   | Before Vlearn submit  |
| 4.3 | `29-billing-free-tier.png`    | **Billing → Free Tier** or **Cost Explorer** (optional) — shows low/zero spend | End of project        |
| 4.4 | `30-terraform-destroy.png`    | `terraform destroy` complete (cleanup)                                         | After submission prep |


