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
