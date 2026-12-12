#!/usr/bin/env bash
set -euo pipefail
# Intended for a disposable local kind cluster. Use an unused namespace.
cluster_context=$(kubectl config current-context)
[[ "$cluster_context" == kind-* ]] || { echo 'Select a disposable kind context first.' >&2; exit 1; }
namespace="lab-web-$RANDOM-$$"
kubectl create namespace "$namespace"
trap 'kubectl delete namespace "$namespace" --wait=false >/dev/null' EXIT
release=(web labs/kubernetes -n "$namespace" --wait --timeout 3m)
check_page() {
  kubectl -n "$namespace" rollout status deployment/web --timeout=90s
  local count
  count=$(kubectl -n "$namespace" get deployment web -o jsonpath='{.status.readyReplicas}')
  test "$count" = 2
  kubectl -n "$namespace" exec deployment/web -- wget -qO- http://web/ | grep -F "$1"
  printf 'PASS  Two ready replicas, service returned "%s"\n' "$1"
}
helm lint labs/kubernetes
helm install "${release[@]}"
check_page 'The lab is ready.'
helm upgrade "${release[@]}" --set-string 'message=Second release.'
check_page 'Second release.'
helm rollback web 1 -n "$namespace" --wait --timeout 3m
check_page 'The lab is ready.'
echo 'PASS  Helm upgrade and rollback verified over HTTP'
