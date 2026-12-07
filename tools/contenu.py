"""Fabrique le manifeste du pack de contenu : assets/contenu.json.

Le manifeste donne la version du contenu et la liste de ses fichiers (chemin, taille, empreinte).
C'est lui que l'appli lira pour savoir quoi télécharger le jour où le contenu sera servi à
distance (docs/conception/technique.md, « Le pack de contenu »).

Usage : python3 tools/contenu.py [version]
GitHub Actions le relance avant chaque construction, avec le numéro du commit comme version."""
import hashlib
import json
import os
import sys
from datetime import date

RACINE = os.path.join(os.path.dirname(__file__), '..')
SCHEMA = 1


def main(version: str) -> int:
    fichiers = []
    for dossier, _, noms in os.walk(os.path.join(RACINE, 'assets')):
        for nom in noms:
            chemin = os.path.relpath(os.path.join(dossier, nom), RACINE).replace(os.sep, '/')
            if chemin == 'assets/contenu.json' or nom.startswith('.'):
                continue
            with open(os.path.join(RACINE, chemin), 'rb') as f:
                data = f.read()
            fichiers.append({'chemin': chemin, 'taille': len(data),
                             'empreinte': hashlib.sha256(data).hexdigest()[:16]})
    fichiers.sort(key=lambda f: f['chemin'])
    manifeste = {
        'note': "Manifeste du pack de contenu, fabriqué par tools/contenu.py. Ne pas modifier à la main.",
        'version': version,
        'schema': SCHEMA,
        'taille_totale': sum(f['taille'] for f in fichiers),
        'fichiers': fichiers,
    }
    with open(os.path.join(RACINE, 'assets', 'contenu.json'), 'w', encoding='utf-8') as f:
        json.dump(manifeste, f, ensure_ascii=False, indent=1)
        f.write('\n')
    print(f"{len(fichiers)} fichiers, {manifeste['taille_totale'] / 1e6:.1f} Mo, version {version}")
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else date.today().isoformat()))
