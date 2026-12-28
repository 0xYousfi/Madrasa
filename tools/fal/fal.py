"""Petit client fal.ai pour les vidéos des récits, avec un registre des dépenses.

La clé n'est jamais écrite dans le dépôt : elle vient du secret GitHub FAL_KEY.
Chaque génération est notée dans tools/fal/registre.csv (date, modèle, unités, coût estimé en $),
et rien n'est lancé si le mois dépasserait le plafond (décision du 28 décembre 2026 : 100 € par mois).
"""
import csv
import datetime as dt
import json
import os
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

ICI = Path(__file__).resolve().parent
REGISTRE = ICI / 'registre.csv'
PLAFOND_MOIS = 100.0  # en dollars, un peu en dessous de 100 € pour garder une marge


def _cle():
    cle = os.environ.get('FAL_KEY', '').strip()
    if not cle:
        raise SystemExit('Secret FAL_KEY absent : ajoute-le dans Settings > Secrets and variables > Actions.')
    return cle


def _requete(url, donnees=None, methode=None):
    corps = json.dumps(donnees).encode() if donnees is not None else None
    req = urllib.request.Request(url, data=corps, method=methode or ('POST' if corps else 'GET'))
    req.add_header('Authorization', f'Key {_cle()}')
    if corps:
        req.add_header('Content-Type', 'application/json')
    for essai in range(4):
        try:
            with urllib.request.urlopen(req, timeout=120) as r:
                return json.loads(r.read().decode() or '{}')
        except urllib.error.HTTPError as e:
            corps = e.read().decode(errors='replace')[:500]
            print(f'  fal.ai répond {e.code} sur {url.split("?")[0]} : {corps}')
            if e.code == 429 and essai < 3:
                attente = 15 * (essai + 1)
                print(f'  trop de demandes : nouvel essai dans {attente} s')
                time.sleep(attente)
                continue
            raise


# Prix affichés par fal.ai (relevés le 28 décembre 2026), utilisés si la grille ne répond pas.
PRIX_CONNUS = {'fal-ai/flux/dev': (0.025, 'megapixels'), 'fal-ai/flux/schnell': (0.003, 'megapixels'),
               'fal-ai/ltx-video/image-to-video': (0.02, 'videos'),
               'fal-ai/minimax/hailuo-02/standard/image-to-video': (0.045, 'seconds'),
               'fal-ai/kling-video/v2.5-turbo/pro/image-to-video': (0.07, 'seconds')}


def prix(endpoint):
    """(prix unitaire, unité) d'un modèle, ou None s'il n'existe pas."""
    time.sleep(1)
    url = 'https://api.fal.ai/v1/models/pricing?' + urllib.parse.urlencode({'endpoint_id': endpoint})
    try:
        rep = _requete(url)
    except urllib.error.HTTPError as e:
        if e.code in (400, 404, 422):
            return None
        if endpoint in PRIX_CONNUS:
            print(f'  grille indisponible : prix connu utilisé pour {endpoint}')
            return PRIX_CONNUS[endpoint]
        return ('?', 'non relevé')
    for p in rep.get('prices', []):
        if p.get('endpoint_id') == endpoint:
            return float(p.get('unit_price', 0)), p.get('unit', '?')
    return None


def depense_du_mois(mois=None):
    mois = mois or dt.date.today().strftime('%Y-%m')
    if not REGISTRE.exists():
        return 0.0
    with REGISTRE.open(encoding='utf-8') as f:
        return sum(float(l['cout_usd']) for l in csv.DictReader(f) if l['date'].startswith(mois))


def noter(endpoint, unites, unite, cout, quoi):
    neuf = not REGISTRE.exists()
    with REGISTRE.open('a', encoding='utf-8', newline='') as f:
        w = csv.writer(f)
        if neuf:
            w.writerow(['date', 'modele', 'unites', 'unite', 'cout_usd', 'quoi'])
        w.writerow([dt.datetime.utcnow().strftime('%Y-%m-%d %H:%M'), endpoint, f'{unites:.3f}', unite, f'{cout:.4f}', quoi])


def verifier_budget(cout_prevu):
    deja = depense_du_mois()
    if deja + cout_prevu > PLAFOND_MOIS:
        raise SystemExit(f'Plafond du mois atteint : déjà {deja:.2f} $, prévu {cout_prevu:.2f} $, plafond {PLAFOND_MOIS:.0f} $.')
    return deja


def generer(endpoint, entree, attente_max=900):
    """Envoie une demande dans la file de fal et attend le résultat."""
    dep = _requete(f'https://queue.fal.run/{endpoint}', entree)
    statut_url, reponse_url = dep['status_url'], dep['response_url']
    debut = time.time()
    while time.time() - debut < attente_max:
        st = _requete(statut_url)
        if st.get('status') == 'COMPLETED':
            return _requete(reponse_url)
        if st.get('status') not in ('IN_QUEUE', 'IN_PROGRESS'):
            raise RuntimeError(f'{endpoint} : statut inattendu {st}')
        time.sleep(5)
    raise TimeoutError(f'{endpoint} : pas de résultat après {attente_max} s')


def telecharger(url, chemin):
    chemin = Path(chemin)
    chemin.parent.mkdir(parents=True, exist_ok=True)
    with urllib.request.urlopen(url, timeout=300) as r:
        chemin.write_bytes(r.read())
    return chemin
