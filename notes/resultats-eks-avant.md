# Audit initial sur EKS (2026-11-29)

Cluster : pds-eks, Kubernetes 1.35, deux nœuds c7i-flex.large dans des sous-réseaux privés. Aucun workload de Goat déployé.

## kube-bench (nœuds, variante EKS)
| Section | PASS | FAIL | WARN |
| --- | --- | --- | --- |
| controlplane | 0 | 0 | 1 |
| node | 12 | 1 | 0 |
| policies | 0 | 0 | 20 |
| managedservices | 0 | 0 | 12 |
| Total | 12 | 1 | 33 |

Les WARN sont des contrôles manuels. La section controlplane est gérée par AWS.

## Kubescape, framework CIS EKS (cluster)
Score : 39,9 %. Couverture : 34 contrôles évalués sur 49. Les 15 autres (kubelet, CNI) exigent l'opérateur Kubescape, non installé : ils sont couverts par kube-bench.
Ce score n'est pas comparable à celui du framework NSA sur les fichiers de Goat (58 %).

## Pod Security (dry-run des originaux de Goat sur goat-secure)
Voir audits/avant/eks/psa-dryrun-originaux.txt : mêmes violations que sur kind. Démonstration du blocage : audits/avant/eks/demo-blocage.txt.

## Contrôle en échec de kube-bench
[FAIL] 3.2.7 Ensure that the --eventRecordQPS argument is set to 0 or a level which ensures appropriate event capture (Automated)
