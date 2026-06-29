
# kubeadm AWS Bash Automation Lab

This project documents a hands-on DevOps lab where I built a Kubernetes cluster on AWS using `kubeadm`, then automated the manual steps using Bash scripts.

The infrastructure was created with Terraform, while node preparation, control plane initialization, CNI installation, worker joining, and nginx testing were automated with shell scripts.

---

## Project Goal

Build a Kubernetes cluster using:

- 1 Control Plane node
- 2 Worker nodes
- Terraform for AWS infrastructure
- Bash scripts for Kubernetes setup automation
- containerd as the container runtime
- kubeadm, kubelet, and kubectl
- Calico CNI
- nginx test deployment exposed with NodePort

---

## Why This Project?

In the previous lab, the cluster was created manually step by step.

In this lab, the goal was to understand those manual steps and convert them into reusable Bash scripts.

This helped me practice:

- Linux automation
- Kubernetes node preparation
- kubeadm cluster bootstrap
- Worker node joining
- CNI installation
- Kubernetes workload testing
- Terraform + Bash workflow

---

## Architecture

```text
Local Machine
    |
    | Terraform / SSH / Bash scripts
    v
AWS Default VPC - us-east-1
    |
    +-- k8s-master     Control Plane
    |
    +-- k8s-worker-1   Worker Node
    |
    +-- k8s-worker-2   Worker Node
```

---

## Tools Used

- AWS EC2
- Terraform
- Bash scripting
- Ubuntu Server 22.04
- containerd
- kubeadm
- kubelet
- kubectl
- Calico CNI
- nginx

---

## Cluster Nodes

| Node | Role | Private IP | Kubernetes Version |
|---|---|---|---|
| k8s-master | Control Plane | 172.31.12.84 | v1.34.9 |
| k8s-worker-1 | Worker | 172.31.15.131 | v1.34.9 |
| k8s-worker-2 | Worker | 172.31.8.227 | v1.34.9 |

---

## Scripts

| Script | Purpose |
|---|---|
| `01-prepare-node.sh` | Prepares each Linux node for Kubernetes |
| `02-init-control-plane.sh` | Initializes the Kubernetes control plane using kubeadm |
| `03-install-calico.sh` | Installs Calico CNI for pod networking |
| `04-join-worker.sh` | Joins worker nodes to the Kubernetes cluster |
| `05-deploy-nginx-test.sh` | Deploys and exposes nginx using NodePort |
| `06-verify-cluster.sh` | Verifies nodes, pods, system pods, and service status |

---

## Script Flow

```text
01-prepare-node.sh
        |
        v
02-init-control-plane.sh
        |
        v
03-install-calico.sh
        |
        v
04-join-worker.sh
        |
        v
05-deploy-nginx-test.sh
        |
        v
06-verify-cluster.sh
```

---

## Final Cluster Status

```text
NAME           STATUS   ROLES           VERSION
k8s-master     Ready    control-plane   v1.34.9
k8s-worker-1   Ready    <none>          v1.34.9
k8s-worker-2   Ready    <none>          v1.34.9
```

---

## nginx Test

nginx was deployed with 3 replicas and exposed using NodePort.

```text
nginx-demo   NodePort   10.100.229.53   <none>   80:31334/TCP
```

External curl test result:

```text
HTTP/1.1 200 OK
Server: nginx/1.31.2
```

---

## Repository Structure

```text
.
├── README.md
├── .gitignore
├── terraform/
│   ├── compute.tf
│   ├── data.tf
│   ├── outputs.tf
│   ├── provider.tf
│   ├── security.tf
│   ├── variables.tf
│   └── versions.tf
├── scripts/
│   ├── 01-prepare-node.sh
│   ├── 02-init-control-plane.sh
│   ├── 03-install-calico.sh
│   ├── 04-join-worker.sh
│   ├── 05-deploy-nginx-test.sh
│   └── 06-verify-cluster.sh
├── evidence/
├── docs/
├── commands/
└── screenshots/
```

---

## Security Notes

Never commit:

- SSH private keys
- Terraform state files
- terraform.tfvars
- kubeadm join tokens
- AWS credentials

The `kubeadm join` token is intentionally not included in this repository.

---

## Cleanup

Delete the test app:

```bash
kubectl delete service nginx-demo
kubectl delete deployment nginx-demo
```

Destroy AWS infrastructure:

```bash
terraform -chdir=terraform destroy
```

---

## Status

```text
Terraform infrastructure: Created successfully
Node preparation: Automated successfully
Control plane: Initialized successfully
Calico CNI: Installed successfully
Workers: Joined successfully
nginx test: HTTP 200 OK
```
