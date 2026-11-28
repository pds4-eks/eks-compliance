# Project Decisions



## Decision 1: GitHub Repository Visibility

- **Choice:** Private repository

- **Reason:** Keep project source code and internal work accessible only to team members.

- **Date:** 2026-11-28



## Decision 2: Infrastructure Provisioning

- **Choice:** Terraform

- **Reason:** Automate and reproduce AWS infrastructure provisioning.



## Decision 3: Kubernetes Security Auditing

- **Tools:** Kubescape, kube-bench, Trivy

- **Reason:** Evaluate Kubernetes security posture, CIS compliance, and container vulnerabilities.



## Decision 4: GitHub Automation

- **Choice:** GitHub Actions

- **Reason:** Automate security scans and compliance reporting.



## Decision 5: Vulnerable Kubernetes Environment

- **Choice:** Kubernetes Goat deployed only in a local kind cluster.

- **Reason:** Safely study Kubernetes vulnerabilities without exposing EKS to intentionally vulnerable workloads.


## 2026-11-28 : audit initial de Goat sur kind (A6)
- Version de Goat utilisée : commit 723a0db478f050d173d23b4ce5044b65bce0bdd0
- Kubescape, framework NSA, score sur les fichiers de k8s/goat/original : 57,97 %
- Kubescape, framework NSA, score sur le cluster kind (3 namespaces de Goat) : 50,22 %
- Score de chaque workload : voir audits/avant/kind/par-workload/
- Constat : insecure-rbac obtient 100 % alors que c'est un workload dangereux. Le score seul ne suffit pas : le portail ajoutera des règles sur les champs et les types d'objets interdits.
