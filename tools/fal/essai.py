"""Essai du pilote vidéo (Hijra) : ce que fait ce passage est écrit dans tools/fal/commande.json.

Étape « images » : vérifie la clé, relève le prix des modèles image→vidéo candidats
(essais/fal/catalogue.md), et crée les images de départ des deux plans de comparaison
(essais/fal/images/). Étape « clips » : anime ces images avec les modèles choisis.
Toute dépense est notée dans tools/fal/registre.csv ; un plafond par passage et par mois est appliqué.
"""
import json
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fal  # noqa: E402

RACINE = Path(__file__).resolve().parents[2]
CMD = json.loads((Path(fal.ICI) / 'commande.json').read_text(encoding='utf-8'))
SORTIE = RACINE / CMD.get('dossier', 'essais/fal')
PLAFOND_PASSAGE = float(CMD.get('plafond_passage_usd', 3))

STYLE_DEFAUT = ("Stylized 3D animated feature film look, soft rounded shapes, warm gentle lighting, "
         "rich but soft colors, cinematic 16:9 composition, child-friendly, high detail, no text, no logo, no watermark.")
STYLE = CMD.get('style', STYLE_DEFAUT)

CANDIDATS_VIDEO = [
    'fal-ai/ltx-video-13b-distilled/image-to-video', 'fal-ai/ltx-video/image-to-video',
    'fal-ai/wan-i2v', 'fal-ai/wan/v2.2-a14b/image-to-video', 'fal-ai/wan-25-preview/image-to-video',
    'fal-ai/bytedance/seedance/v1/lite/image-to-video', 'fal-ai/bytedance/seedance/v1/pro/image-to-video',
    'fal-ai/minimax/hailuo-02/standard/image-to-video', 'fal-ai/pixverse/v4.5/image-to-video',
    'fal-ai/kling-video/v2.1/standard/image-to-video', 'fal-ai/kling-video/v2.5-turbo/pro/image-to-video',
    'fal-ai/kling-video/v2.1/master/image-to-video', 'fal-ai/veo3/fast/image-to-video',
]


def jpg(png, jpg_):
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(png), '-q:v', '3', str(jpg_)], check=True)
    Path(png).unlink()


def etape_images():
    print("Prix du modèle d'image…")
    p_img = fal.prix(CMD['modele_image'])
    if not p_img:
        raise SystemExit(f"Modèle d'image introuvable : {CMD['modele_image']}")
    print(f"  {CMD['modele_image']} : {p_img[0]} $ par {p_img[1]}")

    # coût prévu : 1024×576 ≈ 0,59 mégapixel par image
    n = sum(len(p['graines']) for p in CMD['plans'])
    cout_unit = p_img[0] * (0.59 if 'mega' in p_img[1].lower() else 1)
    prevu = n * cout_unit
    if prevu > PLAFOND_PASSAGE:
        raise SystemExit(f'Passage trop cher : {prevu:.2f} $ > {PLAFOND_PASSAGE} $')
    fal.verifier_budget(prevu)

    for plan in CMD['plans']:
        for g in plan['graines']:
            rep = fal.generer(CMD['modele_image'], {
                'prompt': plan['prompt'] + ' ' + STYLE + (' Avoid: ' + plan['eviter'] if plan.get('eviter') else ''), 'image_size': 'landscape_16_9',
                'num_images': 1, 'seed': g, 'enable_safety_checker': True})
            png = fal.telecharger(rep['images'][0]['url'], SORTIE / 'images' / f"{plan['id']}-{g}.png")
            jpg(png, png.with_suffix('.jpg'))
            fal.noter(CMD['modele_image'], 0.59, p_img[1], cout_unit, f"image {plan['id']} graine {g}")
            print(f"  image {plan['id']}-{g}.jpg")

    # ensuite seulement, la grille des prix des modèles vidéo (elle ne bloque plus les images)
    candidats = CMD.get('candidats_prix', CANDIDATS_VIDEO)
    lignes = ['# Modèles image→vidéo : prix relevés par la grille de fal.ai', '',
              '| Modèle | Prix unitaire ($) | Unité |', '|---|---|---|']
    for m in candidats:
        try:
            p = fal.prix(m)
        except Exception as e:  # la grille peut refuser : on note et on continue
            p = ('?', f'erreur {e}')
        lignes.append(f'| `{m}` | {p[0] if p else "—"} | {p[1] if p else "absent"} |')
    SORTIE.mkdir(parents=True, exist_ok=True)
    if candidats:
        (SORTIE / 'catalogue.md').write_text('\n'.join(lignes) + '\n', encoding='utf-8')
        print('\n'.join(lignes))

    print(f'Dépense du mois : {fal.depense_du_mois():.3f} $')


def etape_clips():
    total = 0.0
    for c in CMD['clips']:
        try:
            p = fal.prix(c['modele'])
            if not p or p[0] == '?':
                print(f"  {c['modele']} : prix introuvable, ignoré"); continue
            duree = float(c.get('duree', 5))
            cout = p[0] * (duree if 'sec' in p[1].lower() else 1)
            if total + cout > PLAFOND_PASSAGE:
                print(f"  {c['modele']} : le passage dépasserait {PLAFOND_PASSAGE} $, arrêt"); break
            fal.verifier_budget(cout)
            entree = {'prompt': c['prompt'], 'image_url': c['image_url'], **c.get('options', {})}
            rep = fal.generer(c['modele'], entree)
            url = (rep.get('video') or {}).get('url') or rep.get('url')
            nom = f"{c['plan']}--{c['modele'].split('/')[1]}.mp4"
            fal.telecharger(url, SORTIE / 'clips' / nom)
            fal.noter(c['modele'], duree, p[1], cout, f"clip {c['plan']}")
            total += cout
            print(f"  clip {nom} ({cout:.3f} $)")
        except Exception as e:  # un modèle qui échoue n'empêche pas les autres
            print(f"  {c['modele']} : échec ({e})")
    print(f'Passage : {total:.3f} $ ; dépense du mois : {fal.depense_du_mois():.3f} $')


def etape_voix():
    v = CMD['voix']
    p = fal.prix(v['modele']) or (0.1, '1000 characters')
    total = 0.0
    for l in v['lignes']:
        for voix in [l.get('voix', v['voix'])]:
            cout = p[0] * len(l['texte']) / 1000
            if total + cout > PLAFOND_PASSAGE:
                print('  voix : plafond du passage atteint, arrêt'); return
            fal.verifier_budget(cout)
            try:
                rep = fal.generer(v['modele'], {'text': l['texte'], 'voice': voix})
            except Exception as e:
                print(f"  voix {voix} refusée ({e}) : voix par défaut")
                rep = fal.generer(v['modele'], {'text': l['texte']})
            url = (rep.get('audio') or {}).get('url') or rep.get('url')
            fal.telecharger(url, SORTIE / 'voix' / f"{l['id']}.mp3")
            fal.noter(v['modele'], len(l['texte']), 'caractères', cout, f"voix {l['id']} ({voix})")
            total += cout
            print(f"  voix {l['id']} ({voix}) {cout:.4f} $")
    print(f'Voix : {total:.3f} $ ; dépense du mois : {fal.depense_du_mois():.3f} $')



def etape_brut():
    """Appels libres (essais de voix…) : chaque entrée donne le modèle, l'entrée et le nombre de caractères."""
    total = 0.0
    for e in CMD['brut']:
        try:
            p = fal.prix(e['modele']) or ('?', '?')
            n = len(e['entree'].get('text', ''))
            cout = p[0] * n / 1000 if isinstance(p[0], float) and 'char' in str(p[1]) else 0.03
            if total + cout > PLAFOND_PASSAGE:
                print('  plafond du passage atteint, arrêt'); break
            fal.verifier_budget(cout)
            rep = fal.generer(e['modele'], e['entree'])
            url = (rep.get('audio') or {}).get('url') or rep.get('url') or (rep.get('audio_file') or {}).get('url')
            if not url:
                print(f"  {e['id']} : réponse sans fichier {list(rep)}"); continue
            fal.telecharger(url, SORTIE / e.get('sous_dossier', 'brut') / f"{e['id']}.mp3")
            fal.noter(e['modele'], n, 'caractères', cout, e['id'])
            total += cout
            print(f"  {e['id']} : {cout:.4f} $")
        except Exception as ex:
            print(f"  {e['id']} : échec ({ex})")
    print(f'Passage : {total:.3f} $ ; dépense du mois : {fal.depense_du_mois():.3f} $')


def etape_retouche():
    """Retouche d'une image existante sur instruction (FLUX Kontext…) : chaque entrée donne le modèle, l'URL de
    l'image de départ, l'instruction et l'identifiant de sortie. Le prix est relevé et affiché avant ; une retouche
    plus chère que 0,10 $ est refusée."""
    total = 0.0
    urls = {}       # « @id » : l'image d'une retouche précédente du même passage (retouches en chaîne)
    for e in CMD['retouches']:
        try:
            p = fal.prix(e['modele'])
            print(f"  prix de {e['modele']} : {p}")
            cout = p[0] if p and isinstance(p[0], (int, float)) else 0.05
            if cout > 0.10:
                print(f"  {e['id']} : trop cher ({cout} $), refusé"); continue
            if total + cout > PLAFOND_PASSAGE:
                print('  plafond du passage atteint, arrêt'); break
            fal.verifier_budget(cout)
            depart = urls[e['image_url'][1:]] if e['image_url'].startswith('@') else e['image_url']
            entree = {'prompt': e['prompt'], 'image_url': depart, **e.get('options', {})}
            rep = fal.generer(e['modele'], entree)
            urls[e['id']] = rep['images'][0]['url']
            png = fal.telecharger(rep['images'][0]['url'], SORTIE / 'images' / f"{e['id']}.png")
            jpg(png, png.with_suffix('.jpg'))
            fal.noter(e['modele'], 1, 'image', cout, f"retouche {e['id']}")
            total += cout
            print(f"  {e['id']}.jpg : {cout:.3f} $")
        except Exception as ex:
            print(f"  {e['id']} : échec ({ex})")
    print(f'Passage : {total:.3f} $ ; dépense du mois : {fal.depense_du_mois():.3f} $')


def etape_voix_sur_mesure():
    """Crée une voix sur mesure (MiniMax voice design, prix relevé avant ; refus au-delà de 3,50 $), garde son
    identifiant dans <dossier>/voix_id.txt, puis dit les répliques demandées avec elle (speech-02-hd)."""
    e = CMD['voix_sur_mesure']
    p = fal.prix(e['modele'])
    print(f"  prix de {e['modele']} : {p}")
    cout = p[0] if p and isinstance(p[0], (int, float)) else None
    if cout is None or cout > 3.5 or cout > PLAFOND_PASSAGE:
        raise SystemExit(f'Voix sur mesure refusée : prix {p}, plafond du passage {PLAFOND_PASSAGE} $')
    fal.verifier_budget(cout)
    rep = fal.generer(e['modele'], {'prompt': e['prompt'], 'preview_text': e['apercu']})
    vid = rep['custom_voice_id']
    dossier = SORTIE / e.get('sous_dossier', 'voix-sur-mesure')
    dossier.mkdir(parents=True, exist_ok=True)
    (dossier / 'voix_id.txt').write_text(vid + '\n', encoding='utf-8')
    fal.telecharger(rep['audio']['url'], dossier / 'apercu.mp3')
    fal.noter(e['modele'], 1, 'voix', cout, f"voix sur mesure {vid}")
    print(f'  voix créée : {vid}')
    for l in e.get('lignes', []):
        try:
            r = fal.generer('fal-ai/minimax/speech-02-hd', {'text': l['texte'], 'language_boost': 'French',
                                                            'voice_setting': {'voice_id': vid, 'speed': 1.0}})
            fal.telecharger(r['audio']['url'], dossier / f"{l['id']}.mp3")
            c = 0.1 * len(l['texte']) / 1000
            fal.noter('fal-ai/minimax/speech-02-hd', len(l['texte']), 'caractères', c, l['id'])
            print(f"  {l['id']} : {c:.4f} $")
        except Exception as ex:
            print(f"  {l['id']} : échec ({ex})")


def etape_levres():
    """Test d'un plan parlé : un clip (image → vidéo), la réplique dite par la voix, puis la synchronisation des
    lèvres sur le clip. CMD['levres'] : {id, clip: {modele, image_url, prompt, options}, voix: {modele, entree},
    levres: {modele}, cout_prevu}."""
    e = CMD['levres']
    if e['cout_prevu'] > PLAFOND_PASSAGE:
        raise SystemExit(f"Passage trop cher : {e['cout_prevu']} $ > {PLAFOND_PASSAGE} $")
    fal.verifier_budget(e['cout_prevu'])
    d = SORTIE / 'levres'
    c = e['clip']
    rep = fal.generer(c['modele'], {'prompt': c['prompt'], 'image_url': c['image_url'], **c.get('options', {})})
    url_clip = rep['video']['url']
    fal.telecharger(url_clip, d / f"{e['id']}-clip.mp4")
    fal.noter(c['modele'], float(c.get('options', {}).get('duration', 5)), 's', c['cout'], f"clip {e['id']}")
    v = e['voix']
    rv = fal.generer(v['modele'], v['entree'])
    url_voix = rv['audio']['url']
    fal.telecharger(url_voix, d / f"{e['id']}-voix.mp3")
    fal.noter(v['modele'], len(v['entree']['text']), 'caractères', 0.1 * len(v['entree']['text']) / 1000, f"voix {e['id']}")
    l = e['levres']
    rl = fal.generer(l['modele'], {'video_url': url_clip, 'audio_url': url_voix})
    fal.telecharger(rl['video']['url'], d / f"{e['id']}-levres.mp4")
    fal.noter(l['modele'], 5, 's', l['cout'], f"lèvres {e['id']}")
    for x in e.get('autres_voix', []):
        r = fal.generer(x['modele'], x['entree'])
        fal.telecharger(r['audio']['url'], d / f"{x['id']}.mp3")
        fal.noter(x['modele'], len(x['entree']['text']), 'caractères', 0.1 * len(x['entree']['text']) / 1000, x['id'])
    print(f'  test {e["id"]} : clip, voix, lèvres ; dépense du mois : {fal.depense_du_mois():.3f} $')


def etape_levres_seules():
    """Synchronisation des lèvres sur des clips déjà faits : CMD['levres_seules'] = [{id, video_url, audio_url, cout}]."""
    total = sum(e['cout'] for e in CMD['levres_seules'])
    if total > PLAFOND_PASSAGE:
        raise SystemExit(f'Passage trop cher : {total} $ > {PLAFOND_PASSAGE} $')
    fal.verifier_budget(total)
    modele = CMD.get('modele_levres', 'fal-ai/kling-video/lipsync/audio-to-video')
    print(f'  prix de {modele} : {fal.prix(modele)}')
    for e in CMD['levres_seules']:
        try:
            r = fal.generer(modele, {'video_url': e['video_url'], 'audio_url': e['audio_url']})
            fal.telecharger(r['video']['url'], SORTIE / 'levres' / f"{e['id']}-levres.mp4")
            fal.noter(modele, 5, 's', e['cout'], f"lèvres {e['id']}")
            print(f"  {e['id']} : {e['cout']:.2f} $")
        except Exception as ex:
            print(f"  {e['id']} : échec ({ex})")


def etape_prix():
    """Relève seulement les prix (gratuit) : CMD['prix'] est une liste de modèles ; écrit prix.md dans le dossier."""
    lignes = ['| Modèle | Prix ($) | Unité |', '|---|---|---|']
    for m in CMD['prix']:
        try:
            p = fal.prix(m)
        except Exception as ex:
            p = ('?', f'erreur {ex}')
        lignes.append(f'| `{m}` | {p[0] if p else "—"} | {p[1] if p else "absent"} |')
    SORTIE.mkdir(parents=True, exist_ok=True)
    (SORTIE / 'prix.md').write_text('\n'.join(lignes) + '\n', encoding='utf-8')
    print('\n'.join(lignes))


if __name__ == '__main__':
    etapes = CMD['etape'] if isinstance(CMD['etape'], list) else [CMD['etape']]
    for e in etapes:
        print(f'— étape {e}')
        {'images': etape_images, 'clips': etape_clips, 'voix': etape_voix, 'brut': etape_brut,
         'retouche': etape_retouche, 'prix': etape_prix,
         'voix_sur_mesure': etape_voix_sur_mesure, 'levres': etape_levres,
         'levres_seules': etape_levres_seules}[e]()
