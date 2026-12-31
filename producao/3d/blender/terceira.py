"""Terceira rodada, só para escolher: três famílias de potes (T8), de depósito de ovos (T6), de junção (T7) e de vitrine do produto (T1).
Grava em modelos/fazenda/opcoes com o nome t8_a_whey, t6_b_3, t7_c_esteira, t1_a...
Uso: blender -b --factory-startup -t 1 -P producao/3d/blender/terceira.py -- [começo do nome ...]"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.dont_write_bytecode = True
import maq
from maq import *
from lote7 import ovo as ovinho

base.SAIDA = os.path.normpath(os.path.join(AQUI, "../../../modelos/fazenda/opcoes"))
NATA, BREU, OURO3 = "fff6e0", "1d2b2c", "e8b43a"
VIDRO, VIDRO2 = "bfe0de", "9fcfd0"

# ------------------------------------------------------------------ os 9 produtos: cor do corpo, da faixa e da tampa
P = {"whey": ("f4ead2", "b5382c", "2a1c17"), "ovo": ("ffd257", "fff6e0", "b5382c"), "nobre": ("20242b", "e8b43a", "e8b43a"),
     "soja": ("5fa04a", "fff6e0", "2f6b35"), "hiper": ("2f6fb5", "ffc93c", "17375e"), "oleo": ("eebf2c", "fff6e0", "2f7f3a"),
     "amendoim": ("a8642f", "fff0cf", "c8452f"), "omega": ("f08a2a", "fff6e0", "f4f1ea"), "colageno": ("ef8fa6", "fff6e0", "f7e9ea")}


WHEY_ = "medidor"      # o símbolo do whey: vaca, medidor ou garrafa


def arco(cx, cy, rx, ry, a, b, n):
    return [(cx + math.cos(math.radians(a + (b - a) * i / n)) * rx, cy + math.sin(math.radians(a + (b - a) * i / n)) * ry) for i in range(n + 1)]


def formas(k):
    """O símbolo de cada produto, em pedaços: [(pontos, cor)]. Cabe em um círculo de raio 1."""
    if k == "whey":
        k = WHEY_
    if k == "vaca":      # a cabeça de uma vaca malhada
        o = [([(s * 0.4, 0.42), (s * 0.66, 0.6), (s * 1.02, 0.5), (s * 0.92, 0.2), (s * 0.5, 0.12)][::-s], "2a1c17") for s in (1, -1)]
        h = [([(s * 0.22, 0.6), (s * 0.34, 1.0), (s * 0.5, 0.92), (s * 0.44, 0.5)][::-s], "d8b45a") for s in (1, -1)]
        return o + h + [([(-0.5, 0.55), (-0.52, 0.1), (-0.36, -0.55), (0.36, -0.55), (0.52, 0.1), (0.5, 0.55), (0.25, 0.7), (-0.25, 0.7)], "2a1c17"), ([(-0.14, 0.68), (-0.12, 0.1), (-0.2, -0.3), (0.2, -0.3), (0.12, 0.1), (0.14, 0.68)], "fffaf0"),
            (arco(0, -0.56, 0.52, 0.34, 0, 337, 14), "f0a090")] + [(arco(s * 0.2, -0.54, 0.08, 0.1, 0, 300, 5), "8a3f3a") for s in (1, -1)] + [(arco(s * 0.31, 0.14, 0.09, 0.11, 0, 300, 5), "fffaf0") for s in (1, -1)]
    if k == "medidor":      # a colher medidora cheia de pó
        return [([(0.3, 0.02), (0.98, 0.3), (0.92, 0.52), (0.3, 0.26)], "8f2a22"), (arco(-0.2, 0.2, 0.58, 0.42, 0, 180, 9), "e2cfa4"), ([(-0.84, 0.22), (-0.62, -0.72), (0.22, -0.72), (0.44, 0.22)], "c8452f"), ([(-0.84, 0.22), (-0.8, 0.05), (0.4, 0.05), (0.44, 0.22)], "8f2a22")]
    if k == "garrafa":      # a garrafa de leite
        return [([(-0.42, -0.9), (0.42, -0.9), (0.46, 0.1), (0.2, 0.5), (0.2, 0.75), (-0.2, 0.75), (-0.2, 0.5), (-0.46, 0.1)], "5b7f8c"), ([(-0.32, -0.8), (0.32, -0.8), (0.35, 0.02), (0.2, 0.22), (-0.2, 0.22), (-0.35, 0.02)], "fffdf6"), ([(-0.27, 0.72), (0.27, 0.72), (0.27, 0.96), (-0.27, 0.96)], "c8452f")]
    if k == "ovo":
        o = [(math.sin(t) * (0.66 - 0.13 * math.cos(t)), math.cos(t) * 0.86) for t in (i / 16 * math.tau for i in range(16))]
        return [(o, "fffaf0"), (arco(0, -0.12, 0.34, 0.34, 0, 337, 14), "f2a51f")]
    if k == "nobre":
        return [([(-0.8, -0.55), (0.8, -0.55), (0.9, 0.5), (0.42, 0.05), (0, 0.8), (-0.42, 0.05), (-0.9, 0.5)], "e8b43a")]
    if k == "soja":
        return [([(-0.75, -0.7), (-0.6, 0.15), (0.0, 0.75), (0.8, 0.85), (0.75, 0.05), (0.2, -0.55), (-0.5, -0.6)], "3f8a3f")]
    if k == "hiper":
        return [([(-0.6, -0.12), (0.6, -0.12), (0.6, 0.12), (-0.6, 0.12)], "17375e")] + [([(s * 0.42, -0.55), (s * 0.66, -0.55), (s * 0.66, 0.55), (s * 0.42, 0.55)][::s], "17375e") for s in (1, -1)] + [([(s * 0.7, -0.36), (s * 0.92, -0.36), (s * 0.92, 0.36), (s * 0.7, 0.36)][::s], "17375e") for s in (1, -1)]
    if k == "oleo":
        return [([(0, 0.95)] + arco(0, -0.18, 0.6, 0.6, 35, -215, 12), "e8a21a")]
    if k == "amendoim":
        return [(arco(0, 0.42, 0.44, 0.46, -50, 230, 9) + arco(0, -0.38, 0.54, 0.52, 130, 410, 9), "c98a45")]
    if k == "omega":
        return [(arco(0.18, 0, 0.68, 0.42, 0, 340, 14), "e8742a"), ([(-0.35, 0), (-0.92, 0.48), (-0.8, 0), (-0.92, -0.48)], "e8742a"), (arco(0.52, 0.1, 0.09, 0.09, 0, 300, 5), "1d2b2c")]
    return [([(0, -0.8), (0.85, 0.1), (0.8, 0.55), (0.42, 0.75), (0, 0.42), (-0.42, 0.75), (-0.8, 0.55), (-0.85, 0.1)], "e0567a")]


def selo(p, k, y, r, t, lados=4, fundo=NATA, disco=True, inclina=0):
    """O símbolo em um disco, em volta do pote. r = distância do meio, t = raio do disco."""
    for i in range(lados):
        g = i * 360 / lados
        m = Matrix.Rotation(math.radians(g), 4, "Y") @ Matrix.Translation((0, y, r)) @ Matrix.Rotation(math.radians(-inclina), 4, "X")
        if disco:
            c = [p.b.verts.new(m @ Vector((math.cos(a) * t, math.sin(a) * t, d))) for d in (-0.02, 0.004) for a in (j / 16 * math.tau for j in range(16))]
            p.face(c[16:], fundo)
            for j in range(16):
                p.face((c[j], c[(j + 1) % 16], c[16 + (j + 1) % 16], c[16 + j]), fundo)
        for n, (pts, cor) in enumerate(formas(k)):
            z = 0.007 + n * 0.003
            p.face([p.b.verts.new(m @ Vector((a * t * 0.76, b * t * 0.76, z))) for a, b in pts], cor)
            f = [p.b.verts.new(m @ Vector((a * t * 0.76, b * t * 0.76, z - 0.012))) for a, b in pts]
            p.face(f, cor)


def tampa_(p, r, y, h, cor, n=16):
    p.torno([(r, 0, cor), (r * 1.03, h * 0.12, cor), (r * 1.03, h * 0.85, cor), (r * 0.94, h, cor)], y=y, n=n, onda=(1, 2))


# ================================================================== A. Cada um na sua embalagem
def pote_a(k):
    p = Peca()
    c, f, t = P[k]
    if k == "whey":
        p.torno([(0.15, 0, c), (0.16, 0.015, c), (0.16, 0.05, f), (0.16, 0.235, c), (0.16, 0.27, c), (0.13, 0.29, c)], n=18); tampa_(p, 0.155, 0.285, 0.075, t, 18)
        selo(p, k, 0.143, 0.158, 0.085)
    elif k == "ovo":
        p.torno([(0.1, 0, c), (0.165, 0.06, c), (0.185, 0.15, c), (0.165, 0.25, c), (0.13, 0.3, c)], n=18)
        p.torno([(0.14, 0, t), (0.14, 0.03, NATA), (0.125, 0.09, NATA), (0.08, 0.145, NATA), (0.02, 0.165, NATA)], y=0.29, n=16)
        selo(p, k, 0.15, 0.183, 0.085)
    elif k == "nobre":
        p.cx((0.27, 0.31, 0.27), c, 0, 0.165, 0, q=0.03); p.cx((0.278, 0.03, 0.278), f, 0, 0.05, 0, q=0.012); p.cx((0.278, 0.03, 0.278), f, 0, 0.285, 0, q=0.012)
        p.cx((0.22, 0.03, 0.22), f, 0, 0.33, 0, q=0.01, mat=METAL); p.cx((0.17, 0.06, 0.17), f, 0, 0.365, 0, q=0.02, mat=METAL)
        selo(p, k, 0.167, 0.137, 0.09, fundo="20242b", disco=False)
    elif k == "soja":      # saquinho em pé
        p.casco([(-0.105, 0, 0, 0, c)] and [(-0.1, 0.02, 0.14, 0.02, c), (0.1, 0.02, 0.14, 0.02, c)], n=4)
        k_ = [(0.15, 0.0, 0.1), (0.165, 0.1, 0.105), (0.155, 0.24, 0.06), (0.15, 0.32, 0.012), (0.15, 0.4, 0.01)]
        an = [[p.b.verts.new((sx * w, y, sz * d)) for sx, sz in ((1, 0.35), (0.7, 1), (-0.7, 1), (-1, 0.35), (-1, -0.35), (-0.7, -1), (0.7, -1), (1, -0.35))] for w, y, d in k_]
        for i, (a, b) in enumerate(zip(an, an[1:])):
            for j in range(8):
                p.face((a[j], a[(j + 1) % 8], b[(j + 1) % 8], b[j]), t if i == 3 else c)
        p.face(an[-1], t); p.face(an[0], c)
        selo(p, k, 0.165, 0.1, 0.095, 2, inclina=10)
    elif k == "hiper":      # balde com alça
        p.torno([(0.19, 0, c), (0.2, 0.02, c), (0.215, 0.12, f), (0.23, 0.29, c), (0.235, 0.38, c)], n=20)
        p.torno([(0.255, 0, t), (0.255, 0.045, t), (0.235, 0.06, t)], y=0.375, n=20)
        p.tubo([(0.245 * math.cos(a), 0.36 + 0.24 * math.sin(a) * 0.95, 0) for a in (math.radians(g) for g in range(0, 181, 20))], 0.012, CLARO, METAL, 5)
        p.cl(0.022, 0.14, t, 0, 0.59, 0, (0, 0, 90), n=8)
        selo(p, k, 0.205, 0.225, 0.105, 4, inclina=4)
    elif k == "oleo":      # garrafa
        p.torno([(0.105, 0, c), (0.115, 0.02, c), (0.115, 0.1, f), (0.115, 0.25, c), (0.112, 0.29, c), (0.05, 0.4, c), (0.042, 0.45, t), (0.05, 0.455, t), (0.05, 0.52, t)], n=16)
        selo(p, k, 0.175, 0.114, 0.075)
    elif k == "amendoim":      # vidro sextavado, baixo e largo
        p.torno([(0.17, 0, c), (0.185, 0.02, c), (0.185, 0.19, c), (0.15, 0.225, VIDRO)], n=8); tampa_(p, 0.16, 0.225, 0.07, t, 18)
        p.torno([(0.1865, 0.045, f), (0.1865, 0.165, f)], n=8)
        p.torno([(0.163, 0, NATA), (0.163, 0.016, NATA)], y=0.25, n=18)
        selo(p, k, 0.105, 0.174, 0.068, 4, disco=False)
    elif k == "omega":      # frasco pequeno
        p.torno([(0.085, 0, c), (0.095, 0.015, c), (0.095, 0.035, f), (0.095, 0.135, c), (0.09, 0.16, c), (0.055, 0.185, c)], n=14); tampa_(p, 0.062, 0.18, 0.06, t, 14)
        selo(p, k, 0.085, 0.094, 0.056)
    else:      # tubo alto e fino
        p.torno([(0.095, 0, t), (0.1, 0.03, c), (0.1, 0.15, f), (0.1, 0.32, c), (0.1, 0.42, t), (0.1, 0.43, t), (0.104, 0.44, t), (0.104, 0.51, t), (0.095, 0.52, t)], n=18)
        selo(p, k, 0.235, 0.099, 0.075)
    return {"corpo": p}


# ================================================================== B. Empório da roça: lata, barril, vidro com pano, rolha
def pano(p, r, y, a, b):
    p.torno([(r * 1.32, -0.075, a), (r * 1.06, -0.02, a), (r * 1.05, 0.02, a), (r * 0.7, 0.045, a), (0.02, 0.055, a)], y=y, n=16, onda=(0,), trama=b)
    p.torno([(r * 1.08, -0.03, CREME), (r * 1.08, -0.008, CREME)], y=y, n=16)


def pote_b(k):
    p = Peca()
    if k == "whey":      # lata de biscoito
        p.torno([(0.17, 0, OURO2), (0.17, 0.02, "b5382c"), (0.17, 0.08, "f4ead2"), (0.17, 0.24, "b5382c"), (0.17, 0.29, OURO2), (0.17, 0.31, OURO2)], n=20)
        p.torno([(0.178, 0, "b5382c"), (0.178, 0.05, OURO2), (0.15, 0.065, "b5382c"), (0.04, 0.075, OURO2), (0.035, 0.11, OURO2)], y=0.3, n=20)
        selo(p, k, 0.16, 0.168, 0.078)
    elif k == "ovo":      # cesto de palha com ovos à mostra
        p.torno([(0.12, 0, PALHA), (0.16, 0.06, PALHA2), (0.18, 0.13, PALHA), (0.185, 0.19, PALHA2), (0.2, 0.21, MAD2), (0.17, 0.215, MAD2)], n=14, trama="d8b45a")
        for i in range(6):
            p.bola((0.058, 0.075, 0.058), ("fbf0dc", "eec39a", "fff8ea")[i % 3], math.cos(i / 6 * math.tau) * 0.105, 0.225, math.sin(i / 6 * math.tau) * 0.105, sub=2)
        p.bola((0.062, 0.08, 0.062), "fff8ea", 0, 0.27, 0, sub=2)
        selo(p, k, 0.105, 0.172, 0.066, inclina=-12)
    elif k == "nobre":      # lata sextavada, preta e dourada
        p.torno([(0.16, 0, OURO3), (0.165, 0.03, "20242b"), (0.165, 0.33, OURO3), (0.165, 0.35, OURO3), (0.13, 0.385, "20242b"), (0.05, 0.4, OURO3), (0.05, 0.42, OURO3), (0.03, 0.46, OURO3)], n=6)
        for i in range(3):
            selo(p, k, 0.18, 0.147, 0.085, 6, disco=False) if i == 0 else None
    elif k == "soja":      # saco de juta amarrado
        p.torno([(0.13, 0, "c9ab74"), (0.175, 0.05, "c9ab74"), (0.18, 0.16, "c9ab74"), (0.14, 0.27, "c9ab74"), (0.06, 0.315, "3f8a3f"), (0.06, 0.335, "c9ab74"), (0.115, 0.4, "b3945f"), (0.09, 0.4, "8f7446")], n=12, onda=(5, 6, 7))
        for s in (1, -1):
            p.bola((0.045, 0.014, 0.09), "5fa04a", s * 0.07, 0.35, 0.05, (0, s * 50, s * 25))
        selo(p, k, 0.13, 0.178, 0.085, fundo="e9dcc0")
    elif k == "hiper":      # barril
        p.torno([(0.18, 0, MAD), (0.225, 0.14, MAD), (0.235, 0.22, MAD), (0.225, 0.3, MAD), (0.18, 0.44, MAD2), (0.165, 0.44, MAD2), (0.165, 0.425, "a8764a")], n=16, trama="a8764a")
        for y, r in ((0.05, 0.199), (0.13, 0.226), (0.31, 0.226), (0.39, 0.199)):
            p.torno([(r + 0.006, -0.016, ACO), (r + 0.006, 0.016, ACO)], y=y, n=16)
        selo(p, k, 0.22, 0.238, 0.095, fundo="ffc93c")
    elif k == "oleo":      # garrafão com rolha e palha
        p.torno([(0.13, 0, PALHA), (0.155, 0.05, PALHA2), (0.15, 0.13, PALHA), (0.145, 0.15, "eebf2c"), (0.14, 0.21, "eebf2c"), (0.09, 0.3, "eebf2c"), (0.045, 0.34, "eebf2c"), (0.042, 0.42, "f7d560"), (0.056, 0.425, "f7d560"), (0.056, 0.445, "f7d560")], n=16)
        p.cl(0.036, 0.07, "b98a56", 0, 0.47, 0, rt=0.042, n=10)
        p.tubo([(0.05, 0.4, 0), (0.12, 0.4, 0), (0.135, 0.34, 0), (0.12, 0.27, 0)], 0.014, "eebf2c", n=6)
        selo(p, k, 0.18, 0.152, 0.062)
    elif k == "amendoim":      # vidro com pano xadrez
        p.torno([(0.14, 0, "a8642f"), (0.155, 0.02, "a8642f"), (0.155, 0.2, "a8642f"), (0.15, 0.22, VIDRO), (0.12, 0.25, VIDRO), (0.12, 0.27, VIDRO)], n=16)
        pano(p, 0.13, 0.28, "c8452f", "fff0e6")
        selo(p, k, 0.11, 0.153, 0.075)
    elif k == "omega":      # frasco de botica
        p.torno([(0.09, 0, "8a4a1c"), (0.1, 0.015, "8a4a1c"), (0.1, 0.13, "8a4a1c"), (0.04, 0.17, "8a4a1c"), (0.038, 0.2, "a35c26"), (0.05, 0.205, "a35c26"), (0.05, 0.22, "a35c26")], n=14)
        p.cl(0.034, 0.04, "b98a56", 0, 0.235, 0, rt=0.04, n=10)
        selo(p, k, 0.075, 0.099, 0.056)
    else:      # garrafa de leite cor de rosa
        p.torno([(0.105, 0, "f2a5b6"), (0.12, 0.015, "f2a5b6"), (0.12, 0.23, "f2a5b6"), (0.065, 0.34, "f2a5b6"), (0.062, 0.4, "fbdbe2"), (0.075, 0.405, "fbdbe2"), (0.075, 0.43, "fbdbe2")], n=16)
        pano(p, 0.07, 0.435, "fff6f0", "e0567a")
        selo(p, k, 0.13, 0.119, 0.078)
    return {"corpo": p}


# ================================================================== C. A tampa é o ingrediente
def pote_c(k):
    p = Peca()
    c, f, t = P[k]
    r, h = {"hiper": (0.2, 0.28), "omega": (0.11, 0.17), "oleo": (0.125, 0.26), "colageno": (0.12, 0.26), "amendoim": (0.17, 0.19)}.get(k, (0.155, 0.23))
    p.torno([(r * 0.92, 0, c), (r, 0.02, c), (r, h * 0.22, f), (r, h * 0.34, c), (r, h, c), (r * 0.9, h + 0.02, c)], n=18)
    p.torno([(r * 1.04, 0, t), (r * 1.04, 0.04, t), (r * 0.9, 0.055, t)], y=h + 0.01, n=18)
    y = h + 0.06
    if k == "whey":
        p.torno([(0.05, 0, "ffffff"), (0.1, 0.035, "ffffff"), (0.115, 0.085, "ffffff"), (0.09, 0.145, "ffffff"), (0.045, 0.205, "ffffff"), (0.004, 0.26, "ffffff")], y=y - 0.01, n=14)
    elif k == "ovo":
        p.torno([(0.05, 0, "fff8ea"), (0.1, 0.035, "fff8ea"), (0.115, 0.09, "fff8ea"), (0.1, 0.15, "fff8ea"), (0.06, 0.2, "fff8ea"), (0.01, 0.22, "fff8ea")], y=y - 0.01, n=14)
    elif k == "nobre":
        p.torno([(0.105, 0, OURO3), (0.115, 0.05, OURO3), (0.1, 0.05, "b5382c"), (0.05, 0.09, "b5382c"), (0.01, 0.1, "b5382c")], y=y - 0.01, n=16, mat=FOSCO)
        for i in range(6):
            a = i / 6 * math.tau
            p.cl(0.036, 0.13, OURO3, math.cos(a) * 0.112, y + 0.09, math.sin(a) * 0.112, rt=0.004, n=4); p.bola(0.022, "fff6e0", math.cos(a) * 0.112, y + 0.165, math.sin(a) * 0.112)
    elif k == "soja":
        for i, (a, z) in enumerate(((-0.085, 0), (0, 0.012), (0.085, 0))):
            p.bola(0.068, "a9cf5a", a, y + 0.06, z, sub=2)
        p.tubo([(-0.15, y + 0.02, 0), (-0.08, y - 0.005, 0.0), (0.08, y - 0.005, 0.0), (0.16, y + 0.05, 0)], 0.045, "3f8a3f", n=7)
        for s in (1, -1):
            p.bola((0.05, 0.12, 0.016), "3f8a3f", s * 0.06, y + 0.17, 0, (0, 0, -s * 28))
    elif k == "hiper":
        p.cl(0.03, 0.4, CLARO, 0, y + 0.1, 0, (0, 0, 90), n=10, mat=METAL)
        for s in (1, -1):
            p.cl(0.115, 0.055, BREU, s * 0.12, y + 0.1, 0, (0, 0, 90), n=14); p.cl(0.085, 0.045, "ffc93c", s * 0.17, y + 0.1, 0, (0, 0, 90), n=14)
    elif k == "oleo":
        p.torno([(0.05, 0, "ffc52e"), (0.09, 0.03, "ffc52e"), (0.105, 0.08, "ffc52e"), (0.08, 0.145, "ffc52e"), (0.035, 0.21, "ffc52e"), (0.004, 0.26, "ffc52e")], y=y - 0.01, n=14)
        for s in (1, -1):
            p.bola((0.05, 0.012, 0.085), "3f8a3f", s * 0.09, y + 0.02, 0, (0, 90, s * 25))
    elif k == "amendoim":
        p.bola((0.085, 0.075, 0.08), "d9a05a", -0.07, y + 0.055, 0, sub=2); p.bola((0.1, 0.085, 0.09), "d9a05a", 0.07, y + 0.06, 0, sub=2); p.cl(0.066, 0.1, "d9a05a", 0, y + 0.055, 0, (0, 0, 90), n=12)
        for a in (-0.1, -0.05, 0.05, 0.11):
            p.torno([(0.082 if a < 0 else 0.093, -0.004, "b87a38"), (0.082 if a < 0 else 0.093, 0.004, "b87a38")], a, y + 0.057, 0, (0, 0, 90), n=12)
    elif k == "omega":
        p.bola((0.12, 0.065, 0.042), "ff9a3c", 0.03, y + 0.09, 0, sub=2); p.prisma([(-0.07, 0), (-0.17, 0.085), (-0.14, 0), (-0.17, -0.085)], 0.03, "e8742a", 0, y + 0.09, 0)
        p.prisma([(-0.04, 0), (0.06, 0), (-0.02, 0.07)], 0.02, "e8742a", 0.02, y + 0.14, 0)
        for s in (1, -1):
            p.bola(0.013, BREU, 0.105, y + 0.105, s * 0.027)
        p.cl(0.02, 0.05, t, 0.02, y + 0.01, 0, n=8)
    else:
        for i in range(5):
            a = i / 5 * math.tau + math.pi / 2
            p.bola((0.058, 0.058, 0.03), "f06f90", math.cos(a) * 0.075, y + 0.13 + math.sin(a) * 0.075, 0, sub=2)
        p.bola((0.045, 0.045, 0.042), "ffd257", 0, y + 0.13, 0, sub=2); p.cl(0.016, 0.08, "3f8a3f", 0, y + 0.02, 0, n=6)
    selo(p, k, h * 0.68, r - 0.002, min(0.075, h * 0.3))
    return {"corpo": p}


# ================================================================== T6. Depósito de ovos baixo
ALTOS = (1.2, 1.4, 1.7, 2.0, 2.3)
CORPO = 0.8      # altura da caixa: a boca da esteira cabe inteira


def base6(n, alto_corpo=None):
    p = Peca()
    y0 = chao(p, n, 2, 2)
    y = paredes(p, n, y0, (alto_corpo or 0.99) - y0, OURO2, OXI)
    for s in (1, -1):
        boca(p, n, s, lambda p, x, y, z: [ovinho(p, x + d, y, z - 0.02, 1.3, i) for i, d in enumerate((-0.18, 0.0, 0.18))])
    return p, y


def fim6(p, n, ovos, nome=True):
    d = {"corpo": p, **{"ovos_%d" % (i + 1): q for i, q in enumerate(ovos)}, "lampada": lampada(p, n, h=ALTOS[n - 1] + 0.75)}
    if nome:
        d["letreiro"] = letreiro(p, n, "OVOS", (0.93, 0.93, 0.95, 0.94, 0.94)[n - 1], 0.62, 0, 1.2, 0.3)
    return d


MOLD = (MAD2, CAL, ACO, INOX, INOX)
PRAT = (MAD, MAD3, GALV, INOX, INOX)


def camada(xs, zs, y, e=1.5):
    q = Peca()
    for i, x in enumerate(xs):
        for j, z in enumerate(zs):
            ovinho(q, x, y, z, e, i + j)
    return q


def faixa6(a, b, n):
    return [a + (b - a) * i / (n - 1) for i in range(n)]


def dep_a(n):
    """Arquibancada: degraus de ovos, todos virados para quem olha. Cada nível ganha um degrau."""
    p, y = base6(n)
    topo = ALTOS[n - 1]
    degraus = (1, 2, 3, 4, 4)[n - 1]
    fundo = 1.64 / degraus
    sobe = (topo - 0.14 - y) / max(1, degraus - 1) if degraus > 1 else 0
    ovos = [Peca() for _ in range(4)]
    for k in range(degraus):
        x = 0.82 - fundo * (k + 0.5)
        h = y + sobe * k
        if k:
            p.cx((fundo * (degraus - k), sobe, 1.66), (MAD3, "e3cf9c", OURO2, OURO2, BRANCO)[n - 1], 0.82 - fundo * k - fundo * (degraus - k) / 2, h - sobe / 2, 0, v=0.03)
        p.cx((0.05, 0.07, 1.68), MOLD[n - 1] if n < 4 else OXI, x + fundo / 2 - 0.02, h + 0.03, 0)
        filas = faixa6(x - fundo / 2 + 0.13, x + fundo / 2 - 0.13, max(1, round(fundo / 0.17))) if fundo > 0.42 else [x - 0.08, x + 0.06]
        for i, xx in enumerate(filas):
            for j, z in enumerate(faixa6(-0.72, 0.72, 9)):
                ovinho(ovos[(j * 4 // 9 if degraus == 1 else min(3, k * 4 // degraus + (j > 4) * (degraus == 2)))], xx, h, z, 1.5, i + j)
    if n >= 4:      # vidro na frente de cada degrau: só o brilho e a moldura
        for z in (-0.83, 0.83):
            p.cano((0.8, y + 0.12, z), (-0.8, topo - 0.02, z), 0.022, INOX, METAL, 6)
    if n == 5:
        p.cx((0.06, 0.05, 1.7), "ffe08a", -0.8, topo + 0.0, 0, mat=LUZ)
    if n == 1:
        p.cx((1.76, 0.1, 0.05), MAD2, 0, y + 0.04, 0.84); p.cx((1.76, 0.1, 0.05), MAD2, 0, y + 0.04, -0.84)
    return fim6(p, n, ovos)


def dep_b(n):
    """Vitrine de padaria: os ovos ficam em gavetas de vidro, embaixo de uma tampa inteira."""
    p, y = base6(n)
    topo = ALTOS[n - 1]
    andares = (1, 1, 2, 3, 3)[n - 1]
    ovos = [Peca() for _ in range(4)]
    tampo = 0.07
    vao = (topo - tampo - y) / andares
    X = 0.8
    for k in range(andares):
        h = y + vao * k
        if k:
            p.cx((2 * X, 0.03, 2 * X), PRAT[n - 1], 0, h - 0.015, 0, mat=METAL if n > 2 else FOSCO)
        xs, zs = faixa6(-0.66, 0.66, 7), faixa6(-0.66, 0.66, 7)
        for i, x in enumerate(xs):
            for j, z in enumerate(zs):
                if abs(x) > 0.4 or abs(z) > 0.4 or andares == 1:
                    ovinho(ovos[k * 4 // andares + (0 if andares == 4 else (i + j) % 2 if andares == 2 else (i // 2) % 4 if andares == 1 else (k == 2 and j > 3))], x, h, z, min(1.5, (vao - 0.03) / 0.115), i + j)
    for x in (X, -X):
        for z in (X, -X):
            p.cx((0.09, topo - y, 0.09), MOLD[n - 1] if n > 1 else MAD2, x, (y + topo) / 2, z, mat=METAL if n > 3 else FOSCO)
    c = (MAD, "e3cf9c", OXI, OURO2, BRANCO)[n - 1]
    if n == 1:
        for i in range(5):      # ripas com vão: os ovos aparecem por cima
            p.cx((0.11, 0.05, 1.86), (MAD, MAD3)[i % 2], -0.84 + i * 0.42, topo - 0.03, 0, (0, 0, rr(-0.6, 0.6)), v=0.05)
        for z in (0.88, -0.88):
            p.cx((1.86, 0.05, 0.1), MAD2, 0, topo - 0.03, z)
    else:
        p.cx((1.86, tampo, 1.86), c, 0, topo - tampo / 2, 0, q=0.03)
        p.cx((1.9, 0.035, 1.9), OXI if n != 3 else CAL, 0, topo - tampo + 0.01, 0, q=0.012)
    if n > 1:      # o brilho do vidro
        for z in (0.35, -0.35):
            for d in (0, 0.1):
                p.cano((X + 0.03, y + 0.05, z + d), (X + 0.03, topo - 0.12, z + d - 0.22), 0.012 - d * 0.05, "e8f6f6", n=3)
    if n > 3:
        p.cx((1.4, 0.03, 0.07), "ffe08a", 0, topo - tampo - 0.02, -0.68, mat=LUZ); p.cx((0.07, 0.03, 1.4), "ffe08a", 0.68, topo - tampo - 0.02, 0, mat=LUZ)
    return fim6(p, n, ovos)


def dep_c(n):
    """Ninho: um cesto redondo cheio de ovos. O monte cresce com o estoque. Nos níveis altos, ganha uma redoma."""
    p, y = base6(n)
    topo = ALTOS[n - 1]
    r = 0.78
    alto = topo - y
    borda = min(alto * 0.62, 0.34) if n < 4 else 0.26
    a, b = ((PALHA, PALHA2), (PALHA2, "e3cf9c"), (GALV, ACO), (OURO2, OXI), (BRANCO, OURO2))[n - 1]
    p.torno([(r * 0.86, 0, a), (r, borda * 0.5, a), (r * 1.05, borda, b), (r * 1.08, borda + 0.03, b), (r * 0.98, borda + 0.03, b), (r * 0.9, borda * 0.6, FUNDO6)], y=y, n=20, trama=b if n < 3 else None)
    p.cl(r * 0.92, 0.03, "4a3726", 0, y + borda * 0.55, 0, n=20)
    ovos = []
    teto = alto - borda * 0.6 - (0.16 if n > 3 else 0.17)
    for k in range(4):
        q = Peca()
        rk = r * 0.8 * (1 - k / 4.6)
        h = y + borda * 0.62 + max(0.02, teto) * k / 3.4
        q.cl(rk * 0.86, max(0.05, teto / 3.4), CAL2, 0, h + 0.01, 0, rt=rk * 0.7, n=14)
        m = max(5, round(rk * math.tau / 0.165))
        for i in range(m):
            t = i / m * math.tau + k * 0.3
            ovinho(q, math.cos(t) * rk, h, math.sin(t) * rk, 1.55, i + k)
        if k == 3:
            ovinho(q, 0.04, h + 0.03, 0, 1.6, 2); ovinho(q, -0.12, h + 0.01, 0.05, 1.5, 1)
        ovos.append(q)
    if n > 3:      # redoma: arcos finos, para o vidro não esconder os ovos
        H = topo - y - borda - 0.06
        for g in range(0, 180, 45):
            c, s = math.cos(math.radians(g)), math.sin(math.radians(g))
            p.tubo([(math.cos(t) * r * 1.0 * c, y + borda + math.sin(t) * H, math.cos(t) * r * 1.0 * s) for t in (i / 10 * math.pi for i in range(11))], 0.018, INOX, METAL, 5)
        p.torno([(0.1, 0, OXI), (0.1, 0.05, OXI), (0.03, 0.07, OURO3)], y=topo - 0.07, n=12)
    if n == 5:
        p.torno([(r * 1.09, 0, "ffe08a"), (r * 1.09, 0.04, "ffe08a")], y=y + borda - 0.02, n=24, mat=LUZ)
    return fim6(p, n, ovos)


FUNDO6 = "4a3726"

# ================================================================== T7. Junção
CONC_, TEAL, TEAL2 = "bdb7a9", "2f8580", "23655f"


def pes7(p, l=0.42):
    for x in (l, -l):
        for z in (l, -l):
            p.cx((0.09, 0.44, 0.09), ACO, x, 0.26, z); p.cx((0.18, 0.09, 0.18), CONC_, x, 0.045, z, q=0.015)


def marco(p, x, z, cor, luz=False):
    """O indicador baixo, na saída."""
    p.cx((0.16, 0.3, 0.16), BREU, x, 0.62, z, q=0.02)
    p.cl(0.085, 0.09, cor, x, 0.81, z, n=14, rt=0.07, mat=LUZ if luz else FOSCO)


def junta_a():
    """Mesa de roletes: os rolos viram para onde o item vai, e uma linha de luz mostra o caminho."""
    p = Peca(); pes7(p)
    p.cx((1.06, 0.12, 1.06), TEAL, 0, 0.51, 0, q=0.02); p.cx((0.94, 0.02, 0.94), BREU, 0, 0.572, 0)
    for z in faixa6(0.4, -0.4, 8):
        for x0, x1 in ((-0.42, -0.02), (0.02, 0.42)):
            p.cano((x0, 0.585, z), (x1, 0.585, z), 0.034, CLARO, METAL, 8)
    luz = Peca()
    luz.cx((0.05, 0.012, 1.0), "ffe08a", 0, 0.625, 0, mat=LUZ); luz.cx((0.5, 0.012, 0.05), "ffe08a", 0.25, 0.625, 0, mat=LUZ)
    for x in (0.5, -0.5):
        for z in (0.5, -0.5):
            p.cl(0.055, 0.17, OURO3, x, 0.6, z, n=10)
    return {"corpo": p, "luz": luz}


def junta_b():
    """Desviador: a borracha passa direto e um braço empurra para o lado."""
    p = Peca(); pes7(p)
    p.cx((1.06, 0.12, 1.06), TEAL, 0, 0.5, 0, q=0.02); p.cx((0.96, 0.02, 0.96), "2b3336", 0, 0.59, 0)
    for z in faixa6(0.42, -0.42, 13):
        p.cx((0.94, 0.006, 0.012), "3a4448", 0, 0.602, z)
    p.cx((0.06, 0.14, 1.06), TEAL, -0.5, 0.63, 0); p.cx((0.06, 0.03, 1.06), NATA, -0.5, 0.71, 0)
    p.cl(0.13, 0.2, BREU, -0.47, 0.72, 0.4, n=14); p.cl(0.09, 0.07, OURO3, -0.47, 0.85, 0.4, n=14)
    q = Peca()
    q.cx((0.95, 0.12, 0.055), OURO3, 0.45, 0, 0, q=0.015)
    for i in range(4):
        q.cx((0.1, 0.122, 0.057), BREU, 0.14 + i * 0.21, 0, 0, (0, 0, 24))
    q.cl(0.045, 0.13, OXI, 0.93, 0, 0, n=10)
    return {"corpo": p, "braco": (q, (-0.47, 0.7, 0.4))}


def junta_c():
    """Plataforma giratória: um disco com um trilho de borracha que se vira para a saída da vez."""
    p = Peca(); pes7(p, 0.36)
    p.cl(0.6, 0.12, TEAL, 0, 0.5, 0, n=28); p.torno([(0.62, 0, NATA), (0.62, 0.03, NATA), (0.52, 0.03, NATA)], y=0.555, n=28)
    q = Peca()
    q.cl(0.53, 0.05, CLARO, 0, 0, 0, n=28, mat=METAL); q.cx((0.72, 0.03, 0.96), "2b3336", 0, 0.018, 0)
    for s in (1, -1):
        q.cx((0.05, 0.08, 0.84), OURO3, s * 0.38, 0.05, 0, q=0.01)
    for z in (0.28, 0.0, -0.28):
        for s in (1, -1):
            q.cx((0.24, 0.008, 0.07), "ffd96a", s * 0.085, 0.037, z, (0, s * -40, 0))
    return {"corpo": p, "disco": (q, (0, 0.585, 0))}


def cano_a():
    """Bojo de vidro: o leite aparece dentro, e a linha de luz mostra o caminho."""
    p = Peca()
    p.cl(0.29, 0.1, TEAL, 0, 0.14, 0, n=20); p.cl(0.265, 0.34, "f7fbf6", 0, 0.35, 0, n=20); p.torno([(0.29, 0, OURO3), (0.29, 0.04, OURO3)], y=0.33, n=20); p.torno([(0.29, 0, TEAL), (0.29, 0.07, TEAL), (0.24, 0.09, BREU)], y=0.51, n=20); p.cx((0.3, 0.1, 0.3), CONC_, 0, 0.05, 0, q=0.015)
    for g in range(4):
        a = math.radians(g * 90)
        p.cl(0.19, 0.06, NATA, math.sin(a) * 0.26, 0.35, math.cos(a) * 0.26, (90, g * 90, 0) if g % 2 == 0 else (0, 0, 90), n=14)
    luz = Peca(); luz.cx((0.06, 0.012, 0.44), "ffe08a", 0, 0.606, 0, mat=LUZ); luz.cx((0.22, 0.012, 0.06), "ffe08a", 0.11, 0.606, 0, mat=LUZ)
    return {"corpo": p, "luz": luz}


def cano_b():
    """Registro com alavanca que aponta quem recebe primeiro."""
    p = Peca()
    p.bola((0.27, 0.27, 0.27), TEAL, 0, 0.35, 0, sub=2); p.cx((0.3, 0.1, 0.3), CONC_, 0, 0.05, 0, q=0.015)
    p.cl(0.09, 0.14, NATA, 0, 0.62, 0, n=12); p.cl(0.12, 0.04, BREU, 0, 0.7, 0, n=14)
    q = Peca(); q.cx((0.09, 0.05, 0.5), OURO3, 0, 0, -0.2, q=0.015); q.cl(0.055, 0.09, OXI, 0, 0.01, -0.44, n=10); q.cl(0.07, 0.07, OURO3, 0, 0, 0, n=12)
    return {"corpo": p, "braco": (q, (0, 0.75, 0))}


def cano_c():
    """Globo que gira: o risco escuro aponta a saída da vez."""
    p = Peca()
    p.cl(0.33, 0.16, TEAL, 0, 0.35, 0, n=24); p.cl(0.29, 0.34, "e9f3f0", 0, 0.36, 0, n=24); p.torno([(0.34, 0, NATA), (0.34, 0.03, NATA)], y=0.43, n=24); p.cx((0.3, 0.1, 0.3), CONC_, 0, 0.05, 0, q=0.015)
    q = Peca(); q.cl(0.27, 0.05, OURO3, 0, 0, 0, n=24); q.cx((0.12, 0.02, 0.27), BREU, 0, 0.03, -0.13); q.cl(0.085, 0.06, BREU, 0, 0.04, 0, n=16); q.cl(0.04, 0.03, "ffe08a", 0, 0.04, -0.2, n=12, mat=LUZ)
    return {"corpo": p, "disco": (q, (0, 0.55, 0))}


def marcos():
    p = Peca(); marco(p, 0, 0, "ffe08a", True)
    return {"corpo": p}


def marco2():
    p = Peca(); marco(p, 0, 0, "7d8a8c")
    return {"corpo": p}


# ================================================================== T1. O que sai desta máquina. Origem no chão, ao lado da saída
def mostra_a():
    """Vitrine iluminada em um poste."""
    p = Peca()
    p.cl(0.2, 0.08, CONC_, 0, 0.04, 0, n=12); p.cl(0.05, 1.3, ACO, 0, 0.7, 0, n=8)
    p.cx((0.84, 0.1, 0.84), MAD2, 0, 1.38, 0, q=0.02); p.cx((0.78, 0.03, 0.78), "ffe08a", 0, 1.44, 0, mat=LUZ)
    for x in (0.38, -0.38):
        for z in (0.38, -0.38):
            p.cx((0.045, 0.94, 0.045), OURO3, x, 1.9, z)
    p.cx((0.84, 0.05, 0.84), OURO3, 0, 2.36, 0, q=0.015); p.cl(0.62, 0.22, OXI, 0, 2.49, 0, (0, 45, 0), rt=0.12, n=4); p.bola(0.05, OURO3, 0, 2.62, 0)
    return {"corpo": p}


def mostra_b():
    """Placa de armazém pendurada: o desenho em relevo, dos dois lados."""
    p = Peca()
    p.cl(0.06, 2.75, MAD2, -0.62, 1.37, 0, n=8); p.cl(0.2, 0.08, CONC_, -0.62, 0.04, 0, n=12); p.cano((-0.68, 2.6, 0), (0.62, 2.6, 0), 0.035, ACO, METAL, 8); p.cano((-0.62, 2.2, 0), (-0.25, 2.58, 0), 0.025, ACO, METAL, 6)
    for x in (-0.28, 0.42):
        p.cano((x, 2.6, 0), (x, 2.42, 0), 0.012, ACO, METAL, 5)
    p.cl(0.6, 0.09, OURO3, 0.07, 1.86, 0, (90, 0, 0), n=28); p.cl(0.53, 0.1, "1f5a55", 0.07, 1.86, 0, (90, 0, 0), n=28)
    return {"corpo": p}


def mostra_c():
    """Pedestal para o produto gigante, em cima da máquina."""
    p = Peca()
    p.cl(0.5, 0.08, BREU, 0, 0.04, 0, n=24); p.torno([(0.51, 0, OURO3), (0.51, 0.03, OURO3)], y=0.05, n=24); p.cl(0.4, 0.02, "ffe08a", 0, 0.09, 0, n=24, mat=LUZ)
    return {"corpo": p}


def whey_com(s):
    global WHEY_
    antes, WHEY_ = WHEY_, s
    p = pote_a("whey")
    WHEY_ = antes
    return p


def disco(k, r=0.2, lados=1):
    """O símbolo do produto em um disco esmaltado. Um lado olha para +z."""
    p = Peca()
    p.cl(r * 1.13, 0.03, OURO3, 0, 0, 0, (90, 0, 0), n=24)
    if k == "nobre":
        p.cl(r * 1.0, 0.036, "20242b", 0, 0, 0, (90, 0, 0), n=24)
    selo(p, k, 0, 0.02, r, lados, disco=k != "nobre")
    return {"corpo": p}


ITENS = {"t8_a_whey_" + s: (lambda s=s: whey_com(s)) for s in ("medidor", "garrafa")}
for k in P:
    ITENS["t1_disco_" + k] = lambda k=k: disco(k)
    ITENS["t1_bandeira_" + k] = lambda k=k: disco(k, 0.23, 2)
for e, f in (("a", pote_a), ("b", pote_b), ("c", pote_c)):
    for k in P:
        ITENS["t8_%s_%s" % (e, k)] = lambda f=f, k=k: f(k)
for e, f in (("a", dep_a), ("b", dep_b), ("c", dep_c)):
    for n in range(1, 6):
        ITENS["t6_%s_%d" % (e, n)] = lambda f=f, n=n: f(n)
ITENS.update({"t7_a_esteira": junta_a, "t7_b_esteira": junta_b, "t7_c_esteira": junta_c, "t7_a_cano": cano_a, "t7_b_cano": cano_b, "t7_c_cano": cano_c, "t7_marco": marcos, "t7_marco_2": marco2, "t1_a": mostra_a, "t1_b": mostra_b, "t1_c": mostra_c})
# O que o Pedro escolheu em 31/12/2026: vai direto para o lugar em que o jogo usa.
WHEY_ = "medidor"
def sem_luz(f):
    """No jogo a luz da junção é feita em linhas.gd: ela depende das linhas que chegam e saem."""
    d = f(); d.pop("luz"); return d
for k in P:
    ITENS["../mao/pote_" + k] = lambda k=k: pote_a(k)
for n in range(1, 6):
    ITENS["../fabrica/deposito_ovos_%d" % n] = lambda n=n: dep_b(n)
ITENS["../linhas/esteira_mesa"] = lambda: sem_luz(junta_a)
ITENS["../linhas/cano_juncao"] = lambda: sem_luz(cano_a)
ITENS["t8_a_whey_vaca"] = lambda: whey_com("vaca")
if __name__ == "__main__":
    pedidos = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    for i, (nome, f) in enumerate(ITENS.items()):
        if not pedidos or any(nome.startswith(q) for q in pedidos):
            rnd.seed(7 + i)
            grava(nome, f())
