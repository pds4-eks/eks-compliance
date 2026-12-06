#!/usr/bin/env python3
"""Génère docs/index.html, docs/history.csv et reports/summary.md.

Lit reports/ (résultats bruts). N'écrit dans docs/ que des chiffres et des noms
de workloads : jamais d'identifiant de compte AWS, d'ARN ni d'adresse IP,
car une page GitHub Pages est publique.
"""
import csv
import datetime
import html
import json
import os
import pathlib
import re

REPORTS = pathlib.Path(os.environ.get("REPORTS_DIR", "reports"))
DOCS = pathlib.Path(os.environ.get("DOCS_DIR", "docs"))
THRESHOLD = float(os.environ.get("THRESHOLD", "85"))
KUBESCAPE_VERSION = os.environ.get("KUBESCAPE_VERSION", "inconnue")


def load(name):
    p = REPORTS / name
    return json.loads(p.read_text(encoding="utf-8")) if p.exists() else None


def score_of(data):
    summary = (data or {}).get("summaryDetails", {})
    value = summary.get("complianceScore", summary.get("score"))
    return float(value) if value is not None else None


def trivy_counts(data):
    if not data or not data.get("items"):
        return None, None  # Trivy Operator absent : rien n'a été mesuré
    crit = high = 0
    for item in (data or {}).get("items", []):
        s = item.get("report", {}).get("summary", {})
        crit += int(s.get("criticalCount", 0))
        high += int(s.get("highCount", 0))
    return crit, high


def kube_bench_counts():
    p = REPORTS / "kube-bench.txt"
    if not p.exists():
        return None
    counts = {"PASS": 0, "FAIL": 0, "WARN": 0}
    for line in p.read_text(encoding="utf-8", errors="replace").splitlines():
        m = re.match(r"\[(PASS|FAIL|WARN)\]", line.strip())
        if m:
            counts[m.group(1)] += 1
    return counts


def gate_table():
    data = load("gate.json")
    if not data:
        return "<p>Résultat du portail non disponible.</p>"
    rows = []
    for r in data:
        statut = r.get("statut", "")
        motif = r.get("motif", "") if statut == "REFUSÉ" else ""
        values = (r.get("workload", ""), f"{r.get('score', '')} %", statut, motif)
        rows.append("<tr>" + "".join(f"<td>{html.escape(str(v))}</td>" for v in values) + "</tr>")
    return ("<h2>Workloads déployés et refusés</h2><table>"
            "<tr><th>Workload</th><th>Score</th><th>Statut</th><th>Motif</th></tr>"
            + "".join(rows) + "</table>")


def update_history(today, score, crit, high):
    DOCS.mkdir(parents=True, exist_ok=True)
    path = DOCS / "history.csv"
    rows = []
    if path.exists():
        with path.open(encoding="utf-8", newline="") as f:
            rows = [r for r in csv.reader(f) if r and r[0] != "date" and r[0] != today]
    rows.append([today, round(score, 1),
                 "" if crit is None else crit, "" if high is None else high])
    with path.open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(["date", "score", "cve_critiques", "cve_hautes"])
        w.writerows(rows)
    return rows


def sparkline(rows):
    values = [float(r[1]) for r in rows]
    if len(values) < 2:
        return "<p>Courbe disponible dès la deuxième exécution (history.csv).</p>"
    w, h = 400, 100
    step = w / (len(values) - 1)
    pts = " ".join(f"{i * step:.1f},{h - (v / 100) * h:.1f}" for i, v in enumerate(values))
    return (f'<svg viewBox="0 0 {w} {h}" width="{w}" height="{h}" role="img" '
            f'aria-label="Évolution du score">'
            f'<polyline fill="none" stroke="currentColor" stroke-width="2" points="{pts}"/></svg>')


def main():
    data = load("kubescape-cluster.json")
    score = score_of(data)
    if score is None:
        raise SystemExit("Score Kubescape introuvable dans reports/kubescape-cluster.json")
    cis = score_of(load("kubescape-cis-eks.json"))
    crit, high = trivy_counts(load("trivy-vulnerabilities.json"))
    bench = kube_bench_counts()
    today = datetime.date.today().isoformat()
    rows = update_history(today, score, crit, high)

    cis_txt = f"{cis:.1f} %" if cis is not None else "non mesuré"
    crit_txt = "non mesuré" if crit is None else str(crit)
    high_txt = "non mesuré" if high is None else str(high)
    bench_txt = (f"{bench['PASS']} réussis, {bench['FAIL']} échecs, {bench['WARN']} avertissements"
                 if bench else "non disponible")
    status = "au-dessus du seuil" if score >= THRESHOLD else "SOUS LE SEUIL"

    page = f"""<!doctype html>
<html lang="fr"><head><meta charset="utf-8"><title>Conformité du cluster</title>
<style>body{{font-family:system-ui,sans-serif;max-width:760px;margin:2rem auto;padding:0 1rem}}
table{{border-collapse:collapse;width:100%}}td,th{{border:1px solid #888;padding:.3rem .5rem;text-align:left}}</style>
</head><body>
<h1>Conformité du cluster</h1>
<p>Date : {today}. Outil : Kubescape {html.escape(KUBESCAPE_VERSION)}.</p>
<p>Score NSA (goat-secure) : <b>{score:.1f} %</b> ({status}, seuil {THRESHOLD:g} %).</p>
<p>Score CIS EKS (cluster entier) : {cis_txt}.</p>
<p>CVE des images : {crit_txt} critiques, {high_txt} hautes.</p>
<p>kube-bench : {bench_txt}.</p>
{gate_table()}
<h2>Évolution</h2>
{sparkline(rows)}
<p><a href="history.csv">Historique des scores</a></p>
</body></html>"""
    (DOCS / "index.html").write_text(page, encoding="utf-8")

    REPORTS.mkdir(parents=True, exist_ok=True)
    run_url = ""
    if os.environ.get("GITHUB_RUN_ID"):
        run_url = (f"{os.environ.get('GITHUB_SERVER_URL', 'https://github.com')}/"
                   f"{os.environ.get('GITHUB_REPOSITORY', '')}/actions/runs/{os.environ['GITHUB_RUN_ID']}")
    summary = (f"Score NSA (goat-secure) : {score:.1f} % pour un seuil de {THRESHOLD:g} %.\n\n"
               f"- Date : {today}\n- Score CIS EKS : {cis_txt}\n"
               f"- CVE critiques : {crit_txt}, hautes : {high_txt}\n- kube-bench : {bench_txt}\n"
               + (f"- Exécution : {run_url}\n" if run_url else ""))
    (REPORTS / "summary.md").write_text(summary, encoding="utf-8")
    print(f"Rapport écrit : docs/index.html (score {score:.1f} %)")


if __name__ == "__main__":
    main()
