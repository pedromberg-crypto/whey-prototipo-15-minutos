"""Pente fino 1, item V2: três ideias de caixa de potes e três de cesta de ovos, com 4 níveis cada, e o carrinho de leite de 60 L.
Grava em modelos/fazenda/opcoes e escreve prototipo/opcoes_mao/lugares.json, com o lugar de cada pote e de cada ovo.
Uso: blender -b --factory-startup -t 4 -P producao/3d/blender/mao.py -- [nome ...]"""
import json, os, shutil, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.dont_write_bytecode = True
import base
from base import *
from lote1 import tampa
from lote2 import cesta, ovo

base.SAIDA = os.path.normpath(os.path.join(AQUI, "../../../modelos/fazenda/opcoes"))
LUGARES = os.path.normpath(os.path.join(AQUI, "../../../prototipo/opcoes_mao/lugares.json"))
CLARA, ARAME, PANO, PAPEL = "9a6b42", "c3ccd0", "e9dcc0", "b9b2a2"
L = {}


def lugares(nome, pts, esc=1.0, giro=(0, 0, 0)):
    L[nome] = {"lugares": [[round(c, 3) for c in p] for p in pts], "escala": esc, "giro": giro}


def grade(nx, nz, px, pz, y, x0=0, z0=0):
    return [(x0 + (i - (nx - 1) / 2) * px, y, z0 + (k - (nz - 1) / 2) * pz) for k in range(nz) for i in range(nx)]


def monte(n, passo, sx, sz, y, x0=0, z0=0, alto=0.0):
    """n lugares juntos dentro de uma cesta oval, do meio para fora. alto = quanto o meio sobe."""
    q = [((i + (k % 2) / 2) * passo, k * passo * 0.88) for i in range(-9, 10) for k in range(-9, 10)]
    d = lambda p: math.hypot(p[0] / sx, p[1] / sz)
    q = sorted(q, key=lambda p: (round(d(p), 3), p))[:n]
    m = d(q[-1])
    return [(x0 + x, y + alto * (1 - (d((x, z)) / m) ** 2), z0 + z) for x, z in q]


def engradado(p, w, d, h, x=0, y=0, z=0, n=2, cor=MAD, cor2=CLARA, alca=True):
    """Caixa de ripas com w x d por fora."""
    k = max(3, round(d / 0.12))
    for i in range(k):
        p.cx((w - 0.03, 0.016, d / k - 0.012), cor, x, y + 0.03, z - d / 2 + d / k * (i + 0.5), v=0.08)
    vao = h / n
    for s in (1, -1):
        for i in range(n):
            a, c = y + 0.03 + vao * (i + 0.5) - 0.01, cor2 if i == n - 1 else cor
            p.cx((w, vao * 0.76, 0.018), c, x, a, z + s * (d / 2 - 0.009), v=0.06)
            p.cx((0.018, vao * 0.76, d - 0.036), c, x + s * (w / 2 - 0.009), a, z, v=0.06)
        for t in (1, -1):
            p.cx((0.034, h + 0.02, 0.034), MAD2, x + s * (w / 2 - 0.036), y + h / 2 + 0.01, z + t * (d / 2 - 0.036))
        if alca:
            p.tubo([(x + s * (w / 2 + a), y + h * b, z + c) for a, b, c in ((0.0, 0.85, -0.08), (0.022, 0.62, -0.04), (0.022, 0.62, 0.04), (0.0, 0.85, 0.08))], 0.01, CREME, n=4)


def roda(R, larg=0.05, raios=3, cubo=OXI):
    """Roda de madeira com aro de ferro, no eixo x."""
    r = Peca()
    w = larg / 2
    r.torno([(R, -w, CINZA2), (R, w, CINZA2), (R * 0.9, w, MAD), (R * 0.78, w * 0.8, MAD), (R * 0.78, -w * 0.8, MAD), (R * 0.9, -w, CINZA2)], r=(0, 0, 90), n=14, fecha=True)
    for i in range(raios):
        r.cx((larg * 0.6, R * 1.6, R * 0.15), MAD, 0, 0, 0, (i * 180 / raios + 10, 0, 0), v=0.06)
    r.cl(R * 0.2, larg * 2, cubo, 0, 0, 0, (0, 0, 90), n=8)
    return r


def rodinha(p, x, y, z, R=0.07):
    p.cl(R, 0.04, PRETO, x, y, z, (0, 0, 90), n=10)
    p.cl(R * 0.45, 0.05, CINZA, x, y, z, (0, 0, 90), n=6, mat=METAL)


def cabos(p, x, y0, z0, y1=0.86, z1=1.1, cor=MAD2):
    for s in (1, -1):
        p.cano((s * x, y0, z0), (s * (x + 0.01), y1, z1), 0.022, cor, n=6)
        p.cano((s * (x + 0.01), y1 - 0.01, z1 - 0.05), (s * (x + 0.013), y1 + 0.02, z1 + 0.1), 0.03, COURO, n=6)


# ================================================================== POTES
# A. Marcenaria: caixote, caixa de ferramenta, torre e carrinho de carga
def potes_a1():
    p = Peca()
    engradado(p, 0.74, 0.5, 0.13)
    lugares("potes_a1", grade(3, 2, 0.21, 0.21, 0.2), 0.75)
    return {"corpo": p}


def potes_a2():
    p = Peca()
    engradado(p, 0.8, 0.6, 0.13, alca=False)
    for s in (1, -1):      # as pontas sobem em triângulo e seguram o cabo
        p.prisma([(-0.26, 0.05), (0.26, 0.05), (0.26, 0.17), (0.05, 0.47), (-0.05, 0.47), (-0.26, 0.17)], 0.024, FERR, s * 0.405, 0, 0, (0, 90, 0))
    p.cano((-0.44, 0.425, 0), (0.44, 0.425, 0), 0.02, MAD2, n=8)
    p.cano((-0.13, 0.425, 0), (0.13, 0.425, 0), 0.027, CREME, n=8)
    lugares("potes_a2", grade(4, 3, 0.182, 0.182, 0.15), 0.5)
    return {"corpo": p}


def potes_a3():
    p, pts = Peca(), []
    for i in range(2):
        engradado(p, 0.8, 0.6, 0.12, y=i * 0.3, alca=i == 1)
        pts += grade(4, 3, 0.182, 0.182, i * 0.3 + 0.145)
    for s in (1, -1):
        for t in (1, -1):      # quatro colunas até em cima, com ponta de ferro
            p.cx((0.045, 0.56, 0.045), OXI, s * 0.405, 0.29, t * 0.3)
            p.cx((0.058, 0.04, 0.058), ACO, s * 0.405, 0.565, t * 0.3)
        p.cano((s * 0.405, 0.53, -0.3), (s * 0.405, 0.53, 0.3), 0.017, MAD2, n=6)
    lugares("potes_a3", pts, 0.5)
    return {"corpo": p}


def potes_a4():
    p, pts = Peca(), []
    for i in range(4):
        engradado(p, 0.8, 0.6, 0.11, y=0.03 + i * 0.245, z=-0.34, alca=False, cor=(MAD, "7d5534")[i % 2])
        pts += grade(4, 3, 0.182, 0.182, 0.03 + i * 0.245 + 0.145, z0=-0.34)
    for s in (1, -1):      # os dois ferros de trás e a pá da frente
        p.tubo([(s * 0.24, 0.0, 0), (s * 0.24, 0.98, 0), (s * 0.24, 1.1, 0.06), (s * 0.24, 1.15, 0.17)], 0.022, OXI, n=6)
        p.cano((s * 0.24, 1.14, 0.13), (s * 0.24, 1.165, 0.27), 0.03, COURO, n=6)
    for y in (0.12, 0.45, 0.8):
        p.cx((0.5, 0.05, 0.02), OXI, 0, y, 0)
    p.cx((0.72, 0.02, 0.62), ACO, 0, 0.0, -0.33)
    p.cano((-0.36, 0.0, 0.1), (0.36, 0.0, 0.1), 0.02, ACO, n=6)
    g = 16      # deitado para trás, com o peso nas rodas
    m = onde((0, 0.17, 0), (g, 0, 0)) @ Matrix.Translation((0, 0.02, -0.1))
    p.b.transform(m)
    r = Peca()
    for s in (1, -1):
        r.torno([(0.17, -0.035, PRETO), (0.17, 0.035, PRETO), (0.1, 0.035, OURO), (0.02, 0.045, OURO)], s * 0.4, 0, 0, (0, 0, 90), n=14)
        r.cl(0.1, 0.075, OURO, s * 0.4, 0, 0, (0, 0, 90), n=10)
    lugares("potes_a4", [tuple(m @ Vector(q)) for q in pts], 0.5, (g, 0, 0))
    return {"corpo": p, "roda": (r, (0, 0.17, 0))}


# B. Vendedor de rua: sacola, tabuleiro no pescoço, canga no ombro e banca de rodas
def potes_b1():
    p = Peca()
    t = [(0.27, 0.0, OXI), (0.3, 0.05, PANO), (0.32, 0.17, OXI), (0.325, 0.2, PANO), (0.335, 0.27, PANO), (0.32, 0.27, CREME), (0.3, 0.12, CREME)]
    p.torno(t, n=12, sx=1.28, sz=0.92)
    for s in (1, -1):
        p.tubo([(math.cos(a) * 0.16, 0.24 + math.sin(a) * 0.25, s * (0.29 - 0.05 * math.sin(a))) for a in (i / 8 * math.pi for i in range(9))], 0.014, OXI, n=5)
    lugares("potes_b1", grade(3, 2, 0.185, 0.185, 0.23), 0.54)
    return {"corpo": p}


def potes_b2():
    p = Peca()
    p.cx((0.92, 0.025, 0.64), CLARA, 0, 0.03, 0)
    for s in (1, -1):
        p.cx((0.92, 0.075, 0.022), OXI, 0, 0.06, s * 0.32)
        p.cx((0.022, 0.075, 0.64), OXI, s * 0.46, 0.06, 0)
    for i in range(11):      # a saia listrada, em volta da frente
        x = -0.46 + 0.92 / 11 * (i + 0.5)
        p.prisma([(-0.0418, 0), (0.0418, 0), (0.0418, -0.11), (0, -0.15), (-0.0418, -0.11)], 0.012, (OXI, CAL)[i % 2], x, 0.045, -0.338)
    for s in (1, -1):      # as correias que vão para o pescoço
        p.tubo([(s * 0.45, 0.07, -0.26), (s * 0.43, 0.3, 0.1), (s * 0.36, 0.5, 0.45), (s * 0.27, 0.64, 0.82)], 0.009, FERR, n=4)
        p.tubo([(s * 0.45, 0.07, 0.28), (s * 0.42, 0.26, 0.36), (s * 0.36, 0.5, 0.45)], 0.008, FERR, n=4)
    lugares("potes_b2", grade(4, 3, 0.2, 0.19, 0.15), 0.5)
    return {"corpo": p}


def potes_b3():
    p, pts = Peca(), []
    pau = [(x, 0.6 - 0.09 * (x / 0.95) ** 2 + 0.02, 0) for x in (-0.98, -0.8, -0.5, -0.2, 0.2, 0.5, 0.8, 0.98)]
    p.tubo(pau, 0.026, MAD, n=6)
    p.tubo(pau[3:5], 0.037, PANO, n=7)      # o pano do ombro
    for s in (1, -1):
        x = s * 0.72
        engradado(p, 0.6, 0.6, 0.12, x=x, alca=False)
        for a in (1, -1):
            for b in (1, -1):
                p.cano((x + a * 0.28, 0.13, b * 0.28), (x, 0.56, 0), 0.008, CREME, n=4)
        p.bola((0.035, 0.035, 0.035), OXI, x, 0.56, 0)
        pts += grade(3, 4, 0.18, 0.142, 0.13, x0=x)
    lugares("potes_b3", pts, 0.42)
    return {"corpo": p}


def potes_b4():
    p, pts = Peca(), []
    for i in range(3):      # três degraus, o de trás mais baixo
        y, z = 0.62 + 0.13 * (2 - i), -0.3 + i * 0.3
        p.cx((1.2, 0.03, 0.31), CLARA, 0, y, z, v=0.04)
        p.cx((1.2, 0.05, 0.02), OXI, 0, y + 0.035, z + 0.15)
        pts += grade(8, 2, 0.146, 0.142, y + 0.1, z0=z)
    for s in (1, -1):
        p.prisma([(-0.45, 0.3), (0.45, 0.3), (0.45, 0.93), (0.15, 0.93), (0.15, 0.8), (-0.15, 0.8), (-0.15, 0.67), (-0.45, 0.67)], 0.025, VERDE, s * 0.61, 0, 0, (0, 90, 0))
    p.cx((1.2, 0.05, 0.86), MAD2, 0, 0.32, 0)
    for z, s, y in ((-0.45, -1, 0.9), (0.45, 1, 0.64)):      # a saia listrada na frente e atrás
        for i in range(12):
            x = -0.61 + 1.22 / 12 * (i + 0.5)
            p.prisma([(-0.0508, 0), (0.0508, 0), (0.0508, -0.26), (0, -0.32), (-0.0508, -0.26)], 0.014, (OXI, CAL)[i % 2], x, y, z + s * 0.012)
    cabos(p, 0.5, 0.36, 0.3, 0.86, 1.05)
    for s in (1, -1):
        p.cx((0.05, 0.32, 0.05), MAD2, s * 0.5, 0.16, 0.38)
    p.cano((-0.72, 0.3, -0.12), (0.72, 0.3, -0.12), 0.02, ACO, n=6)
    r = Peca()
    for s in (1, -1):
        k = roda(0.3, 0.05, 4, OURO)
        me = bpy.data.meshes.new("t"); k.b.to_mesh(me)
        me.transform(Matrix.Translation((s * 0.69, 0, 0)))
        r.b.from_mesh(me)
    lugares("potes_b4", pts, 0.4)
    return {"corpo": p, "roda": (r, (0, 0.3, -0.12))}


# C. Leiteiro: tudo de arame. Porta-potes, um em cada mão, carrinho de feira e plataforma
def gaiola(p, w, d, h, x=0, y=0, z=0, cor=ARAME, nx=4, nz=3, niveis=2, f=0.008):
    q = [(x - w / 2, z - d / 2), (x + w / 2, z - d / 2), (x + w / 2, z + d / 2), (x - w / 2, z + d / 2)]
    for i in range(niveis + 1):
        a = y + 0.02 + (h - 0.02) * i / niveis
        p.tubo([(a1, a, b1) for a1, b1 in q], f * (1.5 if i == niveis else 1.0), cor, METAL, n=4, fecha=True)
    for i in range(nx + 1):
        a = x - w / 2 + w * i / nx
        for s in (1, -1):
            p.cano((a, y + 0.02, z + s * d / 2), (a, y + h, z + s * d / 2), f, cor, METAL, n=4)
    for i in range(1, nz):
        b = z - d / 2 + d * i / nz
        for s in (1, -1):
            p.cano((x + s * w / 2, y + 0.02, b), (x + s * w / 2, y + h, b), f, cor, METAL, n=4)
    p.cx((w, 0.012, d), CINZA2, x, y + 0.02, z, mat=METAL)


def leiteira(p, x=0):
    gaiola(p, 0.6, 0.4, 0.17, x=x, nx=3, nz=2, f=0.009)
    for s in (1, -1):
        p.cano((x + s * 0.3, 0.17, 0), (x + s * 0.13, 0.46, 0), 0.012, ARAME, METAL, n=5)
    p.cano((x - 0.14, 0.46, 0), (x + 0.14, 0.46, 0), 0.026, OXI, n=8)


def potes_c1():
    p = Peca()
    leiteira(p)
    lugares("potes_c1", grade(3, 2, 0.19, 0.19, 0.15), 0.55)
    return {"corpo": p}


def potes_c2():
    p = Peca()
    leiteira(p, -0.52); leiteira(p, 0.52)
    lugares("potes_c2", grade(3, 2, 0.19, 0.19, 0.15, x0=-0.52) + grade(3, 2, 0.19, 0.19, 0.15, x0=0.52), 0.55)
    return {"corpo": p}


def potes_c3():
    p, pts = Peca(), []
    for i in range(4):
        gaiola(p, 0.58, 0.4, 0.13, y=0.04 + i * 0.235, z=-0.22, nx=3, nz=2, niveis=1)
        pts += grade(3, 2, 0.182, 0.182, 0.04 + i * 0.235 + 0.135, z0=-0.22)
    for s in (1, -1):
        for z in (0.0, -0.43):
            p.cano((s * 0.3, 0, z), (s * 0.3, 0.99 if z else 1.02, z), 0.014, AZUL, METAL, n=5)
    p.tubo([(-0.3, 0.95, 0), (-0.27, 1.08, 0.12), (-0.2, 1.12, 0.2), (0.2, 1.12, 0.2), (0.27, 1.08, 0.12), (0.3, 0.95, 0)], 0.017, AZUL, METAL, n=6)
    p.cano((-0.13, 1.12, 0.2), (0.13, 1.12, 0.2), 0.028, PRETO, n=6)
    g = 12
    m = onde((0, 0.13, 0), (g, 0, 0)) @ Matrix.Translation((0, 0.03, -0.06))
    p.b.transform(m)
    r = Peca()
    for s in (1, -1):
        r.torno([(0.14, -0.025, PRETO), (0.14, 0.025, PRETO), (0.105, 0.025, CLARO), (0.03, 0.035, CLARO)], s * 0.35, 0, 0, (0, 0, 90), n=14)
        r.cl(0.1, 0.055, CLARO, s * 0.35, 0, 0, (0, 0, 90), n=10, mat=METAL)
    p.cano((-0.38, 0.14, 0), (0.38, 0.14, 0), 0.014, ACO, METAL, n=6)
    lugares("potes_c3", [tuple(m @ Vector(q)) for q in pts], 0.5, (g, 0, 0))
    return {"corpo": p, "roda": (r, (0, 0.14, 0))}


def potes_c4():
    p, pts = Peca(), []
    p.cx((0.84, 0.05, 1.3), AZUL, 0, 0.2, -0.1, q=0.012)
    p.cx((0.9, 0.03, 1.36), ACO, 0, 0.17, -0.1, mat=METAL)
    for z in (-0.43, 0.21):
        for i in range(2):
            gaiola(p, 0.76, 0.57, 0.13, y=0.225 + i * 0.25, z=z, niveis=1)
            pts += grade(4, 3, 0.182, 0.182, 0.225 + i * 0.25 + 0.135, z0=z)
        for s in (1, -1):
            for t in (1, -1):
                p.cano((s * 0.38, 0.22, z + t * 0.285), (s * 0.38, 0.62, z + t * 0.285), 0.012, ARAME, METAL, n=4)
    p.tubo([(-0.37, 0.2, 0.53), (-0.37, 0.85, 0.62), (-0.33, 0.95, 0.66), (0.33, 0.95, 0.66), (0.37, 0.85, 0.62), (0.37, 0.2, 0.53)], 0.022, AZUL, METAL, n=6)
    p.cano((-0.2, 0.95, 0.66), (0.2, 0.95, 0.66), 0.032, PRETO, n=6)
    p.tubo([(-0.36, 0.55, 0.578), (0.36, 0.55, 0.578)], 0.014, AZUL, METAL, n=5)
    for s in (1, -1):
        for z in (-0.6, 0.4):
            p.cx((0.02, 0.12, 0.06), CINZA2, s * 0.33, 0.12, z)
            rodinha(p, s * 0.36, 0.085, z, 0.085)
    lugares("potes_c4", pts, 0.5)
    return {"corpo": p}


# ================================================================== OVOS
DEITA = (68, 0, 8)


def cuia(p, r, h, x=0, y=0, z=0, sx=1.0, sz=1.0, n=14):
    """Cesta trançada: fundo mais estreito, beira grossa e cama de palha por dentro."""
    p.torno([(r * 0.72, 0.0, PALHA), (r * 0.8, h * 0.07, PALHA), (r * 0.9, h * 0.33, PALHA), (r * 0.97, h * 0.62, PALHA), (r, h, PALHA), (r * 0.9, h, PALHA), (r * 0.88, h * 0.75, PALHA)], x, y, z, n=n, sx=sx, sz=sz, trama=PALHA2)
    k = n
    p.tubo([(x + math.cos(a) * r * 0.97 * sx, y + h + (i % 2) * 0.006, z + math.sin(a) * r * 0.97 * sz) for i, a in ((i, i / k * math.tau) for i in range(k))], 0.016, PALHA2, n=4, fecha=True, cor2=PALHA)
    p.torno([(r * 0.89, h * 0.62, OURO2), (r * 0.6, h * 0.72, OURO2), (0.02, h * 0.68, OURO2)], x, y, z, n=n, sx=sx, sz=sz)


# A. Palha: cesta, cestão, duas cestas no cabo e carrinho de palha
def ovos_a1():
    q = cesta()
    lugares("ovos_a1", [o[1] for n, o in q.items() if n != "corpo"], 1.0, DEITA)
    return {"corpo": q["corpo"]}


def ovos_a2():
    p = Peca()
    cuia(p, 0.27, 0.19, sx=1.4, sz=0.92, n=16)
    for s in (1, -1):      # duas orelhas nas pontas, sem alça por cima
        p.tubo([(s * (0.36 + 0.09 * math.sin(a)), 0.19 + 0.05 * math.sin(a), math.cos(a) * 0.1) for a in (i / 6 * math.pi for i in range(7))], 0.016, OXI, n=5)
    lugares("ovos_a2", monte(12, 0.118, 1.5, 1.0, 0.175, alto=0.03), 1.0, DEITA)
    return {"corpo": p}


def ovos_a3():
    p, pts = Peca(), []
    for s in (1, -1):
        cuia(p, 0.265, 0.18, x=s * 0.31, n=14)
        pts += monte(12, 0.115, 1, 1, 0.17, x0=s * 0.31, alto=0.035)
        p.cano((s * 0.31, 0.17, -0.25), (s * 0.31, 0.4, 0), 0.013, PALHA, n=5)
        p.cano((s * 0.31, 0.17, 0.25), (s * 0.31, 0.4, 0), 0.013, PALHA, n=5)
    p.cano((-0.42, 0.405, 0), (0.42, 0.405, 0), 0.022, MAD, n=7)      # um cabo só para as duas
    p.cano((-0.11, 0.405, 0), (0.11, 0.405, 0), 0.03, OXI, n=7)
    lugares("ovos_a3", pts, 1.0, DEITA)
    return {"corpo": p}


def ovos_a4():
    p = Peca()
    cuia(p, 0.46, 0.27, y=0.42, z=-0.12, sx=1.0, sz=1.22, n=18)
    for s in (1, -1):
        p.cano((s * 0.13, 0.27, -0.86), (s * 0.34, 0.45, 0.42), 0.026, MAD2, n=6)
        p.cx((0.05, 0.44, 0.05), MAD2, s * 0.3, 0.21, 0.34, (-6, 0, 0))
        p.cx((0.09, 0.03, 0.12), ACO, s * 0.3, 0.015, 0.36)
        p.cx((0.03, 0.22, 0.05), ACO, s * 0.1, 0.3, -0.8)
        p.cano((s * 0.34, 0.45, 0.42), (s * 0.34, 0.85, 1.03), 0.024, MAD2, n=6)
        p.cano((s * 0.34, 0.83, 1.0), (s * 0.345, 0.865, 1.14), 0.031, COURO, n=6)
    for z in (-0.4, 0.15):
        p.cx((0.64, 0.05, 0.07), MAD2, 0, 0.42, z)
    lugares("ovos_a4", monte(48, 0.108, 1.0, 1.22, 0.655, z0=-0.12, alto=0.07), 1.0, DEITA)
    return {"corpo": p, "roda": (roda(0.24, 0.06), (0, 0.24, -0.84))}


# B. Bandeja: cartela, cartela com alça, armário de duas bandejas e estante de rodas
def cartela(p, nx, nz, x=0, y=0, z=0, passo=0.108, cor=PAPEL):
    w, d = nx * passo + 0.03, nz * passo + 0.03
    p.cx((w, 0.03, d), cor, x, y + 0.015, z, q=0.008)
    for i in range(nx + 1):      # os biquinhos entre um ovo e outro
        for k in range(nz + 1):
            p.cl(0.03, 0.045, cor, x + (i - nx / 2) * passo, y + 0.045, z + (k - nz / 2) * passo, rt=0.008, n=4, v=0.05)
    return grade(nx, nz, passo, passo, y + 0.075, x, z)


def ovos_b1():
    p = Peca()
    lugares("ovos_b1", cartela(p, 3, 2))
    return {"corpo": p}


def ovos_b2():
    p = Peca()
    pts = cartela(p, 4, 3, y=0.03)
    p.cx((0.52, 0.025, 0.4), CLARA, 0, 0.015, 0)
    for s in (1, -1):
        p.cx((0.02, 0.09, 0.4), MAD, s * 0.255, 0.045, 0)
        p.cx((0.52, 0.045, 0.02), MAD, 0, 0.03, s * 0.2)
    p.tubo([(math.cos(a) * 0.255, 0.08 + math.sin(a) * 0.29, 0) for a in (i / 10 * math.pi for i in range(11))], 0.015, FERR, n=5)
    lugares("ovos_b2", pts)
    return {"corpo": p}


def ovos_b3():
    p, pts = Peca(), []
    for i in range(2):
        p.cx((0.54, 0.02, 0.4), CLARA, 0, 0.03 + i * 0.2, 0)
        pts += cartela(p, 4, 3, y=0.04 + i * 0.2)
    for s in (1, -1):
        p.prisma([(-0.21, 0), (0.21, 0), (0.21, 0.36), (0.06, 0.52), (-0.06, 0.52), (-0.21, 0.36)], 0.022, VERDE, s * 0.28, 0, 0, (0, 90, 0))
    p.cano((-0.31, 0.475, 0), (0.31, 0.475, 0), 0.02, MAD2, n=7)
    p.cano((-0.1, 0.475, 0), (0.1, 0.475, 0), 0.027, CREME, n=7)
    lugares("ovos_b3", pts)
    return {"corpo": p}


def ovos_b4():
    p, pts = Peca(), []
    for i in range(4):
        y = 0.2 + i * 0.215
        p.cx((0.56, 0.022, 0.42), CLARA, 0, y, -0.1)
        p.cx((0.56, 0.05, 0.018), VERDE, 0, y + 0.01, 0.115)
        p.cx((0.56, 0.05, 0.018), VERDE, 0, y + 0.01, -0.315)
        pts += cartela(p, 4, 3, y=y + 0.011, z=-0.1)
    for s in (1, -1):
        for z in (-0.3, 0.1):
            p.cx((0.035, 0.94, 0.035), VERDE, s * 0.285, 0.59, z)
            p.cx((0.05, 0.03, 0.05), OURO, s * 0.285, 1.07, z)
            rodinha(p, s * 0.285, 0.075, z, 0.075)
        p.cano((s * 0.285, 0.9, 0.1), (s * 0.24, 0.96, 0.33), 0.016, ACO, METAL, n=5)
    p.cano((-0.27, 0.96, 0.33), (0.27, 0.96, 0.33), 0.026, COURO, n=7)
    lugares("ovos_b4", pts)
    return {"corpo": p}


# C. A galinha: chapéu de palha, cesta galinha, casinha de levar e carrinho galinha
def cabeca(p, x, y, z, e, lado, cor=CAL2):
    """Pescoço, cabeça, bico e crista. lado = para onde olha: 'x' para a direita, 'z' para a frente."""
    m = onde((x, y, z), (0, 0 if lado == "x" else 90, 0)) @ Matrix.Scale(e, 4)
    k = Peca()
    k.cano((-0.06, -0.12, 0), (0.0, 0.1, 0), 0.085, cor, n=8, fim=0.06)
    k.bola((0.085, 0.08, 0.07), cor, 0.01, 0.15, 0)
    k.cano((0.07, 0.145, 0), (0.15, 0.13, 0), 0.03, "d98a2e", n=5, fim=0.004)
    for a, b, r in ((-0.04, 0.215, 0.032), (0.005, 0.24, 0.038), (0.05, 0.22, 0.03)):
        k.bola((r, r * 1.15, 0.018), "b23a2a", a, b, 0)
    k.bola((0.02, 0.035, 0.014), "b23a2a", 0.075, 0.09, 0)
    for s in (1, -1):
        k.bola((0.013, 0.013, 0.008), PRETO, 0.045, 0.165, s * 0.062)
    k.b.transform(m)
    me = bpy.data.meshes.new("t"); k.b.to_mesh(me)
    p.b.from_mesh(me)


def rabo(p, x, y, z, e, lado, cor=CAL2):
    m = onde((x, y, z), (0, 0 if lado == "x" else 90, 0)) @ Matrix.Scale(e, 4)
    k = Peca()
    for i, (g, c) in enumerate(((22, cor), (46, CREME), (70, cor))):
        a = math.radians(180 - g)
        k.prisma([(-0.045, 0), (0.045, 0), (0.06, 0.17), (0, 0.24), (-0.06, 0.17)], 0.03, c, 0, 0, (i - 1) * 0.004, (0, 0, math.degrees(a) - 90))
    k.b.transform(m)
    me = bpy.data.meshes.new("t"); k.b.to_mesh(me)
    p.b.from_mesh(me)


def ovos_c1():
    p = Peca()
    p.torno([(0.15, 0.0, PALHA2), (0.2, 0.02, PALHA2), (0.225, 0.08, OXI), (0.23, 0.12, PALHA2), (0.29, 0.135, OURO2), (0.37, 0.175, PALHA), (0.38, 0.185, PALHA2), (0.29, 0.15, OURO2), (0.22, 0.13, PALHA), (0.2, 0.07, PALHA)], n=16, sx=1.05, sz=0.95)
    lugares("ovos_c1", grade(3, 2, 0.108, 0.125, 0.125), 1.0, DEITA)
    return {"corpo": p}


def ovos_c2():
    p = Peca()
    p.torno([(0.15, 0.0, CREME), (0.2, 0.02, CAL2), (0.255, 0.1, CAL2), (0.265, 0.17, CREME), (0.25, 0.2, CREME), (0.235, 0.17, CREME)], n=14, sx=1.28, sz=0.95)
    p.torno([(0.235, 0.13, OURO2), (0.15, 0.145, OURO2), (0.02, 0.14, OURO2)], n=12, sx=1.28, sz=0.95)
    for s in (1, -1):      # as asas
        p.bola((0.15, 0.075, 0.03), CREME, -0.02, 0.12, s * 0.245, (0, 0, 8))
    cabeca(p, 0.36, 0.2, 0, 1.0, "x")
    rabo(p, -0.3, 0.15, 0, 1.0, "x")
    lugares("ovos_c2", monte(12, 0.112, 1.35, 1.0, 0.17, alto=0.03), 1.0, DEITA)
    return {"corpo": p}


def ovos_c3():
    p, pts = Peca(), []
    for i in range(2):
        p.cx((0.6, 0.025, 0.44), MAD, 0, 0.04 + i * 0.23, 0, v=0.05)
        p.cx((0.56, 0.03, 0.4), OURO2, 0, 0.062 + i * 0.23, 0)
        for s in (1, -1):
            p.cx((0.6, 0.05, 0.018), CAL2, 0, 0.075 + i * 0.23, s * 0.22)
        pts += [(x, y + 0.0, z) for x, y, z in grade(4, 3, 0.132, 0.125, 0.115 + i * 0.23)]
    for s in (1, -1):
        p.prisma([(-0.23, 0), (0.23, 0), (0.23, 0.49), (0, 0.68), (-0.23, 0.49)], 0.022, "7fb3a6", s * 0.31, 0, 0, (0, 90, 0))
        p.prisma([(-0.05, 0.47), (0, 0.42), (0.05, 0.47), (0, 0.52)], 0.03, CAL2, s * 0.31, 0.04, 0, (0, 90, 0))
    p.cx((0.74, 0.024, 0.33), OXI, 0, 0.585, -0.135, (-39.5, 0, 0))      # meio telhado: o lado de quem leva fica aberto, para ver os ovos
    p.cx((0.76, 0.03, 0.05), CAL2, 0, 0.695, 0)
    p.tubo([(-0.12, 0.7, 0), (-0.1, 0.77, 0), (0.1, 0.77, 0), (0.12, 0.7, 0)], 0.016, MAD2, n=5)
    lugares("ovos_c3", pts, 1.0, DEITA)
    return {"corpo": p}


def ovos_c4():
    p = Peca()
    p.torno([(0.24, 0.24, CREME), (0.36, 0.3, CAL2), (0.47, 0.45, CAL2), (0.48, 0.6, CREME), (0.455, 0.66, CREME), (0.435, 0.6, CREME)], z=-0.1, n=16, sx=1.0, sz=1.2)
    p.torno([(0.435, 0.56, OURO2), (0.3, 0.58, OURO2), (0.02, 0.57, OURO2)], z=-0.1, n=14, sx=1.0, sz=1.2)
    for s in (1, -1):
        p.bola((0.04, 0.14, 0.27), CREME, s * 0.47, 0.5, -0.05, (6, 0, 0))
        p.cx((0.05, 0.4, 0.05), "d98a2e", s * 0.2, 0.2, 0.26)      # os pés da galinha seguram quando para
        p.cx((0.12, 0.03, 0.16), "d98a2e", s * 0.2, 0.015, 0.24)
        p.cano((s * 0.3, 0.42, 0.36), (s * 0.34, 0.85, 1.0), 0.024, MAD2, n=6)
        p.cano((s * 0.338, 0.83, 0.97), (s * 0.345, 0.865, 1.1), 0.031, COURO, n=6)
    cabeca(p, 0, 0.72, -0.7, 1.45, "z")
    rabo(p, 0, 0.56, 0.44, 1.05, "z")
    p.cano((-0.5, 0.22, -0.2), (0.5, 0.22, -0.2), 0.02, ACO, n=6)
    r = Peca()
    for s in (1, -1):
        k = roda(0.22, 0.05, 3, OURO)
        me = bpy.data.meshes.new("t"); k.b.to_mesh(me)
        me.transform(Matrix.Translation((s * 0.52, 0, 0)))
        r.b.from_mesh(me)
    lugares("ovos_c4", monte(48, 0.108, 1.0, 1.2, 0.6, z0=-0.1, alto=0.07), 1.0, DEITA)
    return {"corpo": p, "roda": (r, (0, 0.22, -0.2))}


# ================================================================== LEITE: 60 L em uma pipa deitada, com 3 tampas de 20 L
def leite_60():
    p = Peca()
    perfil = [(0.08, -0.62, CINZA), (0.25, -0.6, CLARO), (0.295, -0.54, ZINCO), (0.295, -0.34, OXI), (0.302, -0.33, OXI), (0.302, -0.28, ZINCO), (0.295, -0.27, ZINCO), (0.295, 0.27, OXI), (0.302, 0.28, OXI), (0.302, 0.33, ZINCO), (0.295, 0.34, ZINCO), (0.295, 0.54, CLARO), (0.25, 0.6, CINZA), (0.08, 0.62, CINZA)]
    p.torno(perfil, 0, 0.72, -0.12, (90, 0, 0), n=14, mat=METAL)
    for z in (-0.5, 0.26):      # os berços de madeira
        p.prisma([(-0.36, -0.1), (0.36, -0.1), (0.36, 0.14), (0.27, 0.05), (0.14, -0.03), (-0.14, -0.03), (-0.27, 0.05), (-0.36, 0.14)], 0.07, MAD2, 0, 0.5, z)
    for s in (1, -1):
        p.cx((0.06, 0.06, 1.3), MAD, s * 0.3, 0.4, -0.1, v=0.04)
        p.cx((0.05, 0.38, 0.05), MAD2, s * 0.3, 0.19, 0.46)
        p.cx((0.09, 0.03, 0.12), ACO, s * 0.3, 0.015, 0.475)
        p.cano((s * 0.3, 0.42, 0.5), (s * 0.32, 0.86, 1.05), 0.024, MAD2, n=6)
        p.cano((s * 0.319, 0.84, 1.02), (s * 0.325, 0.872, 1.15), 0.031, COURO, n=6)
    p.cano((-0.45, 0.34, -0.2), (0.45, 0.34, -0.2), 0.022, ACO, n=6)
    p.cano((0, 0.55, 0.48), (0, 0.55, 0.58), 0.022, OURO, METAL, n=6)      # a torneira
    p.cano((0, 0.57, 0.565), (0, 0.48, 0.575), 0.017, OURO, METAL, n=6)
    t = {}
    for i, z in enumerate((-0.47, -0.12, 0.23)):
        p.cl(0.115, 0.06, CINZA, 0, 1.015, z, n=10, mat=METAL)
        t["tampa_%d" % i] = (tampa(1.0, 10), (0, 1.06, z))
    r = Peca()
    for s in (1, -1):
        k = roda(0.34, 0.055, 4)
        me = bpy.data.meshes.new("t"); k.b.to_mesh(me)
        me.transform(Matrix.Translation((s * 0.42, 0, 0)))
        r.b.from_mesh(me)
    return {"corpo": p, "roda": (r, (0, 0.34, -0.2)), **t}


def ovo_em_pe():
    return {"corpo": ovo(CAL2)}


def ovo_caipira():
    return {"corpo": ovo("e2bd8e")}


ITENS = {n: f for n, f in list(globals().items()) if callable(f) and (n[:6] in ("potes_",) or n[:5] == "ovos_" or n in ("leite_60", "ovo_em_pe", "ovo_caipira"))}
if __name__ == "__main__":
    pedidos = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    if pedidos and os.path.exists(LUGARES):
        L.update(json.load(open(LUGARES)))
    for i, (nome, f) in enumerate(ITENS.items()):
        if not pedidos or nome in pedidos:
            rnd.seed(7 + i)
            grava(nome, f())
    json.dump(L, open(LUGARES, "w"), indent=None)
    for n, q in L.items():
        print("LUGARES", n, len(q["lugares"]))
    # a escolha do Pedro (31/12/2026): potes A, ovos B e a pipa de 60 L vão para a pasta do jogo
    final = os.path.normpath(os.path.join(AQUI, "../../../modelos/fazenda/inicio"))
    escolha = {**{"potes_%d" % i: "potes_a%d" % i for i in range(1, 5)}, **{"ovos_%d" % i: "ovos_b%d" % i for i in range(1, 5)}, "leite_60": "leite_60", "ovo_em_pe": "ovo_em_pe", "ovo_caipira": "ovo_caipira"}
    for novo, velho in escolha.items():
        shutil.copyfile(os.path.join(base.SAIDA, velho + ".glb"), os.path.join(final, novo + ".glb"))
    mao = {"potes_1": (0, -0.55, -1.1), "potes_2": (0, -0.8, -1.05), "potes_3": (0, -0.98, -1.0), "potes_4": (0, 0, -0.95), "ovos_1": (0.22, -0.42, -0.7), "ovos_2": (0.2, -0.6, -0.8), "ovos_3": (0, -0.85, -0.9), "ovos_4": (0, 0, -1.0), "leite_60": (0, 0, -1.6)}
    json.dump({n: {"onde": mao[n], "preso": "chao" if mao[n][1] == 0 else "camera", **L.get(escolha[n], {})} for n in mao}, open(os.path.join(final, "lugares_mao.json"), "w"), indent=None)
