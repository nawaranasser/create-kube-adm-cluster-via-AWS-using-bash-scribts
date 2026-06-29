#!/usr/bin/env bash

set -euo pipefail

CALICO_VERSION="${CALICO_VERSION:-v3.32.0}"
CALICO_URL="https://raw.githubusercontent.com/projectcalico/calico/${CALICO_VERSION}/manifests/calico.yaml"

log() {
  echo
  echo "========== $1 =========="
}

require_kubectl() {
  if ! command -v kubectl >/dev/null 2>&1; then
    echo "kubectl is not installed or not found in PATH"
    exit 1
  fi
}

install_calico() {
  log "Installing Calico CNI"

  curl -L "${CALICO_URL}" -o /tmp/calico.yaml
  kubectl apply -f /tmp/calico.yaml
}

wait_for_system_pods() {
  log "Waiting for kube-system pods"

  echo "Waiting 60 seconds for Calico and CoreDNS pods to start..."
  sleep 60
}

verify_cluster_networking() {
  log "Verifying nodes"

  kubectl get nodes

  log "Verifying kube-system pods"

  kubectl get pods -n kube-system -o wide
}

main() {
  require_kubectl
  install_calico
  wait_for_system_pods
  verify_cluster_networking

  log "Calico installation completed"
}

main "$@"
