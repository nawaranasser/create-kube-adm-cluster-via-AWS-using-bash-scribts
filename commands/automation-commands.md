# Automation Commands

This file contains the main commands used to build the kubeadm Kubernetes cluster using Terraform and Bash scripts.

---

## 1. Terraform Infrastructure

```bash
cd terraform
terraform init
terraform validate
terraform plan
terraform apply
```
## 2. Prepare Nodes
Prepare master

scp -i ./kubeadm-lab-key scripts/01-prepare-node.sh ubuntu@<MASTER_PUBLIC_IP>:/tmp/01-prepare-node.sh
ssh -i ./kubeadm-lab-key ubuntu@<MASTER_PUBLIC_IP> "sudo bash /tmp/01-prepare-node.sh k8s-master"
Prepare worker-1

scp -i ./kubeadm-lab-key scripts/01-prepare-node.sh ubuntu@<WORKER_1_PUBLIC_IP>:/tmp/01-prepare-node.sh
ssh -i ./kubeadm-lab-key ubuntu@<WORKER_1_PUBLIC_IP> "sudo bash /tmp/01-prepare-node.sh k8s-worker-1"
Prepare worker-2

scp -i ./kubeadm-lab-key scripts/01-prepare-node.sh ubuntu@<WORKER_2_PUBLIC_IP>:/tmp/01-prepare-node.sh
ssh -i ./kubeadm-lab-key ubuntu@<WORKER_2_PUBLIC_IP> "sudo bash /tmp/01-prepare-node.sh k8s-worker-2"
## 3. Initialize Control Plane

scp -i ./kubeadm-lab-key scripts/02-init-control-plane.sh ubuntu@<MASTER_PUBLIC_IP>:/tmp/02-init-control-plane.sh

ssh -i ./kubeadm-lab-key ubuntu@<MASTER_PUBLIC_IP> \
"sudo bash /tmp/02-init-control-plane.sh <MASTER_PRIVATE_IP>"
## 4. Install Calico CNI

scp -i ./kubeadm-lab-key scripts/03-install-calico.sh ubuntu@<MASTER_PUBLIC_IP>:/tmp/03-install-calico.sh

ssh -i ./kubeadm-lab-key ubuntu@<MASTER_PUBLIC_IP> \
"bash /tmp/03-install-calico.sh"
## 5. Join Worker Nodes
The real join command contains a temporary token, so it should not be committed to GitHub.

Safe format:


sudo kubeadm join <MASTER_PRIVATE_IP>:6443 \
  --token <TOKEN> \
  --discovery-token-ca-cert-hash sha256:<HASH>
The command used locally:


JOIN_CMD="$(ssh -i ./kubeadm-lab-key ubuntu@<MASTER_PUBLIC_IP> 'sudo cat /tmp/kubeadm-join-command.sh')"

ssh -i ./kubeadm-lab-key ubuntu@<WORKER_PUBLIC_IP> "sudo $JOIN_CMD"
## 6. Deploy nginx Test

scp -i ./kubeadm-lab-key scripts/05-deploy-nginx-test.sh ubuntu@<MASTER_PUBLIC_IP>:/tmp/05-deploy-nginx-test.sh

ssh -i ./kubeadm-lab-key ubuntu@<MASTER_PUBLIC_IP> \
"bash /tmp/05-deploy-nginx-test.sh"
## 7. Verify Cluster

scp -i ./kubeadm-lab-key scripts/06-verify-cluster.sh ubuntu@<MASTER_PUBLIC_IP>:/tmp/06-verify-cluster.sh

ssh -i ./kubeadm-lab-key ubuntu@<MASTER_PUBLIC_IP> \
"bash /tmp/06-verify-cluster.sh"
## 8. External NodePort Test

curl -I http://<WORKER_PUBLIC_IP>:<NODE_PORT>
Example from the lab:


curl -I http://3.216.29.183:31334
curl -I http://98.82.25.164:31334
Expected result:


HTTP/1.1 200 OK
Server: nginx/1.31.2
## 9. Cleanup
Delete nginx test resources:



ssh -i ./kubeadm-lab-key ubuntu@<MASTER_PUBLIC_IP> "
kubectl delete service nginx-demo --ignore-not-found
kubectl delete deployment nginx-demo --ignore-not-found
"
Destroy AWS infrastructure:



terraform -chdir=terraform destroy