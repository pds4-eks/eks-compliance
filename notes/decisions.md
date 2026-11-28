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

