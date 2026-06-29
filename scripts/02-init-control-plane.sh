#!/usr/bin/env bash

set -euo pipefail

log() {
  echo
  echo "========== $1 =========="
}

require_root() {
  if [ "$(id -u)" -ne 0 ]; then
    echo "This script must be run as root. Use: sudo bash /tmp/02-init-control-plane.sh <MASTER_PRIVATE_IP>"
    exit 1
  fi
}

require_master_private_ip() {
  if [ $# -lt 1 ]; then
    echo "Usage: sudo bash /tmp/02-init-control-plane.sh <MASTER_PRIVATE_IP> [POD_CIDR]"
    echo "Example: sudo bash /tmp/02-init-control-plane.sh 172.31.12.84 192.168.0.0/16"
    exit 1
  fi
}

init_control_plane() {
  local master_private_ip="$1"
  local pod_cidr="$2"

  log "Initializing Kubernetes control plane"

  if [ -f /etc/kubernetes/admin.conf ]; then
    echo "Control plane already initialized. Skipping kubeadm init."
    return
  fi

  kubeadm init \
    --apiserver-advertise-address="${master_private_ip}" \
    --pod-network-cidr="${pod_cidr}"
}

configure_kubectl_for_ubuntu() {
  log "Configuring kubectl for ubuntu user"

  mkdir -p /home/ubuntu/.kube
  cp -f /etc/kubernetes/admin.conf /home/ubuntu/.kube/config
  chown -R ubuntu:ubuntu /home/ubuntu/.kube
}

generate_join_command() {
  log "Generating worker join command"

  kubeadm token create --print-join-command > /tmp/kubeadm-join-command.sh
  chmod 600 /tmp/kubeadm-join-command.sh

  echo "Join command saved to:"
  echo "/tmp/kubeadm-join-command.sh"
}

verify_control_plane() {
  log "Verifying control plane"

  sudo -u ubuntu kubectl get nodes
}

main() {
  require_root
  require_master_private_ip "$@"

  local master_private_ip="$1"
  local pod_cidr="${2:-192.168.0.0/16}"

  init_control_plane "${master_private_ip}" "${pod_cidr}"
  configure_kubectl_for_ubuntu
  generate_join_command
  verify_control_plane

  log "Control plane initialization completed"
}

main "$@"
