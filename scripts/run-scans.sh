#!/usr/bin/env bash
# Scans d'une exécution : écrit les résultats bruts dans reports/.
# Agit sur le cluster actif de kubectl (contexte pds-eks par défaut).
set -euo pipefail

EXPECTED_CONTEXT="${EXPECTED_CONTEXT:-pds-eks}"
NS="${SCAN_NAMESPACE:-goat-secure}"
OUT="${REPORTS_DIR:-reports}"

if [ "$(kubectl config current-context)" != "$EXPECTED_CONTEXT" ]; then
  echo "Contexte kubectl inattendu : $(kubectl config current-context) (attendu : $EXPECTED_CONTEXT)" >&2
  exit 1
fi
mkdir -p "$OUT"

echo "== Kubescape NSA sur $NS"
kubescape scan framework nsa --include-namespaces "$NS" \
  --format json --format-version v2 --output "$OUT/kubescape-cluster.json"

# cis-eks-t1.2.0 n'existe pas dans Kubescape 4.0.21 : le référentiel valide est t1.8.0.
echo "== Kubescape CIS EKS (cluster entier)"
kubescape scan framework cis-eks-t1.8.0 \
  --format json --format-version v2 --output "$OUT/kubescape-cis-eks.json"

echo "== Trivy Operator (si installé)"
if kubectl get crd vulnerabilityreports.aquasecurity.github.io >/dev/null 2>&1; then
  kubectl get vulnerabilityreports -n "$NS" -o json > "$OUT/trivy-vulnerabilities.json"
  kubectl get configauditreports -n "$NS" -o json > "$OUT/trivy-configaudit.json"
else
  echo "Trivy Operator absent : rapports de vulnérabilités ignorés."
fi

echo "== kube-bench"
if [ -f k8s/kube-bench/job-eks.yaml ]; then
  JOB=$(kubectl apply -f k8s/kube-bench/job-eks.yaml -o name | grep -i '^job' | head -1)
  if kubectl wait --for=condition=complete "$JOB" -n default --timeout=300s; then
    kubectl logs "$JOB" -n default > "$OUT/kube-bench.txt"
  else
    echo "kube-bench non terminé dans le délai : résultat ignoré." >&2
  fi
  kubectl delete -f k8s/kube-bench/job-eks.yaml --ignore-not-found
else
  echo "k8s/kube-bench/job-eks.yaml introuvable : kube-bench ignoré."
fi

echo "Scans terminés. Fichiers :"
ls -1 "$OUT"
