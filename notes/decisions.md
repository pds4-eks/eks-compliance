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


## Exceptions Trivy (terraform-check)

Le scan `trivy config` de la CI ignore trois alertes, listées dans `.trivyignore.yaml` avec une date d'expiration. À revoir avant le 2027-03-01.

- AWS-0132 (HIGH), `bootstrap/main.tf` : le bucket d'état n'utilise pas de clé KMS gérée par le client. Il existe déjà et porte le state partagé, donc il n'est pas modifié.
- AWS-0040 (CRITICAL), module EKS : l'API est publique, mais limitée à `admin_cidrs` en `/32`. Trivy ne voit pas la variable. L'endpoint privé (bastion ou VPN) reste une amélioration à étudier.
- AWS-0104 (CRITICAL), module EKS, règle `egress_all` des nœuds : sortie vers `0.0.0.0/0` nécessaire pour tirer les images par le NAT gateway.

## ID de compte AWS et IP dans l'historique public
- Constat : deux commits (`a1691cb`, `293192d`) contiennent l'ID de compte AWS, des ARN de ressources et une adresse IP d'administration. Aucune clé d'accès, aucun secret, aucun fichier d'état (vérifié). Absents de `main` et de la page publiée.
- Les ressources citées sont détruites (cluster du 29 novembre).
- Décision proposée : accepter, ne pas réécrire l'historique (force-push, SHA changés, PR cassées, copies déjà en cache). À valider par Omar et Adem.
- Règle : ne jamais committer d'ID de compte, d'ARN ni d'IP. Les sorties d'audit passent par un masquage avant commit.
