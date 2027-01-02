"""Prépare les effets sonores de l'application depuis des sons libres (CC0).

Usage : python3 outils/sons.py      (demande ffmpeg)

Lit outils/sons_sources/ (auteurs et licences : LICENCES.md) et écrit
assets/sons/<nom>.wav (mono, 16 bits, 44,1 kHz). Les noms sont ceux de l'enum
Son de lib/theme/effets_sonores.dart. Pour changer un son : changer sa ligne.
"""
import array
import pathlib
import subprocess
import wave

ICI = pathlib.Path(__file__).parent
SOURCES, SORTIE = ICI / 'sons_sources', ICI.parent / 'assets' / 'sons'
FREQ = 44100

# nom : (source, volume de 0 à 1, filtre ffmpeg)
SONS = {
    # Sourd et discret : il revient sans arrêt
    'bouton': ('back_004', 0.22, 'lowpass=f=700'),
    'menuFerme': ('minimize_008', 0.28, 'anull'),
    'menuOuvert': ('maximize_008', 0.28, 'anull'),
    'interrupteur': ('toggle_001', 0.28, 'lowpass=f=2500'),
    'jeu': ('drop_003', 0.45, 'anull'),
    'tour': ('card-slide-1', 0.55, 'highpass=f=120'),
    'annulation': ('minimize_009', 0.35, 'anull'),
    'pomme': ('crunchybite_0', 0.65, 'anull'),
    'points': ('confirmation_001', 0.6, 'anull'),
    'annonce': ('confirmation_002', 0.55, 'anull'),
    'match': ('jingles_STEEL09', 0.75, 'anull'),
    'erreur': ('error_004', 0.45, 'anull'),
    'victoire': ('jingles_STEEL07', 0.8, 'anull'),
}


def lire(source, filtre):
    brut = subprocess.run(
        ['ffmpeg', '-v', 'error', '-i', str(SOURCES / f'{source}.ogg'),
         '-af', filtre, '-ac', '1', '-ar', str(FREQ), '-f', 'f32le', '-'],
        capture_output=True, check=True).stdout
    return array.array('f', brut)


def ecrire(nom, source, volume, filtre):
    sons = lire(source, filtre)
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
    for nom, (source, volume, filtre) in SONS.items():
        ecrire(nom, source, volume, filtre)
