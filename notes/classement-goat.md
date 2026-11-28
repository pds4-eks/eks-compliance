# Classement des workloads de Kubernetes Goat

Source : audit initial sur kind (framework NSA, Goat commit 723a0db).

| Workload | Score | Violations Pod Security | Classe | Décision |
| --- | --- | --- | --- | --- |
| system-monitor | 60 | 4 communes, hostPID, hostIPC, privilégié, hostPath | A | Refusé par conception |
| health-check | 65 | 4 communes, privilégié, 3 hostPath | A | Refusé par conception |
| docker-bench-security | 55 | 4 communes, host namespaces, privilégié, 10 hostPath | A | Refusé par conception |
| kube-bench-security | 55 | 4 communes, hostPID, hostPath | A | Refusé par conception |
| insecure-rbac | 100 | Aucune (pas de pod) | A | Refusé (type d'objet interdit) |
| hunger-check | 57,5 | 4 communes | B | À corriger |
| cache-store | 55 | 4 communes | B | À corriger |
| internal-proxy | 70 | 4 communes | B | À corriger |
| kubernetes-goat-home | 70 | 4 communes | B | À corriger |
| poor-registry | 70 | 4 communes | B ou C | À évaluer |
| build-code | 70 | 4 communes | B ou C | À évaluer |
| batch-check | 60 | 4 communes | À évaluer | À évaluer |
| hidden-in-layers | 60 | 4 communes | C | Image à scanner (Trivy) |
