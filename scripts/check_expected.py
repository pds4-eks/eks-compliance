#!/usr/bin/env python3
"""Vérifie que le portail prend les décisions attendues (test de non-régression)."""
import json
import pathlib
import sys

expected = set(pathlib.Path("k8s/workloads/expected-refused.txt").read_text().split())
rows = json.loads(pathlib.Path("reports/gate.json").read_text(encoding="utf-8"))
problems = []
for r in rows:
    refused = r["statut"] == "REFUSÉ"
    if r["workload"] in expected and not refused:
        problems.append(f"{r['workload']} devrait être refusé")
    if r["workload"] not in expected and refused:
        problems.append(f"{r['workload']} devrait être approuvé : {r['motif']}")
if problems:
    sys.exit("\n".join(problems))
print("Décisions du portail conformes aux attentes.")
