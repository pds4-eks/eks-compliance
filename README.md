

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



