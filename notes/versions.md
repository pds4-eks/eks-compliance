# Versions des outils

Une section par poste. Ne pas mettre à jour entre l'audit initial et l'état final (section 3.4 du guide).

## Poste @OmarBenTiba (WSL 2, Ubuntu 24.04), relevé le 2026-11-29

| Outil | Version | Remarque |
|---|---|---|
| git | 2.43.0 | |
| gh | 2.106.0 | |
| Docker | 29.1.3 | paquet Ubuntu docker.io (moteur dans WSL) |
| kind | 0.33.0 | release stable, SHA-256 vérifié |
| Image kind | kindest/node:v1.37.0 | |
| AWS CLI | 2.36.40 | |
| Terraform | 1.17.2 | ≥ 1.11 requis (use_lockfile) |
| kubectl | 1.37.3 | à garder à ±1 mineure de la version EKS |
| Helm | 3.22.1 | |
| Kubescape | 4.0.21 | script lu avant exécution, ~/.kubescape/bin |
| Trivy | 0.76.2 | version épinglée, SHA-256 vérifié ; 0.69.4–0.69.6 compromises (CVE-2026-33634) |
| jq | 1.7 | |
| Python | 3.12.3 | |
