#!/usr/bin/env python3
"""Ouvre (ou commente) une issue si le score Kubescape passe sous le seuil.

Jamais une issue par exécution : on cherche d'abord une issue ouverte du même
titre et on la commente. DRY_RUN=1 affiche l'action sans toucher à GitHub.
Variables : THRESHOLD (défaut 85), GH_TOKEN et GH_REPO (fournis par le workflow).
"""
import json
import os
import pathlib
import subprocess
import sys

REPORTS = pathlib.Path(os.environ.get("REPORTS_DIR", "reports"))
THRESHOLD = float(os.environ.get("THRESHOLD", "85"))
TITLE = "Score de conformité sous le seuil"
DRY = os.environ.get("DRY_RUN") == "1"


def gh(*args):
    if DRY:
        print("[DRY_RUN] gh " + " ".join(args))
        return ""
    return subprocess.run(["gh", *args], check=True, capture_output=True, text=True).stdout


def main():
    path = REPORTS / "kubescape-cluster.json"
    if not path.exists():
        sys.exit("reports/kubescape-cluster.json introuvable")
    summary = json.loads(path.read_text(encoding="utf-8")).get("summaryDetails", {})
    score = float(summary.get("complianceScore", summary.get("score", -1)))
    if score < 0:
        sys.exit("Score introuvable dans le rapport Kubescape")
    if score >= THRESHOLD:
        print(f"Score {score:.1f} % au-dessus du seuil de {THRESHOLD:g} % : aucune issue.")
        return

    body = REPORTS / "summary.md"
    if not body.exists():
        body.write_text(f"Score {score:.1f} % sous le seuil de {THRESHOLD:g} %.\n", encoding="utf-8")

    existing = json.loads(gh("issue", "list", "--state", "open", "--limit", "50",
                             "--json", "number,title") or "[]")
    number = next((i["number"] for i in existing if i["title"] == TITLE), None)
    if number:
        gh("issue", "comment", str(number), "--body-file", str(body))
        print(f"Issue #{number} commentée (score {score:.1f} %).")
        return
    try:
        gh("issue", "create", "--title", TITLE, "--body-file", str(body), "--label", "compliance")
    except subprocess.CalledProcessError:
        gh("issue", "create", "--title", TITLE, "--body-file", str(body))
    print(f"Issue ouverte (score {score:.1f} %).")


if __name__ == "__main__":
    main()
