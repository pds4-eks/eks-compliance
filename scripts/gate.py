#!/usr/bin/env python3
"""Portail de conformité : ne déploie que les workloads qui passent toutes les portes.

Porte 1 : types d'objets autorisés, champs dangereux interdits, Services internes
          seulement, score Kubescape >= seuil.
Porte 2 : dry-run côté serveur sans avertissement Pod Security (sauf avec --offline).
"""
import argparse
import json
import pathlib
import subprocess
import sys

import yaml

ALLOWED_KINDS = {"Deployment", "Job", "CronJob", "Service", "ServiceAccount",
                 "NetworkPolicy", "ConfigMap"}


def run(cmd):
    return subprocess.run(cmd, capture_output=True, text=True)


def pod_spec(doc):
    """Modèle de pod d'un Deployment, Job ou CronJob, sinon un dictionnaire vide."""
    spec = doc.get("spec") or {}
    if doc.get("kind") == "CronJob":
        spec = (spec.get("jobTemplate") or {}).get("spec") or {}
    return (spec.get("template") or {}).get("spec") or {}


def risky_fields(pod):
    """Champs interdits quel que soit le score : ils donnent accès à la machine."""
    found = set()
    for field in ("hostPID", "hostIPC", "hostNetwork"):
        if pod.get(field):
            found.add(field)
    if any("hostPath" in v for v in pod.get("volumes") or []):
        found.add("volume hostPath")
    for c in (pod.get("containers") or []) + (pod.get("initContainers") or []):
        sc = c.get("securityContext") or {}
        if sc.get("privileged"):
            found.add("conteneur privilégié")
        if (sc.get("capabilities") or {}).get("add"):
            found.add("capabilities ajoutées")
    return sorted(found)


def static_problem(bundle):
    """Motif de refus d'après les fichiers seuls, sinon chaîne vide."""
    for f in sorted(list(bundle.glob("*.yaml")) + list(bundle.glob("*.yml"))):
        for doc in yaml.safe_load_all(f.read_text(encoding="utf-8")):
            if not doc:
                continue
            kind = doc.get("kind", "?")
            if kind not in ALLOWED_KINDS:
                return f"type d'objet non autorisé : {kind}"
            if kind == "Service" and (doc.get("spec") or {}).get("type", "ClusterIP") != "ClusterIP":
                return "Service exposé : seul ClusterIP est autorisé"
            fields = risky_fields(pod_spec(doc))
            if fields:
                return "champs interdits : " + ", ".join(fields)
    return ""


def score_of(bundle, framework, outdir):
    """Score Kubescape (0 à 100) du dossier, ou -1 en cas d'erreur : on refuse dans le doute."""
    out = outdir / f"{bundle.name}.json"
    out.unlink(missing_ok=True)
    run(["kubescape", "scan", "framework", framework, str(bundle),
         "--format", "json", "--format-version", "v2", "--output", str(out)])
    try:
        data = json.loads(out.read_text(encoding="utf-8"))
        return float(data["summaryDetails"]["complianceScore"])
    except (OSError, KeyError, ValueError):
        return -1.0


def psa_problem(bundle, namespace):
    """Motif de refus si le serveur signale une violation Pod Security, sinon chaîne vide."""
    r = run(["kubectl", "apply", "-n", namespace, "--dry-run=server", "-f", str(bundle)])
    text = r.stdout + r.stderr
    hits = [l for l in text.splitlines() if "PodSecurity" in l]
    if hits:
        return hits[0].strip()
    if r.returncode != 0:
        return "dry-run refusé : " + (r.stderr.strip().splitlines() or ["erreur inconnue"])[-1]
    return ""


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--workloads", default="k8s/workloads")
    ap.add_argument("--namespace", default="goat-secure")
    ap.add_argument("--framework", default="nsa")
    ap.add_argument("--threshold", type=float, default=85.0)
    ap.add_argument("--offline", action="store_true", help="sans cluster : porte 1 seulement")
    ap.add_argument("--apply", action="store_true", help="déploie les workloads approuvés")
    args = ap.parse_args()

    outdir = pathlib.Path("reports/gate")
    outdir.mkdir(parents=True, exist_ok=True)
    rows = []
    for bundle in sorted(p for p in pathlib.Path(args.workloads).iterdir() if p.is_dir()):
        score = score_of(bundle, args.framework, outdir)
        reason = static_problem(bundle)
        if not reason and score < args.threshold:
            reason = f"score {score:.1f} % inférieur au seuil de {args.threshold:g} %"
        if not reason and not args.offline:
            reason = psa_problem(bundle, args.namespace)
        status = "REFUSÉ" if reason else "APPROUVÉ"
        if status == "APPROUVÉ" and args.apply and not args.offline:
            r = run(["kubectl", "apply", "-n", args.namespace, "-f", str(bundle)])
            status, reason = ("DÉPLOYÉ", "") if r.returncode == 0 else ("ÉCHEC", r.stderr.strip())
        rows.append({"workload": bundle.name, "score": round(score, 1),
                     "statut": status, "motif": reason})
        print(f"{bundle.name:24} {score:6.1f} %  {status:9} {reason}")

    pathlib.Path("reports/gate.json").write_text(
        json.dumps(rows, indent=2, ensure_ascii=False), encoding="utf-8")
    md = ["| Workload | Score | Statut | Motif |", "| --- | --- | --- | --- |"]
    md += [f"| {r['workload']} | {r['score']} % | {r['statut']} | {r['motif']} |" for r in rows]
    pathlib.Path("reports/gate.md").write_text("\n".join(md) + "\n", encoding="utf-8")
    if not rows or all(r["score"] < 0 for r in rows):
        sys.exit("Aucun score lu : Kubescape est-il installé ?")


if __name__ == "__main__":
    main()
