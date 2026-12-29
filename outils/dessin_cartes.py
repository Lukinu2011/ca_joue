"""Dessine les figures des cartes (valet, dame, roi ; Under, Ober, König, bannière).

Usage : python3 outils/dessin_cartes.py      (demande rsvg-convert et magick)

Écrit assets/cartes/{romandes,alemaniques}/<couleur>_<valeur>.webp, fond
transparent. La lettre et le fond blanc sont ajoutés par l'application
(lib/widgets/carte_a_jouer.dart), pour que la lettre suive la langue. Les
symboles doivent rester identiques à ceux de lib/widgets/couleurs_cartes.dart.
Carte : 200 x 297. Symboles : carré de 100.
"""
import math
import pathlib
import subprocess

ROUGE, JAUNE, BLEU, VERT, NOIR = '#D8393B', '#F4B830', '#2E6DB4', '#3D9A5A', '#24272E'
BLANC, PEAU, OMBRE, BOIS, ACIER = '#FFFFFF', '#F4CDAA', '#E7B78F', '#6B4128', '#C3CAD3'


# ---------------------------------------------------------------- formes
def p(d, f): return f'<path d="{d}" fill="{f}"/>'
def c(x, y, r, f): return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{f}"/>'
def rect(x, y, l, h, f, r=0): return f'<rect x="{x}" y="{y}" width="{l}" height="{h}" rx="{r}" fill="{f}"/>'
def trait(d, f, e): return f'<path d="{d}" fill="none" stroke="{f}" stroke-width="{e}" stroke-linecap="round" stroke-linejoin="round"/>'
def place(s, x, y, k): return f'<g transform="translate({x} {y}) scale({k})">{s}</g>'


# -------------------------------------------------------------- symboles
def coeur(): return p('M50 90C22 66 7 50 7 32C7 18 18 9 29 9C39 9 47 15 50 25C53 15 61 9 71 9C82 9 93 18 93 32C93 50 78 66 50 90Z', ROUGE)
def carreau(): return p('M50 5Q64 29 86 50Q64 71 50 95Q36 71 14 50Q36 29 50 5Z', ROUGE)
def pique(): return p('M50 6C61 28 92 42 92 62C92 76 80 82 71 82C63 82 57 79 54 73Q55 87 65 94H35Q45 87 46 73C43 79 37 82 29 82C20 82 8 76 8 62C8 42 39 28 50 6Z', NOIR)
def trefle(): return c(50, 28, 21, NOIR) + c(27, 60, 21, NOIR) + c(73, 60, 21, NOIR) + p('M44 45H56Q54 82 65 94H35Q46 82 44 45Z', NOIR)


def rose():
    def autour(i, r): a = math.radians(i * 72); return 50 + r * math.sin(a), 50 - r * math.cos(a)
    return (''.join(c(*autour(i + .5, 37), 10, VERT) for i in range(5))
            + ''.join(c(*autour(i, 26), 19, JAUNE) for i in range(5)) + c(50, 50, 14, ROUGE))


def grelot():
    return (f'<circle cx="50" cy="14" r="8" fill="none" stroke="{NOIR}" stroke-width="6"/>' + c(50, 56, 38, JAUNE)
            + p('M12.5 50H87.5A38 38 0 0 1 87.5 63H12.5A38 38 0 0 1 12.5 50Z', ROUGE) + c(50, 74, 5, NOIR) + rect(47.5, 74, 5, 19, NOIR, 2))


def ecusson(): return p('M12 10H88V50C88 73 70 87 50 95C30 87 12 73 12 50Z', NOIR) + rect(43, 22, 14, 54, JAUNE, 2) + rect(27, 36, 46, 14, JAUNE, 2)
def gland(): return rect(46, 3, 8, 20, VERT, 4) + p('M24 44H76C77 70 62 86 50 96C38 86 23 70 24 44Z', JAUNE) + p('M15 48C15 26 32 17 50 17C68 17 85 26 85 48Q85 52 80 52H20Q15 52 15 48Z', VERT)


ROMANDES = {'coeur': coeur, 'carreau': carreau, 'pique': pique, 'trefle': trefle}
ALEMANIQUES = {'coeur': rose, 'carreau': grelot, 'pique': ecusson, 'trefle': gland}

# Habits et cheveux propres à chaque couleur : (gauche, droite, col, cheveux,
# cheveux de la dame)
HABITS = {
    'coeur': (ROUGE, BLEU, JAUNE, '#6B4128', '#D09A35'),
    'carreau': (ROUGE, JAUNE, BLANC, '#A9522A', '#A9522A'),
    'pique': (BLEU, NOIR, JAUNE, '#3A2E2B', '#3A2E2B'),
    'trefle': (VERT, JAUNE, BLANC, '#8A5A2E', '#8A5A2E'),
}


class Figure:
    def __init__(self, couleur, symbole):
        self.a, self.b, self.col, self.cheveux, self.cheveux_dame = HABITS[couleur]
        self.bord = JAUNE if self.col == BLANC else self.col
        self.sym = symbole

    # ------------------------------------------------------------ éléments
    def tete(self): return rect(87, 150, 26, 34, OMBRE, 8) + rect(70, 92, 60, 74, PEAU, 30) + c(88, 130, 3.6, NOIR) + c(112, 130, 3.6, NOIR)
    def corps(self):
        return (p('M20 300C20 215 55 180 100 180V300Z', self.a) + p('M180 300C180 215 145 180 100 180V300Z', self.b)
                + p('M72 185L100 215L128 185Q100 172 72 185Z', self.col))
    def blason(self): return c(94, 254, 27, BLANC) + place(self.sym, 75, 235, .38)
    def main(self, x, y): return c(x, y, 12, PEAU)
    def epee(self):
        return (p('M154 200V66L160 50L166 66V200Z', ACIER) + rect(138, 198, 44, 9, NOIR if JAUNE == self.b else JAUNE, 4)
                + rect(156, 205, 8, 36, BOIS, 3) + c(160, 246, 7, NOIR if JAUNE == self.b else JAUNE) + self.main(160, 222))
    def rose(self):
        tige = VERT if self.b != VERT else NOIR
        return (trait('M158 158Q155 200 158 246', tige, 6) + p('M157 206Q180 200 182 180Q162 182 157 206Z', tige) + c(158, 140, 21, ROUGE)
                + p('M145 134Q158 122 171 134Q168 154 158 154Q148 154 145 134Z', '#B62A2D') + c(158, 137, 6, '#EE6A6A') + self.main(158, 222))
    def hallebarde(self):
        return (rect(158, 40, 8, 262, BOIS, 3) + p('M162 8L170 40L162 54L154 40Z', ACIER) + p('M165 60L180 50Q196 76 180 102L165 90Z', ACIER)
                + p('M159 66L138 76L159 86Z', ACIER) + self.main(162, 222))
    def couronne(self):
        # Ronde, posée bas sur le front, une croix au sommet
        s = p('M68 92C50 60 74 46 100 46C126 46 150 60 132 92Z', BLEU if self.a == ROUGE else ROUGE)
        s += trait('M70 90C56 64 76 48 100 48C124 48 144 64 130 90M100 48V90', JAUNE, 7) + rect(64, 86, 72, 16, JAUNE, 6)
        s += c(80, 94, 3.6, BLEU) + c(100, 94, 3.6, ROUGE) + c(120, 94, 3.6, BLEU)
        return place(s + rect(97, 14, 6, 32, JAUNE, 1.5) + rect(89, 21, 22, 6, JAUNE, 1.5) + c(100, 46, 5, JAUNE), 0, 10, 1)

    # ------------------------------------------------------------- figures
    def roi(self):
        return (self.corps() + rect(66, 98, 68, 56, self.cheveux, 24) + self.tete()
                + p('M69 132C69 178 86 194 100 196C114 194 131 178 131 132C126 146 114 143 100 143C86 143 74 146 69 132Z', self.cheveux)
                + self.couronne() + self.epee() + self.blason())
    def dame(self):
        return (p('M58 124C58 84 78 74 100 74C122 74 142 84 142 124V188Q142 200 128 200H72Q58 200 58 188Z', self.cheveux_dame) + self.corps() + self.tete()
                + p('M68 128C70 102 88 100 100 93C112 100 130 102 132 128C138 92 122 80 100 80C78 80 62 92 68 128Z', self.cheveux_dame)
                + p('M72 86C70 74 70 68 68 62Q80 66 84 74Q90 60 100 52Q110 60 116 74Q120 66 132 62C130 68 130 74 128 86Q100 76 72 86Z', JAUNE)
                + c(100, 51, 5, ROUGE) + self.rose() + self.blason())
    def valet(self):
        return (rect(65, 98, 70, 62, self.cheveux, 18) + self.corps() + self.tete() + p('M91 151Q100 146 109 151L106 166L100 178L94 166Z', self.cheveux)
                + p('M60 104Q56 76 84 72L126 68Q146 78 140 104Q100 94 60 104Z', self.a) + rect(58, 96, 84, 12, self.bord, 5) + self.hallebarde() + self.blason())
    def under(self):
        # Under : le symbole est en bas
        return (rect(66, 100, 68, 58, self.cheveux, 20) + self.corps() + self.tete() + p('M62 104C62 80 78 72 100 72C122 72 138 80 138 104Z', self.b)
                + p('M50 104Q100 86 150 104Q152 113 143 113Q100 100 57 113Q48 113 50 104Z', self.a)
                + p('M124 86C130 58 146 48 162 46C164 66 152 82 130 92Z', ROUGE if self.a == VERT else VERT)
                + c(100, 246, 39, BLANC) + place(self.sym, 68, 214, .64) + self.main(60, 256) + self.main(140, 256))
    def ober(self):
        # Ober : le symbole est en haut
        return (p('M136 300L158 172L184 178L176 300Z', self.b) + rect(66, 100, 68, 58, self.cheveux, 20) + self.corps() + self.tete()
                + p('M83 147Q92 139 100 145Q108 139 117 147Q108 155 100 151Q92 155 83 147Z', self.cheveux)
                + p('M66 104C64 70 90 60 112 64C132 68 136 86 134 104Z', self.a) + rect(61, 95, 78, 14, self.bord, 7) + c(100, 60, 8, self.bord)
                + self.main(171, 168) + place(self.sym, 143, 98, .55))
    def banniere(self):
        return (rect(30, 96, 9, 204, BOIS, 4) + p('M34.5 70L46 96L34.5 110L23 96Z', JAUNE) + p('M39 210H118Q102 240 114 268Q70 266 39 248Z', self.b)
                + p('M39 112H172Q184 112 179 124Q166 162 179 200Q184 214 172 214H39Z', self.a) + c(100, 163, 42, BLANC) + place(self.sym, 67, 130, .66))


def enregistrer(dessin, fichier):
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 297">{dessin}</svg>'
    png = subprocess.run(['rsvg-convert', '-w', '400'], input=svg.encode(), capture_output=True, check=True).stdout
    fichier.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(['magick', 'png:-', '-define', 'webp:lossless=true', str(fichier)], input=png, check=True)


if __name__ == '__main__':
    sortie = pathlib.Path(__file__).resolve().parent.parent / 'assets' / 'cartes'
    for couleur, symbole in ROMANDES.items():
        f = Figure(couleur, symbole())
        for valeur, dessin in {'valet': f.valet, 'dame': f.dame, 'roi': f.roi}.items():
            enregistrer(dessin(), sortie / 'romandes' / f'{couleur}_{valeur}.webp')
    for couleur, symbole in ALEMANIQUES.items():
        f = Figure(couleur, symbole())
        for valeur, dessin in {'dix': f.banniere, 'valet': f.under, 'dame': f.ober, 'roi': f.roi}.items():
            enregistrer(dessin(), sortie / 'alemaniques' / f'{couleur}_{valeur}.webp')
