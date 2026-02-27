
# HA Kubernetes Cluster Automation  
**Production-Grade High Availability Deployment on Google Cloud**

---

## 1. Executive Summary

This project provides a fully automated solution to provision and deploy a **High Availability (HA) Kubernetes cluster** on **Google Cloud Platform (GCP)** using:

- Ansible
- Kubespray
- Google Compute Engine
- Automated Addons Installation
- Ingress + TLS (Let’s Encrypt)

The automation handles:

- Infrastructure provisioning
- HA control plane setup (3 masters)
- Worker node configuration
- Addon installation
- Domain + SSL configuration

---

## 2. Architecture Overview

### Cluster Topology

- **3 Control Plane Nodes (HA)**
- **2 Worker Nodes**
- Embedded etcd cluster
- NGINX Ingress Controller
- Cert-Manager (Let’s Encrypt)

### Logical Architecture



```
            Google Cloud Platform
                    │
    ┌────────────────────────────────┐
    │        HA Kubernetes Cluster    │
    └────────────────────────────────┘
       │            │            │
   Master1      Master2      Master3
       │            │            │
       └──────── etcd cluster ────────┘

          Worker1          Worker2

                │
          NGINX Ingress
                │
    ┌───────────┴───────────┐
    │                       │
  ArgoCD           Kubernetes Dashboard
```

```

---

## 3. Prerequisites

Ensure the following are installed:

- Python 3.9+
- Ansible
- `just` command runner
- SSH key pair (`~/.ssh/id_rsa` and `.pub`)
- Active GCP Project with:
  - Compute Engine API enabled
  - IAM API enabled
  - Billing enabled

---
```
## 4. Project Structure

```
k8s-ha-automation-setup/
│
├── service-account.json
├── justfile
├── inventory/
├── kubespray/
├── playbooks/
│   ├── main.yaml
│   └── group_vars/
│       └── all.yml
└── ...

```

---

## 5. Configuration

### 5.1 Service Account Setup

Place your GCP service account file:

```

service-account.json

````

in the **project root directory**.

The automation expects:

```yaml
service_account_path: "{{ playbook_dir }}/../service-account.json"
````

No modification required unless relocating the file.

---

### 5.2 Configure GCP Project ID

Edit:

```
playbooks/group_vars/all.yml
```

Update:

```yaml
google_project_id: "your-gcp-project-id"
```

Example:

```yaml
google_project_id: "erudite-marker-483008-e2"
```

---

### 5.3 Domain Configuration (Optional)

To enable HTTPS and public access:

```yaml
domain_name: "yourdomain.com"

argocd_subdomain: "argocd"
dashboard_subdomain: "dashboard"

letsencrypt_email: "your-email@example.com"
```

Example:

```yaml
domain_name: "cambostack.codes"
argocd_subdomain: "argocd-demo"
dashboard_subdomain: "kubedashboard-demo"
letsencrypt_email: "alexkgm2412@gmail.com"
```

After deployment:

```
https://argocd-demo.cambostack.codes
https://kubedashboard-demo.cambostack.codes
```

---

## 6. Addon Configuration

Addons are controlled in:

```yaml
addons:
  dashboard_enabled: true
  helm_enabled: true
  argocd_enabled: true
  metrics_server_enabled: true
  cert_manager_enabled: true
  ingress_nginx_enabled: true
```

Supported components:

* Kubernetes Dashboard
* Helm
* ArgoCD
* Metrics Server
* Cert-Manager
* NGINX Ingress Controller

---

## 7. Deployment Workflow

This project uses `just` to standardize commands.

### 7.1 List Available Commands

```bash
just
```

---

### 7.2 Verify Connectivity

```bash
just ping
```

Validates SSH and Ansible communication.

---

### 7.3 Inspect Inventory

```bash
just graph-inventory
```

Confirms master and worker grouping.

---

### 7.4 Deploy Cluster

```bash
just deploy
```

Equivalent to:

```bash
ansible-playbook playbooks/main.yaml
```

This performs:

1. Infrastructure provisioning on GCP
2. SSH configuration
3. Kubespray inventory generation
4. HA Kubernetes deployment
5. Addon installation
6. Ingress and TLS configuration

---

### 7.5 Debug Deployment

```bash
just deploy-verbose
```

Runs playbook with `-vvv` verbosity.

---

## 8. Operational Flow

Recommended execution order:

```bash
just ping
just graph-inventory
just deploy
```

---

## 9. Security Considerations

* Service account should have minimal required IAM roles
* SSH private key must remain secure
* Firewall rules should restrict unnecessary ports
* Use strong domain + TLS configuration
* Avoid committing `service-account.json` to version control

Add to `.gitignore`:

```
service-account.json
```

---

## 10. Troubleshooting

### SSH Failure

Run:

```bash
just ping
```

Verify:

* External IP reachable
* SSH key permissions
* Firewall rules allow port 22

---

### GCP Permission Errors

Check:

* Service account roles
* Project ID correctness
* APIs enabled

---

### DNS Not Resolving

Ensure:

* A record points to ingress external IP
* Ports 80 and 443 open
* DNS propagation completed

---

## 11. Clean Redeployment

To redeploy from scratch:

1. Delete GCP instances
2. Verify inventory cleanup (if required)
3. Run:

```bash
just deploy
```

---

**Author:** Por Keat


---

