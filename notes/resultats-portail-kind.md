# Résultat du portail de conformité sur kind

Date : 2026-11-28. Cluster : kind (`kind-goat`), namespace `goat-secure` avec Pod Security `restricted`.
Outil : `scripts/gate.py`, framework NSA de Kubescape, seuil de 85 %.

## Ce que montre la capture
Le portail a été lancé trois fois sur les 11 workloads de `k8s/workloads/` :
1. `--offline` : porte 1 seulement (types d'objets, champs interdits, score).
2. Sans option : porte 1, puis dry-run Pod Security côté serveur.
3. `--apply` : déploiement réel des workloads approuvés.
Les trois lancements donnent les mêmes décisions. Le test `check_expected.py` confirme qu'elles sont conformes aux attentes.

## Décisions
| Workload | Score | Décision | Motif |
| --- | --- | --- | --- |
| batch-check | 100 % | Déployé | |
| build-code | 100 % | Déployé | |
| cache-store | 100 % | Déployé | |
| hidden-in-layers | 100 % | Déployé | |
| hunger-check | 100 % | Déployé | |
| internal-proxy | 100 % | Déployé | |
| kubernetes-goat-home | 100 % | Déployé | |
| poor-registry | 100 % | Déployé | |
| health-check | 65 % | Refusé | Champs interdits : conteneur privilégié, volume hostPath |
| insecure-rbac | 100 % | Refusé | Type d'objet non autorisé : ClusterRoleBinding |
| system-monitor | 60 % | Refusé | Type d'objet non autorisé : Secret |

## Gain mesuré sur les huit workloads corrigés
| Workload | Score original | Score corrigé |
| --- | --- | --- |
| hunger-check | 57,5 % | 100 % |
| cache-store | 55 % | 100 % |
| batch-check | 60 % | 100 % |
| hidden-in-layers | 60 % | 100 % |
| build-code | 70 % | 100 % |
| internal-proxy | 70 % | 100 % |
| kubernetes-goat-home | 70 % | 100 % |
| poor-registry | 70 % | 100 % |

## Lecture
- Les huit workloads de classe B et C passent le portail avec 100 % et démarrent sur kind.
- `insecure-rbac` obtient 100 % mais est refusé : sans la liste blanche de types d'objets, un score seul l'aurait laissé passer.
- `system-monitor` (60 %) et `health-check` (65 %) sont refusés : ils demandent un accès à la machine (privilégié, hostPath).
- Le score ne classe pas les workloads par dangerosité. Le portail combine donc score, types d'objets, champs interdits et Pod Security.

## Limites
- 100 % signifie une configuration conforme, pas l'absence de vulnérabilités : les images n'ont pas encore été scannées par Trivy.
- Les NetworkPolicy sont présentes ; leur effet réel dépend du plugin réseau du cluster.
- Ces résultats viennent de kind : la mesure sur EKS reste à faire (phases P4 et P5).
