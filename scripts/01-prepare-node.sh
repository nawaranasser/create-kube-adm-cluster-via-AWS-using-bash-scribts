#!/usr/bin/env bash

set -e -u -o pipefail

log() {
  echo
  echo "========== $1 =========="
}

require_root() {
  if [ "$(id -u)" -ne 0 ]; then
    echo "This script must be run as root. Use: sudo bash scripts/01-prepare-node.sh"
    exit 1
  fi
}

configure_hostname() {
  local node_name="${1:-}"

  if [ -n "$node_name" ]; then
    log "Setting hostname to ${node_name}"
    hostnamectl set-hostname "$node_name"
  else
    log "No hostname argument provided, keeping current hostname"
  fi
}


disable_swap() {
  log "Disabling swap"

  swapoff -a

  if grep -q " swap " /etc/fstab; then
    sed -i '/ swap / s/^/#/' /etc/fstab
  fi
}

install_basic_packages() {
  log "Installing basic packages"

  apt-get update
  apt-get install -y apt-transport-https ca-certificates curl gpg
}

configure_kernel_modules() {
  log "Configuring kernel modules"

  cat <<EOC > /etc/modules-load.d/k8s.conf
overlay
br_netfilter
EOC

  modprobe overlay
  modprobe br_netfilter
}

configure_sysctl() {
  log "Configuring sysctl networking settings"

  cat <<EOC > /etc/sysctl.d/k8s.conf
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
EOC

  sysctl --system
}

install_containerd() {
  log "Installing and configuring containerd"

  apt-get update
  apt-get install -y containerd

  mkdir -p /etc/containerd
  containerd config default > /etc/containerd/config.toml

  sed -i "s/SystemdCgroup = false/SystemdCgroup = true/" /etc/containerd/config.toml

  systemctl restart containerd
  systemctl enable containerd
}

install_kubernetes_tools() {
  log "Installing kubeadm, kubelet, and kubectl"

  mkdir -p -m 755 /etc/apt/keyrings

  if [ ! -f /etc/apt/keyrings/kubernetes-apt-keyring.gpg ]; then
    curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.34/deb/Release.key \
      | gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
  fi

  cat <<EOC > /etc/apt/sources.list.d/kubernetes.list
deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.34/deb/ /
EOC

  apt-get update
  apt-get install -y kubelet kubeadm kubectl
  apt-mark hold kubelet kubeadm kubectl
}

verify_installation() {
  log "Verifying installation"

  echo "containerd:"
  systemctl is-active containerd

  echo
  echo "kubeadm:"
  kubeadm version -o short

  echo
  echo "kubelet:"
  kubelet --version

  echo
  echo "kubectl:"
  kubectl version --client
}

main() {
  require_root
  configure_hostname "${1:-}"
  install_basic_packages
  disable_swap
  configure_kernel_modules
  configure_sysctl
  install_containerd
  install_kubernetes_tools
  verify_installation

  log "Node preparation completed successfully"
}

main "$@"
