# Incidents et solutions

Erreurs rencontrées pendant la mise en place de la CI, et ce qui les a réglées.

## 2026-12-03 — `Error: Saved plan is stale` à l'apply
- Cause : l'apply du plan avait déjà réussi ; le second `terraform apply tfplan` a été refusé car le state avait changé.
- Solution : lire la fin du premier apply (`Apply complete!`) avant de relancer. Après un apply, supprimer `tfplan`.

## 2026-12-03 — `kubectl` en timeout après la création du cluster
- Cause : l'IP publique avait changé depuis `admin_cidrs`.
- Solution : mettre à jour `admin_cidrs`, relire le plan (1 modification en place), appliquer, attendre une minute.

## 2026-12-04 — `gate-offline` en échec en 0 seconde
- Cause : le workflow utilisait `actions/setup-python`, absente de la liste d'actions autorisées du dépôt.
- Solution : retirer l'action et utiliser le Python du runner.

## 2026-12-04 — Pushes sans nouveaux contrôles
- Cause : la PR #12 avait déjà été fusionnée ; GitHub ne relit plus une PR fusionnée.
- Solution : reprendre les commits (`git cherry-pick`) dans une nouvelle PR.

## 2026-12-04 — PR #12, #13 et #14 fusionnées sans review
- Cause : le ruleset de `main` est désactivé et ne contenait que deux règles.
- Solution : activer le ruleset du guide (1 review, contrôles obligatoires). À valider avec l'équipe.

## 2026-12-06 — `test-oidc` : `Not authorized to perform sts:AssumeRoleWithWebIdentity`
- Cause : le dépôt utilise un `sub` OIDC immuable (`use_immutable_subject: true`). GitHub envoie `repo:<organisation>@<id>/<dépôt>@<id>:ref:refs/heads/main`, et non le format par nom utilisé dans la condition du rôle.
- Détection : `gh api repos/pds4-eks/eks-compliance/actions/oidc/customization/sub` donne le préfixe. CloudTrail ne montre que `AccessDenied`, sans le `sub`.
- Solution : variable `github_sub_prefix` dans `terraform/oidc` (PR #24). La condition reste limitée à la branche `main` de ce dépôt.

## 2026-12-06 — `apply` de `terraform/oidc` : `LimitExceeded: Cannot exceed quota for PolicySize: 6144`
- Cause : l'ajout du statement `Ec2Instances` a fait dépasser la limite de 6144 caractères d'une politique IAM gérée.
- Solution : répartir les mêmes droits en deux politiques (3478 et 2740 caractères), attachées au même rôle (PR #26). Vérifier la taille avant de pousser : `terraform show -json tfplan | jq` sur `change.after.policy`.

## 2026-12-06 — `compliance-scan` : `CreateNodegroup` refusé (« not authorized to launch instances with this launch template »)
- Cause : EKS lance les instances avec les droits de l'appelant, et `ec2:RunInstances` manquait dans la politique du rôle de la CI. CloudTrail a aussi relevé `ec2:DisassociateAddress`.
- Détection : `aws sts decode-authorization-message` sur le message du journal (action `RunInstances`, `explicitDeny: false`), puis lecture de tous les refus dans CloudTrail.
- Solution : statement `Ec2Instances` limité à `eu-north-1` (PR #25).

## 2026-12-06 — `compliance-scan` : `Failed to validate if SLR: AWSServiceRoleForAmazonEKSNodegroup already exists due to missing permissions for 'iam:GetRole'`
- Cause : le statement `IamRoles` ne couvrait que les rôles `pds-eks-cluster-*` et `default-eks-node-group-*`, pas les rôles liés au service EKS.
- Solution : statement `IamRolesLiesEks`, limité aux deux rôles liés `AWSServiceRoleForAmazonEKS` et `AWSServiceRoleForAmazonEKSNodegroup` (PR #27).
- Méthode : la politique n'avait jamais été testée sur AWS. Chaque refus coûte un cycle d'environ 18 minutes. Après un échec, vérifier d'abord que tout est détruit (state, clusters, NAT, IP élastiques, volumes, journaux), puis décoder le message et lire CloudTrail avant de corriger.

## 2026-12-07 — Run `compliance-scan` interrompu : cluster, journal et alias KMS laissés hors du state
- Cause : un run lancé pour tester la courbe a été supprimé en plein apply. Le cluster `pds-eks` est resté actif hors du state, le `destroy` de la CI ne l'a pas retiré, et `terraform destroy` en local a échoué en `DependencyViolation` (interface réseau EKS qui retenait le sous-réseau et le groupe de sécurité).
- Solution : attendre la disparition du cluster, relancer `terraform destroy` (10 ressources), puis supprimer à la main le journal `/aws/eks/pds-eks/cluster` (vide) et l'alias KMS `alias/eks/pds-eks`. La clé était déjà en `PendingDeletion`.
- Règle : ne jamais annuler ni supprimer un run `compliance-scan` en cours. Après un cycle interrompu, vérifier cluster, NAT, IP, volumes, journaux et alias KMS avant le suivant, sinon l'`apply` échoue avec « already exists ».

## GitHub Pages indisponible quand le dépôt est privé
- Constat : Pages ne pouvait pas être activé tant que le dépôt était privé (offre gratuite, erreur HTTP 422). Le dépôt était public la veille et est passé en privé sans que l'on sache qui a changé la visibilité ni pourquoi.
- Résolution : dépôt repassé en public, Pages réactivé (`build_type=workflow`), puis rejeu du seul job `publier` (sans coût AWS). La page répond et le rapport ne contient ni ID de compte, ni ARN, ni IP.
- À retenir : ne pas changer la visibilité du dépôt sans en parler à l'équipe. Un dépôt public expose aussi l'historique git et les journaux des runs.

## Verrou du state Terraform après l'annulation d'un run
- Constat : un run de `compliance-scan` a été annulé pendant l'`apply` (2026-12-07, verrou créé à 08:41 UTC par le runner). Le runner a été arrêté avant de libérer le verrou et avant que le cluster soit détruit : le cluster `pds-eks`, un NAT gateway, une IP élastique et un log group sont restés (52 ressources dans le state), soit environ 0,40 $/h. Un `terraform destroy` local échouait avec « Error acquiring the state lock » (HTTP 412).
- Résolution : vérification qu'aucun run n'était `in_progress` ni `queued`, `terraform force-unlock` avec l'ID du verrou, puis `terraform destroy` en local. Contrôle final : state à 0, aucun cluster, NAT ni IP élastique.
- À retenir : ne jamais annuler ni supprimer un run en cours. Si un run doit être arrêté, laisser le job `destroy` finir. Ne forcer le déverrouillage qu'après avoir vérifié qu'aucun run n'écrit sur le state, puis contrôler les ressources restantes à la main.
