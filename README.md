

# EKS Compliance



## Project Overview



This project aims to assess, improve, and continuously monitor the security posture of an Amazon Elastic Kubernetes Service (EKS) cluster.



It combines infrastructure automation, Kubernetes security auditing, workload hardening, and continuous compliance monitoring.



## Objectives



- Provision AWS EKS infrastructure using Terraform.

- Assess Kubernetes security posture.

- Identify configuration weaknesses and container vulnerabilities.

- Apply Kubernetes security hardening.

- Automate security checks using GitHub Actions.

- Generate and publish security compliance reports.



## Security Tools



| Tool | Purpose |

|---|---|

| Terraform | Infrastructure as Code |

| Kubescape | Kubernetes security posture assessment |

| kube-bench | CIS Kubernetes benchmark checks |

| Trivy | Vulnerability and misconfiguration scanning |

| kind | Local Kubernetes environment |

| GitHub Actions | CI/CD and automated security checks |



## Project Structure



    eks-compliance/

    |-- .github/

    |-- terraform/

    |-- k8s/

    |-- scripts/

    |-- audits/

    |-- docs/

    |-- notes/

    |-- README.md



## Security Note



Kubernetes Goat is used exclusively in a local kind cluster for security testing. Intentionally vulnerable workloads must never be deployed to the production EKS environment.



## Project Status



Initial repository setup completed. Infrastructure provisioning, security auditing, hardening, and continuous compliance implementation are planned.



## Academic Year



2026-2027



## Résultats

### Audit initial : l'état avant

Kubescape, framework NSA, sur Kubernetes Goat (13 workloads).

| Mesure | Score | |
| --- | --- | --- |
| Fichiers de Goat | 58 % | `████████████░░░░░░░░` |
| Cluster kind | 50 % | `██████████░░░░░░░░░░` |

### Gain sur les huit workloads corrigés

| Workload | Avant | Après | Gain |
| --- | --- | --- | --- |
| `hunger-check` | `████████████░░░░░░░░` 57,5 % | `████████████████████` 100 % | +42,5 points |
| `cache-store` | `███████████░░░░░░░░░` 55 % | `████████████████████` 100 % | +45 points |
| `batch-check` | `████████████░░░░░░░░` 60 % | `████████████████████` 100 % | +40 points |
| `hidden-in-layers` | `████████████░░░░░░░░` 60 % | `████████████████████` 100 % | +40 points |
| `build-code` | `██████████████░░░░░░` 70 % | `████████████████████` 100 % | +30 points |
| `internal-proxy` | `██████████████░░░░░░` 70 % | `████████████████████` 100 % | +30 points |
| `kubernetes-goat-home` | `██████████████░░░░░░` 70 % | `████████████████████` 100 % | +30 points |
| `poor-registry` | `██████████████░░░░░░` 70 % | `████████████████████` 100 % | +30 points |

### Décisions du portail

| Workload | Score | Décision | Motif |
| --- | --- | --- | --- |
| `batch-check` | 100 % | Déployé | |
| `build-code` | 100 % | Déployé | |
| `cache-store` | 100 % | Déployé | |
| `hidden-in-layers` | 100 % | Déployé | |
| `hunger-check` | 100 % | Déployé | |
| `internal-proxy` | 100 % | Déployé | |
| `kubernetes-goat-home` | 100 % | Déployé | |
| `poor-registry` | 100 % | Déployé | |
| `health-check` | 65 % | Refusé | Conteneur privilégié, volume `hostPath` |
| `insecure-rbac` | 100 % | Refusé | Type d'objet non autorisé : `ClusterRoleBinding` |
| `system-monitor` | 60 % | Refusé | Type d'objet non autorisé : `Secret` |

### Pod Security `restricted`

| Règle | Originaux de Goat | Workloads corrigés |
| --- | --- | --- |
| Pas d'élévation de privilèges (`allowPrivilegeEscalation: false`) | Violée par les 12 originaux qui créent un pod | Respectée |
| Aucune capability (`capabilities.drop: ["ALL"]`) | Violée | Respectée |
| Pas d'utilisateur root (`runAsNonRoot: true`) | Violée | Respectée |
| Filtre des appels système (`seccompProfile: RuntimeDefault`) | Violée | Respectée |
| Conteneur privilégié, `hostPID`, `hostIPC`, `hostNetwork`, volume `hostPath` | Violées par les workloads de classe A | Non corrigeables : refusés |

### Ce qu'il faut en retenir

- **Le score seul ne suffit pas.** `insecure-rbac` obtient 100 % alors que c'est un compte de service aux droits d'administrateur : le portail le refuse par type d'objet. `system-monitor` (privilégié, 60 %) dépasse même `cache-store` (55 % à l'origine).
- **Pod Security bloque les pods, pas les Deployments.** Un Deployment non conforme est accepté avec un avertissement, mais n'obtient jamais de pod. Le portail teste donc en dry-run avant de déployer.
- **100 % veut dire configuration conforme, pas absence de vulnérabilités.** Les images seront analysées par Trivy dans une phase suivante.

## Avancement des tâches du sujet

| Tâche | État |
| --- | --- |
| 1. Étudier CIS, NSA/CISA et les outils | En cours |
| 2. Terraform : cluster EKS et Trivy Operator | À faire |
| 3. Audit initial (Kubescape, kube-bench) et rapport des écarts | Kubescape et classement faits sur kind ; kube-bench à faire sur EKS |
| 4. Pod Security `restricted` et correction des manifestes | Fait sur kind |
| 5. Scan continu des images et rapport sur GitHub Pages | À faire |
| 6. Planification, issue automatique, gain de conformité | À faire |

## Reproduire les résultats

```bash
git clone https://github.com/pds4-eks/eks-compliance.git
cd eks-compliance
kind create cluster --name goat --config kind/goat.yaml
kubectl apply -f k8s/namespaces/goat-secure.yaml
python3 scripts/gate.py --offline
python3 scripts/gate.py
```

Le détail des étapes, les notes de lecture et l'archive des mesures sont dans `notes/` et `audits/`.

## Structure du dépôt

```
eks-compliance/
|-- .github/            workflows et modèles
|-- audits/             résultats archivés (avant et après)
|-- docs/               rapport publié sur GitHub Pages
|-- k8s/
|   |-- goat/original/  manifestes d'origine de Goat, jamais appliqués sur EKS
|   |-- namespaces/     goat-secure, avec Pod Security restricted
|   `-- workloads/      candidats soumis au portail, un dossier par workload
|-- kind/               configuration du cluster local
|-- notes/              décisions, classement, résultats
|-- scripts/            gate.py, check_expected.py
|-- terraform/          infrastructure AWS
`-- README.md
```

## Note de sécurité

Kubernetes Goat contient des applications volontairement vulnérables. Il est utilisé exclusivement sur un cluster kind local. Ses manifestes d'origine ne doivent jamais être déployés sur l'environnement EKS.

## Prochaines étapes

| Phase | Contenu |
| --- | --- |
| P3 | Terraform sur AWS : budget, bootstrap, VPC, EKS, ECR, Trivy Operator |
| P4 | Audit initial sur EKS : kube-bench sur les nœuds, scans des fichiers |
| P5 | Le portail appliqué sur EKS |
| P6 | GitHub Actions : contrôle des pull requests, cycle planifié, destruction du cluster |
| P7 | Rapport sur GitHub Pages, tableaux avant et après, soutenance |

Dernière mise à jour : 2026-11-28.
