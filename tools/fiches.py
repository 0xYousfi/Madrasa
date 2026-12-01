#!/usr/bin/env python3
"""Met à jour les fiches de relecture du comité à partir des fichiers de leçon.

Usage : python3 tools/fiches.py

- Fiche existante : seule la section « Texte de la leçon » est réécrite
  (les points à valider et la décision du comité sont conservés).
- Fiche absente : elle est créée avec le texte, les sources et les points « à vérifier ».
"""
import json
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parent.parent
LESSONS = ROOT / "assets" / "lessons"
FICHES = ROOT / "docs" / "relecture"
UNIVERS = {
    "bon_caractere": "Le Bon Caractère",
    "sira": "Sira",
    "coran": "Le Coran et les Prophètes",
    "pratique": "Ma Pratique",
    "croire": "Ma Foi",
    "creation": "La Création d'Allah",
    "arabe": "Mon Arabe",
}


def plain(text: str) -> str:
    return text.replace("**", "")


def texte(lesson: dict) -> str:
    lines = [
        "## Texte de la leçon",
        f"- **Valeur :** {lesson['value']['name']}, {lesson['value']['meaning']}.",
        f"- **Situation :** {plain(lesson['situation']['text'])}",
        f"- **Histoire :** {plain(lesson['story'])}",
        f"- **Question :** « {lesson['question']['prompt']} »",
    ]
    for c in lesson["question"]["choices"]:
        if c["correct"]:
            lines.append(f"  - **{c['text']} (bonne réponse)**")
        else:
            lines.append(f"  - {c['text']} (faux)")
    lines += [
        f"- **Mission :** {lesson['mission']}",
        f"- **Conseil aux parents :** {lesson['parent_tip']}",
        f"- **Illustration :** {lesson['situation']['illustration_alt']} (aucun personnage).",
    ]
    return "\n".join(lines) + "\n"


def nouvelle_fiche(lesson: dict) -> str:
    rows = []
    points = []
    for s in lesson["sources"]:
        note = s.get("note") or ""
        verify = "Oui" if "vérifier" in note else "Non"
        rows.append(f"| {s['type'].capitalize()} | {s['reference']} | {note} | {verify} |")
        if verify == "Oui":
            points.append(f"- [ ] {s['reference']} : {note}")
    points.append("- [ ] Le texte est-il juste et adapté à l'âge ?")
    return "\n".join([
        f"# Relecture : {lesson['title']} ({UNIVERS[lesson['universe']]}, {lesson['age_group']} ans)",
        "",
        "Statut : brouillon, en attente du comité.",
        "",
        "## Ce que la leçon enseigne",
        f"{lesson['value']['name']} : {lesson['value']['meaning']}.",
        "",
        texte(lesson),
        "## Sources",
        "| Source | Référence | Ce qu'elle appuie | À vérifier |",
        "| --- | --- | --- | --- |",
        *rows,
        "",
        "## Points à valider par le comité",
        *points,
        "",
        "## Décision",
        "- [ ] Validée par : ……  le : ……",
        "- [ ] À corriger : ……",
        "",
    ])


def main() -> None:
    FICHES.mkdir(parents=True, exist_ok=True)
    for name in json.loads((LESSONS / "index.json").read_text(encoding="utf-8")):
        lesson = json.loads((LESSONS / name).read_text(encoding="utf-8"))
        path = FICHES / f"{lesson['id']}.md"
        if path.exists():
            old = path.read_text(encoding="utf-8")
            new = re.sub(r"## Texte de la leçon\n.*?(?=\n## )", texte(lesson), old, flags=re.S)
            path.write_text(new, encoding="utf-8")
            print(f"mise à jour : {path.name}")
        else:
            path.write_text(nouvelle_fiche(lesson), encoding="utf-8")
            print(f"créée : {path.name}")


if __name__ == "__main__":
    main()
