# ServerFleet – Multi-Server Automation Platform

![CI](https://github.com/KanishkaSemalPerera/serverfleet-automation/actions/workflows/ci.yml/badge.svg)

A hands-on DevOps project that shows how to **build, configure, patch and monitor a fleet of servers from one place**, using automation instead of manual work.

It answers a common real-world question: *"You have many servers across several VPCs. How do you manage them?"*

## Architecture

~~~
                Terraform ──► Floci (local AWS emulator)
                               VPC-A + VPC-B, subnets, security groups, VPC peering

  Control machine ──Ansible (SSH)──► Server fleet (Docker)
                                     vpc-a: web1, web2  (Nginx)
                                     vpc-b: app1, app2
                                          │ node-exporter
                                          ▼
                                     Prometheus ──► Grafana dashboard
~~~

## Tech stack

| Area | Tools |
|---|---|
| Infrastructure as Code | Terraform (reusable module), Floci local AWS emulator |
| Configuration management | Ansible (inventory groups, playbooks, rolling patching) |
| Servers | Docker, Ubuntu 22.04, OpenSSH, cron |
| Monitoring | Prometheus, Node Exporter, Grafana |
| Scripting | Bash |
| CI | GitHub Actions |

## Features

- **Terraform module** creates two VPCs, each with a subnet and a security group (SSH, HTTP, metrics), connected with VPC peering.
- **Four servers** split across two networks (`vpc-a`, `vpc-b`), accessed by SSH key only (password login disabled).
- **Ansible playbooks**
  - `common.yml` – installs tools, creates a `devops` user, deploys a disk check script and schedules it with cron on every server.
  - `nginx.yml` – installs Nginx and a custom page on the `web` group only.
  - `update.yml` – rolling patching, **two servers at a time** (`serial: 2`), so the whole fleet is never down together.
- **Central monitoring** with Prometheus scraping all servers and a Grafana Node Exporter dashboard.
- **Fleet health script** checks ping, uptime and disk on every server with one command.
- **CI pipeline** runs Terraform format/validate, Ansible syntax checks and a Docker image build on every push.

## Project structure

~~~
serverfleet-automation/
├── terraform/              # VPCs, subnets, security groups, peering
│   └── modules/vpc/        # reusable VPC module
├── servers/Dockerfile      # server image (SSH, cron, node-exporter)
├── docker-compose.yml      # 4 servers + Prometheus + Grafana
├── ansible/
│   ├── inventory.ini       # web and app groups
│   └── playbooks/          # common, nginx, update
├── monitoring/             # Prometheus and Grafana config
├── scripts/                # disk-check.sh, fleet-health.sh
└── .github/workflows/      # CI pipeline
~~~

## How to run

**Requirements:** Docker, Terraform, AWS CLI, Ansible (Linux or WSL).

~~~bash
# 1. Start Floci (local AWS)
docker run -d --name floci -p 4566:4566 -v /var/run/docker.sock:/var/run/docker.sock floci/floci:latest

# 2. Create the VPCs
cd terraform && terraform init && terraform apply && cd ..

# 3. Create an SSH key and start the fleet
ssh-keygen -t ed25519 -f ~/.ssh/fleet_key -N ""
cp ~/.ssh/fleet_key.pub servers/authorized_keys
docker compose up -d --build

# 4. Configure all servers with Ansible
ansible all -i ansible/inventory.ini -m ping
ansible-playbook -i ansible/inventory.ini ansible/playbooks/common.yml
ansible-playbook -i ansible/inventory.ini ansible/playbooks/nginx.yml
ansible-playbook -i ansible/inventory.ini ansible/playbooks/update.yml

# 5. Check the fleet
bash scripts/fleet-health.sh
~~~

| Service | URL |
|---|---|
| web1 / web2 | http://localhost:8081, http://localhost:8082 |
| Prometheus | http://localhost:9090/targets |
| Grafana | http://localhost:3000 (dashboard ID 1860) |

## Screenshot

![Grafana dashboard](docs/grafana-dashboard-v2.png)
## What I learned

- Managing many servers means **automation**, not logging in to each one.
- Writing **reusable Terraform modules** and keeping infrastructure in code.
- Using **Ansible groups** to target different server roles, and **rolling updates** to patch safely.
- Setting up **central monitoring** so problems are visible on one dashboard.

## Notes

- Floci is used to avoid cloud costs. The same Terraform code can target real AWS by removing the local endpoints.
- The servers are containers, so they share the host's CPU and memory. On real EC2 instances, each would report its own resources.
