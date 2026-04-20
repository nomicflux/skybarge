#!/usr/bin/env bash
set -euo pipefail

CLUSTER=skybarge
IMAGE=skybarge:dev
NAMESPACE=skybarge
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

cd "$REPO_ROOT"

if ! kind get clusters 2>/dev/null | grep -qx "$CLUSTER"; then
  echo ">> creating kind cluster '$CLUSTER'"
  kind create cluster --name "$CLUSTER"
fi

echo ">> building image $IMAGE"
docker build -t "$IMAGE" .

echo ">> loading image into kind"
kind load docker-image "$IMAGE" --name "$CLUSTER"

echo ">> applying manifests"
kubectl apply -f deploy/k8s/

echo ">> restarting statefulset"
kubectl -n "$NAMESPACE" rollout restart statefulset/skybarge
kubectl -n "$NAMESPACE" rollout status statefulset/skybarge

echo ">> pods:"
kubectl -n "$NAMESPACE" get pods
