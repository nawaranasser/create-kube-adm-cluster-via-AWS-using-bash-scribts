
#!/usr/bin/env bash

set -euo pipefail

APP_NAME="${APP_NAME:-nginx-demo}"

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

show_nodes() {
  log "Cluster nodes"
  kubectl get nodes -o wide
}

show_system_pods() {
  log "Kubernetes system pods"
  kubectl get pods -n kube-system -o wide
}

show_app_pods() {
  log "Application pods"
  kubectl get pods -o wide
}

show_app_service() {
  log "Application service"

  if kubectl get service "${APP_NAME}" >/dev/null 2>&1; then
    kubectl get service "${APP_NAME}"

    echo
    echo "NodePort:"
    kubectl get service "${APP_NAME}" -o jsonpath='{.spec.ports[0].nodePort}'
    echo
  else
    echo "Service ${APP_NAME} not found."
  fi
}

main() {
  require_kubectl
  show_nodes
  show_system_pods
  show_app_pods
  show_app_service

  log "Cluster verification completed"
}

main "$@"
