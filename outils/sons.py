"""Prépare les effets sonores de l'application depuis des sons libres (CC0).

Usage : python3 outils/sons.py      (demande ffmpeg)

Lit outils/sons_sources/ (auteurs et licences : LICENCES.md) et écrit
assets/sons/<nom>.wav (mono, 16 bits, 44,1 kHz). Les noms sont ceux de l'enum
Son de lib/theme/effets_sonores.dart. Pour changer un son : changer sa ligne,
relancer ce script, puis reconstruire l'application.
"""
import array
import pathlib
import subprocess
import wave

ICI = pathlib.Path(__file__).parent
SOURCES, SORTIE = ICI / 'sons_sources', ICI.parent / 'assets' / 'sons'
FREQ = 44100

# Un élément de l'application par ligne : chacun se change sans toucher aux
# autres, même quand ils ont le même son pour l'instant.
# nom : (source, volume de 0 à 1, hauteur : 1 = d'origine, 2 = une octave plus
#        aigu, 0.5 = une octave plus grave, filtre ffmpeg en option)
CLIC = ('back_004', 0.22, 1, 'lowpass=f=700')  # sourd et discret
SONS = {
    # --- Boutons ordinaires
    'bouton': CLIC,  # tous ceux qui ne sont pas dans cette liste
    'menuAccueil': CLIC,  # jeux, sur l'accueil et « Autres jeux »
    'parametres': CLIC,
    'commencer': CLIC,
    'sauvegarder': CLIC,
    'charger': CLIC,
    'graphique': CLIC,
    'uniteGraphique': CLIC,  # temps / actions
    'historique': CLIC,
    'regles': CLIC,
    'table': CLIC,  # équipes et atout, ordre et blind
    'terminer': CLIC,
    'quitter': CLIC,
    'refuser': CLIC,  # fenêtre « Êtes-vous sûr ? »
    'confirmer': CLIC,
    # --- Menus et interrupteurs
    'liste': ('maximize_008', 0.28, 1),  # choix déroulant
    'menuPartie': ('maximize_008', 0.28, 1),  # menu ☰
    'voletFerme': ('minimize_008', 0.28, 1),  # ligne qui se replie
    'voletOuvert': ('maximize_008', 0.28, 1),
    'interrupteur': ('toggle_001', 0.28, 1, 'lowpass=f=2500'),
    # --- Boutons de jeu
    'atout': ('drop_003', 0.45, 1),
    'ouvrirAnnonces': ('drop_003', 0.45, 0.84),
    'choixAnnonce': ('drop_003', 0.45, 1.12),
    'dernierPli': ('drop_003', 0.45, 0.94),
    'blind': ('drop_003', 0.45, 0.75),
    'plisRams': ('drop_003', 0.45, 1.06),
    'equipeComptage': ('drop_003', 0.45, 0.84),
    'carteComptage': ('drop_003', 0.4, 1.19),
    # --- Ce qui change la partie
    'chibrer': ('card-slide-1', 0.55, 1.15, 'highpass=f=120'),
    'tourSuivant': ('card-slide-1', 0.55, 1, 'highpass=f=120'),
    'annulation': ('minimize_009', 0.35, 1),  # dernière action
    'retourTour': ('minimize_009', 0.35, 0.8),  # revenir à un tour
    'pomme': ('crunchybite_0', 0.65, 1),
    'pointPomme': ('confirmation_001', 0.6, 1.12),  # +1 à la Pomme
    'tourRams': ('confirmation_001', 0.6, 0.94),  # tour validé
    'pli': ('confirmation_001', 0.6, 1),  # points validés, Jass et Mise
    'finComptage': ('confirmation_001', 0.6, 1.06),
    'pointsSpeciaux': ('confirmation_002', 0.55, 0.89),
    'annonce': ('confirmation_002', 0.55, 1),
    'match': ('jingles_STEEL09', 0.75, 1),  # 257
    'erreur': ('error_004', 0.45, 1),
    'victoire': ('jingles_STEEL07', 0.8, 1),
}


def lire(source, hauteur, filtre):
    brut = subprocess.run(
        ['ffmpeg', '-v', 'error', '-i', str(SOURCES / f'{source}.ogg'),
         '-af', f'aresample={FREQ},asetrate={round(FREQ * hauteur)},{filtre}',
         '-ac', '1', '-ar', str(FREQ), '-f', 'f32le', '-'],
        capture_output=True, check=True).stdout
    return array.array('f', brut)


def ecrire(nom, source, volume, hauteur, filtre='anull'):
    sons = lire(source, hauteur, filtre)
    fort = max(map(abs, sons))
    audibles = [i for i, v in enumerate(sons) if abs(v) > fort / 200]
    sons = sons[audibles[0]:audibles[-1] + 1]  # sans silence au début : réactif
    fondu = FREQ // 200
    n = len(sons)
    with wave.open(str(SORTIE / f'{nom}.wav'), 'wb') as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(FREQ)
        f.writeframes(array.array('h', (
            round(v / fort * volume * 32767 * min(1, (n - i) / fondu))
            for i, v in enumerate(sons))).tobytes())


if __name__ == '__main__':
    SORTIE.mkdir(parents=True, exist_ok=True)
    for ancien in SORTIE.glob('*.wav'):
        if ancien.stem not in SONS:
            ancien.unlink()
    for nom, reglages in SONS.items():
        ecrire(nom, *reglages)
