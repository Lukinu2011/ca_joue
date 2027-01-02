"""Fabrique les effets sonores de l'application (aucun son emprunté ailleurs).

Usage : python3 outils/sons.py

Écrit assets/sons/<nom>.wav (mono, 16 bits, 44,1 kHz). Les noms sont ceux de
l'enum Son de lib/theme/effets_sonores.dart.
"""
import math
import pathlib
import random
import struct
import wave

FREQ = 44100
DOSSIER = pathlib.Path(__file__).parent.parent / 'assets' / 'sons'

SOL3, DO4, MI4, SOL4 = 196.0, 261.63, 329.63, 392.0
DO5, MI5, SOL5, LA5, DO6, MI6 = 523.25, 659.25, 783.99, 880.0, 1046.5, 1318.5

# (harmonique, force, vitesse d'extinction) : lame de bois, clochette
MARIMBA = [(1, 1.0, 1.0), (3.9, 0.25, 3.0), (9.2, 0.06, 6.0)]
CLOCHE = [(1, 1.0, 1.0), (2, 0.35, 1.5), (3, 0.15, 2.2), (4.2, 0.08, 3.5)]


def note(frequence, duree, debut=0.0, force=1.0, timbre=MARIMBA, glisse=1.0):
    """Une note qui s'éteint ; [glisse] : fréquence finale / initiale."""
    sons, phase = [0.0] * int(debut * FREQ), 0.0
    for i in range(int(duree * FREQ)):
        t = i / FREQ
        phase += 2 * math.pi * frequence * glisse ** (t / duree) / FREQ
        attaque = min(1, t / 0.003)
        sons.append(force * attaque * sum(
            a * math.sin(h * phase) * math.exp(-5 * v * t / duree)
            for h, a, v in timbre))
    return sons


def souffle(duree, debut=0.0, force=1.0, douceur=0.3, montee=0.003):
    """Bruit filtré : frottement d'une carte, croc dans une pomme."""
    hasard, sons, y = random.Random(36), [0.0] * int(debut * FREQ), 0.0
    for i in range(int(duree * FREQ)):
        t = i / FREQ
        y += douceur * (hasard.uniform(-1, 1) - y)
        sons.append(force * y * min(1, t / montee) * math.exp(-5 * t / duree))
    return sons


def ecrire(nom, volume, *couches):
    n = max(map(len, couches))
    total = [sum(c[i] for c in couches if i < len(c)) for i in range(n)]
    fin = int(0.005 * FREQ)  # pas de claquement à la fin
    total = [v * min(1, (n - i) / fin) for i, v in enumerate(total)]
    gain = volume * 32767 / max(map(abs, total))
    with wave.open(str(DOSSIER / f'{nom}.wav'), 'wb') as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(FREQ)
        f.writeframes(b''.join(struct.pack('<h', round(v * gain)) for v in total))


DOSSIER.mkdir(parents=True, exist_ok=True)
ecrire('bouton', 0.35, note(DO6, 0.05, glisse=0.7), souffle(0.015, force=0.4))
ecrire('interrupteur', 0.4, note(SOL4, 0.05), note(DO5, 0.07, 0.05))
ecrire('tour', 0.45, souffle(0.16, montee=0.05, douceur=0.25),
       note(SOL3, 0.08, 0.1, 0.25))
ecrire('annulation', 0.5, note(SOL4, 0.12), note(DO4, 0.2, 0.09))
ecrire('pomme', 0.6, souffle(0.07, douceur=0.5), souffle(0.06, 0.07, 0.8, 0.4),
       note(MI4, 0.25, 0.1, 0.35, glisse=0.6))
ecrire('points', 0.6, note(DO5, 0.25), note(SOL5, 0.35, 0.08))
ecrire('annonce', 0.65, note(DO5, 0.3, 0, 0.8, CLOCHE),
       note(MI5, 0.3, 0.07, 0.9, CLOCHE), note(LA5, 0.5, 0.14, 1, CLOCHE))
ecrire('match', 0.75, *[note(f, 0.45, i * 0.06, 1, CLOCHE)
                       for i, f in enumerate([DO5, MI5, SOL5, DO6, MI6])])
ecrire('erreur', 0.5, note(SOL3, 0.12, 0, 1, CLOCHE),
       note(SOL3 * 0.94, 0.22, 0.13, 1, CLOCHE))
ecrire('victoire', 0.8,
       *[note(f, 0.3, d, 0.8, CLOCHE) for f, d in
         [(SOL4, 0), (DO5, 0.12), (MI5, 0.24), (SOL5, 0.36), (MI5, 0.52)]],
       *[note(f, 1.1, 0.66, 0.7, CLOCHE) for f in (DO5, MI5, SOL5, DO6)])
