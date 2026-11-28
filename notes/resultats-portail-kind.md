# Résultat du portail de conformité sur kind

Date : 2026-11-28. Cluster : kind, namespace `goat-secure` avec Pod Security `restricted`.
Outil : `scripts/gate.py`, framework NSA de Kubescape, seuil de 85 %.
Archive des décisions : `audits/apres/kind/gate.json` et `gate.md`.

## Ce qui a été fait
Le portail a été lancé trois fois sur les 11 workloads de `k8s/workloads/` : `--offline` (porte 1 seule), sans option (porte 1 puis dry-run Pod Security), puis `--apply` (déploiement réel). Les trois lancements donnent les mêmes décisions, et `check_expected.py` les confirme.

## Décisions
| Workload | Score | Décision | Motif |
| --- | --- | --- | --- |
| batch-check, build-code, cache-store, hidden-in-layers | 100 % | Déployé | |
| hunger-check, internal-proxy, kubernetes-goat-home, poor-registry | 100 % | Déployé | |
| health-check | 65 % | Refusé | Champs interdits : conteneur privilégié, volume hostPath |
| insecure-rbac | 100 % | Refusé | Type d'objet non autorisé : ClusterRoleBinding |
| system-monitor | 60 % | Refusé | Type d'objet non autorisé : Secret |

## Lecture
- `insecure-rbac` obtient 100 % et est refusé : sans la liste blanche de types d'objets, le score seul l'aurait laissé passer.
- Le score ne classe pas les workloads par dangerosité : `system-monitor` (60 %) dépasse `cache-store` (55 % à l'origine).

## Limites
- Le démarrage réel a été observé en `Running` pour sept workloads ; `poor-registry` était encore en `ContainerCreating` au moment de la capture, à confirmer.
- 100 % signifie une configuration conforme, pas l'absence de vulnérabilités : les images n'ont pas encore été scannées par Trivy.
- Les NetworkPolicy sont présentes ; leur effet réel dépend du plugin réseau du cluster.
- Ces résultats viennent de kind : la mesure sur EKS reste à faire.
