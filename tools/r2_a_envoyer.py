#!/usr/bin/env python3
"""Choisit les médias à (r)envoyer sur R2 en comparant les empreintes md5.

Usage : r2_a_envoyer.py <dossier local> <liste.json> <dossier d'envoi> [--tout]

<liste.json> est la sortie de
  aws s3api list-objects-v2 --bucket media --prefix <préfixe>/ \
      --query 'Contents[].[Key,ETag,Size]' --output json
(null si le préfixe est vide). Pour un objet envoyé en une seule fois, l'ETag de R2 est
le md5 du fichier : on renvoie tout fichier absent en ligne ou dont le md5 diffère.
Un ETag d'envoi en plusieurs parties (« …-N ») n'est pas un md5 : on compare alors la taille.
Les fichiers choisis sont liés (ou copiés) dans <dossier d'envoi>, avec le même chemin
relatif, prêts pour un seul « aws s3 cp --recursive ».

Pourquoi pas « aws s3 sync --size-only » : une voix corrigée de même taille (mp3 à débit
constant) n'était jamais renvoyée. Et sans --size-only, sync renverrait tout à chaque fois,
car la date des fichiers change à chaque checkout.
"""
import hashlib
import json
import os
import shutil
import sys


def md5(chemin):
    h = hashlib.md5()
    with open(chemin, 'rb') as f:
        for bloc in iter(lambda: f.read(1 << 20), b''):
            h.update(bloc)
    return h.hexdigest()


def en_ligne(liste):
    """{chemin relatif au préfixe: (etag, taille)}."""
    objets = {}
    for cle, etag, taille in liste or []:
        rel = cle.split('/', 1)[1] if '/' in cle else cle
        objets[rel] = (etag.strip('"'), int(taille))
    return objets


def a_envoyer(dossier, objets, tout=False):
    choisis = []
    for racine, _, fichiers in os.walk(dossier):
        for nom in sorted(fichiers):
            chemin = os.path.join(racine, nom)
            rel = os.path.relpath(chemin, dossier).replace(os.sep, '/')
            distant = objets.get(rel)
            if tout or distant is None:
                choisis.append(rel)
                continue
            etag, taille = distant
            if '-' in etag:
                if taille != os.path.getsize(chemin):
                    choisis.append(rel)
            elif etag != md5(chemin):
                choisis.append(rel)
    return sorted(choisis)


def main(argv):
    args = [a for a in argv if not a.startswith('--')]
    tout = '--tout' in argv
    if len(args) != 3:
        print(__doc__)
        return 2
    dossier, liste, envoi = args
    with open(liste) as f:
        objets = en_ligne(json.load(f))
    choisis = a_envoyer(dossier, objets, tout)
    for rel in choisis:
        cible = os.path.join(envoi, rel)
        os.makedirs(os.path.dirname(cible), exist_ok=True)
        source = os.path.join(dossier, rel)
        try:
            os.link(source, cible)
        except OSError:
            shutil.copy2(source, cible)
        print(f'à envoyer : {rel}')
    print(f'{len(choisis)} fichier(s) à envoyer sur {len(objets)} déjà en ligne')
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
