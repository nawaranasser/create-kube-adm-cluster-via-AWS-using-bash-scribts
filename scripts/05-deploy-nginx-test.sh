#!/usr/bin/env bash

set -euo pipefail

APP_NAME="${APP_NAME:-nginx-demo}"
APP_IMAGE="${APP_IMAGE:-nginx}"
REPLICAS="${REPLICAS:-3}"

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

create_or_update_deployment() {
  log "Creating nginx deployment"

  if kubectl get deployment "${APP_NAME}" >/dev/null 2>&1; then
    echo "Deployment ${APP_NAME} already exists. Skipping create."
  else
    kubectl create deployment "${APP_NAME}" --image="${APP_IMAGE}"
  fi
}

scale_deployment() {
  log "Scaling deployment to ${REPLICAS} replicas"

  kubectl scale deployment "${APP_NAME}" --replicas="${REPLICAS}"
  kubectl rollout status deployment/"${APP_NAME}"
}

show_pods() {
  log "Showing nginx pods distribution"

  kubectl get pods -o wide
}

create_or_update_service() {
  log "Creating NodePort service"

  if kubectl get service "${APP_NAME}" >/dev/null 2>&1; then
    echo "Service ${APP_NAME} already exists. Skipping expose."
  else
    kubectl expose deployment "${APP_NAME}" --type=NodePort --port=80
  fi
}

show_service() {
  log "Showing nginx service"

  kubectl get service "${APP_NAME}"

  echo
  echo "NodePort:"
  kubectl get service "${APP_NAME}" -o jsonpath='{.spec.ports[0].nodePort}'
  echo
}

main() {
  require_kubectl
  create_or_update_deployment
  scale_deployment
  show_pods
  create_or_update_service
  show_service

  log "nginx test deployment completed"
}

main "$@"
