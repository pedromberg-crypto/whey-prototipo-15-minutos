"""Lote 7: depósito de ovos, 5 níveis. A base é a mesma do organizador; em cima fica o lugar de guardar, com 4 andares.
Uso: blender -b --factory-startup -t 4 -P producao/3d/blender/lote7.py -- [nome ou família ...]"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.dont_write_bytecode = True
from maq import *
from lote4 import LADO_X, OVO_CORES

# a estante fica um pouco para -x, para não encostar na lâmpada, que ocupa o canto de +x e -z
XC, X, Z = -0.1, 0.72, 0.8
FUNDO, CHAPA = "3a2c22", "2f3f42"      # escuro por trás dos ovos: vazio e cheio se distinguem de longe


def ovo(p, x, y, z, e=1.5, i=0, meio=False):
    """Ovo leve, sem a face de baixo: 25 triângulos, ou 15 quando a parte de baixo fica enterrada (meio)."""
    perfil = ((0.03, 0), (0.046, 0.04), (0.032, 0.083))[meio:]
    a = [[p.b.verts.new((x + math.cos(t) * r * e, y + h * e, z + math.sin(t) * r * e)) for t in (k / 5 * math.tau + i for k in range(5))] for r, h in perfil]
    c, topo = cor_de(OVO_CORES[i % 4], 0.03), p.b.verts.new((x, y + 0.108 * e, z))
    for b, d in zip(a, a[1:]):
        for k in range(5):
            p.face((b[k], d[k], d[(k + 1) % 5], b[(k + 1) % 5]), c)
    for k in range(5):
        p.face((a[-1][k], topo, a[-1][(k + 1) % 5]), c)


def fila(p, a, b, n, y, e=1.5, i=0, meio=False):
    """n ovos em linha, de a até b, dados em (x, z). y é a altura, ou a conta da altura por z."""
    for k in range(n):
        t = k / max(1, n - 1)
        z = a[1] + (b[1] - a[1]) * t
        ovo(p, a[0] + (b[0] - a[0]) * t, y(z) if callable(y) else y, z, e, i + k, meio)


def base_(n):
    p = Peca()
    y = paredes(p, n, chao(p, n, 2, 2), 1.02, OURO2, OXI)
    for s in (1, -1):
        boca(p, n, s, lambda p, x, y, z: [ovo(p, x + d, y, z - 0.02, 1.3, i) for i, d in enumerate((-0.18, 0.0, 0.18))])
    return p, y


def nivel_1(p, y):
    """Estante de tábua torta, telhadinho e cestos de palha."""
    ovos, passo = [], 0.385
    for x in (XC - X, XC + X):
        for z in (Z, -Z):
            p.cx((0.1, 1.56, 0.1), MAD2, x, y + 0.78, z, (rr(-1, 1), 0, rr(-1, 1)))
    p.cx((0.04, 1.5, 1.5), FUNDO, XC, y + 0.76, 0); p.cx((1.36, 1.5, 0.04), FUNDO, XC, y + 0.76, 0)
    for k in range(4):
        h = y + k * passo
        if k:
            for z in (-0.41, 0.41):
                p.cx((1.56, 0.04, 0.76), (MAD, MAD3)[(k + (z > 0)) % 2], XC, h - 0.02, z, (0, 0, rr(-0.5, 0.5)))
        q = Peca()
        for j, (sx, sz) in enumerate(((1, -1), (-1, -1), (1, 1), (-1, 1))):
            x, z = XC + sx * 0.37, sz * 0.42
            p.torno([(0.23, 0, PALHA), (0.32, 0.12, PALHA2), (0.29, 0.14, FUNDO), (0.2, 0.05, FUNDO)], x, h, z, n=8, trama=PALHA2 if j % 2 else None)
            q.cl(0.28, 0.06, CAL2, x, h + 0.125, z, rt=0.1, n=6)
            fora = math.atan2(sz, sx)
            for i in range((5, 4, 4, 3)[j]):      # os ovos ficam do lado de fora, onde dá para ver
                a = fora + (i - ((5, 4, 4, 3)[j] - 1) / 2) * 0.82
                ovo(q, x + math.cos(a) * 0.205, h + 0.065, z + math.sin(a) * 0.205, 1.55, i + j, True)
            ovo(q, x + sx * 0.04, h + 0.1, z + sz * 0.04, 1.55, j, True)
        ovos.append(q)
    t = y + 1.56
    for s in (1, -1):      # telhadinho de duas águas
        for i in range(4):
            p.cx((0.385, 0.035, 1.0), (MAD, MAD3, FERR, MAD)[i] if s < 0 else (MAD3, MAD, MAD, MAD3)[i], XC - 0.585 + i * 0.39, t + 0.085, s * 0.45, (s * 9, 0, 0), v=0.05)
    p.cx((1.6, 0.06, 0.12), MAD2, XC, t + 0.165, 0)
    return ovos


def nivel_2(p, y):
    """Armário pintado, com tela de galinheiro e gavetas inclinadas para a frente."""
    ovos, passo, alt = [], 0.38, 1.56
    p.cx((0.06, alt, 2 * Z), OURO2, XC - X, y + alt / 2, 0); p.cx((2 * X, alt, 0.06), OURO2, XC, y + alt / 2, Z)
    p.cx((0.02, alt - 0.1, 2 * Z - 0.1), FUNDO, XC - X + 0.045, y + alt / 2, 0); p.cx((2 * X - 0.1, alt - 0.1, 0.02), FUNDO, XC, y + alt / 2, Z - 0.045)
    for i in range(3):
        p.cx((0.02, alt, 0.03), "b8954a", XC - X - 0.035, y + alt / 2, -0.4 + i * 0.4); p.cx((0.03, alt, 0.02), "b8954a", XC - 0.36 + i * 0.36, y + alt / 2, Z + 0.035)
    for x in (XC - X, XC + X):
        for z in (Z, -Z):
            p.cx((0.11, alt + 0.02, 0.11), CAL, x, y + alt / 2, z)
    g = 5
    k_ = math.tan(math.radians(g))
    for k in range(4):
        h = y + 0.12 + k * passo
        alto = lambda z, h=h: h + z * k_
        p.cx((1.32, 0.03, 1.46), MAD, XC, h, 0, (-g, 0, 0))
        p.cx((1.36, 0.09, 0.04), OXI, XC, alto(-0.75) + 0.02, -0.75); p.cx((0.04, 0.07, 1.46), OXI, XC + 0.67, h + 0.015, 0, (-g, 0, 0))
        q = Peca()
        q.cx((1.14, 0.1, 1.1), CAL2, XC - 0.05, h + 0.06, 0.12, (-g, 0, 0))
        topo = lambda z, f=alto: f(z) + 0.015
        fila(q, (XC - 0.57, -0.64), (XC + 0.57, -0.64), 8, topo, 1.6, k)
        fila(q, (XC - 0.49, -0.49), (XC + 0.45, -0.49), 6, lambda z, f=topo: f(z) + 0.05, 1.6, k + 1, True)
        fila(q, (XC + 0.58, -0.46), (XC + 0.58, 0.64), 7, topo, 1.6, k + 2)
        ovos.append(q)
    def tela(ponto, w):      # losangos de arame
        m, H = 6, alt - 0.1
        for s in (1, -1):
            for i in range(-4, m):
                a, b = i * w / m, i * w / m + H * 0.62
                t0, t1 = max(0, -a / (b - a)), min(1, (w - a) / (b - a))
                if t1 - t0 < 0.1:
                    continue
                f = lambda t: (a + (b - a) * t) if s > 0 else w - (a + (b - a) * t)
                A, B = ponto(f(t0), t0 * H), ponto(f(t1), t1 * H)
                p.cano(A, B, 0.006, GALV, n=3)
    tela(lambda u, v: (XC - X + 0.05 + u, y + 0.05 + v, -Z - 0.02), 2 * X - 0.1)
    tela(lambda u, v: (XC + X + 0.02, y + 0.05 + v, -Z + 0.05 + u), 2 * Z - 0.1)
    p.cx((2 * X + 0.06, 0.06, 0.08), CAL, XC, y + 0.03, -Z); p.cx((0.08, 0.06, 2 * Z), CAL, XC + X, y + 0.03, 0)
    p.cx((0.05, alt, 0.05), CAL, XC, y + alt / 2, -Z - 0.01)
    p.cx((2 * X + 0.14, 0.1, 2 * Z + 0.2), OXI, XC, y + alt + 0.04, 0); p.cx((2 * X - 0.1, 0.06, 2 * Z - 0.1), CAL, XC, y + alt + 0.11, 0)
    for s in (-1, 1):
        p.cx((0.04, 0.16, 0.05), MAD2, XC + s * 0.07, y + 0.8, -Z - 0.04)
    return ovos


def nivel_3(p, y):
    """Estante de aço com bandejas, aberta na frente e no lado do letreiro."""
    ovos, passo, alt = [], 0.4, 1.62
    for x in (XC - X, XC + X):
        for z in (Z, -Z):
            p.cx((0.07, alt, 0.07), ACO, x, y + alt / 2, z); p.cx((0.12, 0.03, 0.12), OURO, x, y + 0.02, z)
    p.cx((0.03, alt, 2 * Z), CHAPA, XC - X, y + alt / 2, 0); p.cx((2 * X, alt, 0.03), CHAPA, XC, y + alt / 2, Z)      # costas escuras
    for a, b in (((0.04, -Z), (alt - 0.05, Z)), ((0.04, Z), (alt - 0.05, -Z))):      # travessas em X por fora
        p.cano((XC - X - 0.03, y + a[0], a[1]), (XC - X - 0.03, y + b[0], b[1]), 0.018, GALV, n=4)
        p.cano((XC + a[1] * 0.88, y + a[0], Z + 0.03), (XC + b[1] * 0.88, y + b[0], Z + 0.03), 0.018, GALV, n=4)
    for k in range(4):
        h = y + 0.06 + k * passo
        p.cx((1.4, 0.03, 1.56), ACO, XC, h, 0)
        for s in (1, -1):
            p.cx((1.44, 0.085, 0.03), OURO if s < 0 else ACO, XC, h + 0.02, s * 0.79); p.cx((0.03, 0.085, 1.56), ACO if s < 0 else OURO, XC + s * 0.71, h + 0.02, 0)
        q = Peca()
        q.cx((1.12, 0.13, 1.2), CAL2, XC - 0.06, h + 0.09, 0)
        fila(q, (XC - 0.6, -0.69), (XC + 0.6, -0.69), 8, h + 0.015, 1.65, k)
        fila(q, (XC - 0.5, -0.5), (XC + 0.42, -0.5), 6, h + 0.13, 1.6, k + 1, True)
        fila(q, (XC + 0.61, -0.52), (XC + 0.61, 0.52), 7, h + 0.015, 1.65, k + 2)
        ovos.append(q)
    p.cx((1.5, 0.05, 1.66), ACO, XC, y + alt + 0.02, 0); p.cx((1.42, 0.05, 1.58), GALV, XC, y + alt + 0.06, 0, mat=METAL)
    return ovos


def nivel_4(p, y):
    """Câmara fria: painel isolado, portas de vidro e a máquina de frio em cima."""
    ovos, passo, alt, frio = [], 0.38, 1.62, "24414f"
    p.cx((0.1, alt, 2 * Z), OURO2, XC - X, y + alt / 2, 0, q=0.02); p.cx((2 * X + 0.1, alt, 0.1), OURO2, XC, y + alt / 2, Z, q=0.02)
    p.cx((0.02, alt - 0.06, 2 * Z - 0.1), frio, XC - X + 0.06, y + alt / 2, 0); p.cx((2 * X - 0.1, alt - 0.06, 0.02), frio, XC, y + alt / 2, Z - 0.06)
    p.cx((2 * X, 0.05, 2 * Z), INOX, XC, y + 0.025, 0, mat=METAL)
    for k in range(4):
        h = y + 0.07 + k * passo
        p.cx((1.3, 0.025, 1.42), INOX, XC, h, -0.02, mat=METAL)
        q = Peca()
        q.cx((1.1, 0.12, 1.16), CAL2, XC - 0.05, h + 0.075, 0.06)
        fila(q, (XC - 0.57, -0.65), (XC + 0.57, -0.65), 8, h + 0.01, 1.6, k)
        fila(q, (XC - 0.49, -0.48), (XC + 0.42, -0.48), 6, h + 0.12, 1.55, k + 1, True)
        fila(q, (XC + 0.58, -0.48), (XC + 0.58, 0.62), 7, h + 0.01, 1.6, k + 2)
        ovos.append(q)
    # portas: moldura de inox e o brilho do vidro em duas riscas
    def porta(ponto, tam, w, meio):
        for u in (meio - w / 2 + 0.03, meio + w / 2 - 0.03):
            p.cx(tam(0.05, alt - 0.04), INOX, *ponto(u, alt / 2), mat=METAL)
        for v in (0.04, alt - 0.04):
            p.cx(tam(w, 0.07), INOX, *ponto(meio, v), mat=METAL)
    frente = lambda u, v, d=0: (XC + u, y + v, -Z - d)
    lado = lambda u, v, d=0: (XC + X + d, y + v, u)
    for m in (-X / 2, X / 2):
        porta(frente, lambda a, b: (a, b, 0.06), X - 0.01, m)
        p.cx((0.035, 0.5, 0.05), OXI, *frente(m * 0.17, 0.82, 0.05))
        p.cano(frente(m - 0.2, 0.95, -0.01), frente(m + 0.16, 1.5, -0.01), 0.012, "dff0f2", n=3); p.cano(frente(m - 0.12, 0.85, -0.01), frente(m + 0.24, 1.4, -0.01), 0.006, "dff0f2", n=3)
    for m in (-Z / 2, Z / 2):
        porta(lado, lambda a, b: (0.06, b, a), Z - 0.01, m)
        p.cx((0.05, 0.5, 0.035), OXI, *lado(m * 0.17, 0.82, 0.05))
        p.cano(lado(m + 0.2, 0.95, -0.01), lado(m - 0.16, 1.5, -0.01), 0.012, "dff0f2", n=3); p.cano(lado(m + 0.12, 0.85, -0.01), lado(m - 0.24, 1.4, -0.01), 0.006, "dff0f2", n=3)
    p.cx((1.2, 0.03, 0.08), "ffe08a", XC, y + alt - 0.02, -0.66, mat=LUZ)
    t = y + alt
    p.cx((2 * X + 0.12, 0.12, 2 * Z + 0.12), OXI, XC, t + 0.05, 0, q=0.02)
    p.cx((0.95, 0.36, 0.7), GALV, XC - 0.1, 3.4 - 0.18, 0.2, q=0.03, mat=METAL)      # máquina de frio
    p.cl(0.15, 0.03, ACO, XC - 0.32, 3.22, -0.155, (90, 0, 0), n=12)
    for g in (0, 90):
        p.cx((0.24, 0.05, 0.02), CLARO, XC - 0.32, 3.22, -0.175, (0, 0, g + 20))
    for i in range(4):
        p.cx((0.36, 0.025, 0.02), ACO, XC + 0.12, 3.11 + i * 0.07, -0.155)
    curva(p, [(XC + 0.3, 3.2, 0.3), (XC + 0.55, 3.2, 0.3), (XC + 0.55, t + 0.08, 0.3)], 0.035, "4aa3cf", FOSCO, 5)
    return ovos


def nivel_5(p, y):
    """Torre automática: bandejas empilhadas à vista e o elevador parado no canto da frente."""
    ovos, passo, alt = [], 0.545, 2.24
    xe = XC - X + 0.19      # coluna do elevador
    p.cx((0.08, alt, 2 * Z), BRANCO, XC - X, y + alt / 2, 0); p.cx((2 * X + 0.08, alt, 0.08), BRANCO, XC, y + alt / 2, Z)
    p.cx((0.02, alt, 2 * Z - 0.08), "24414f", XC - X + 0.05, y + alt / 2, 0); p.cx((2 * X - 0.08, alt, 0.02), "24414f", XC, y + alt / 2, Z - 0.05)
    p.cx((0.05, alt, 1.1), "24414f", xe + 0.2, y + alt / 2, 0.2)
    for x, z in ((XC + X, -Z), (XC + X, Z), (xe + 0.2, -Z)):
        p.cx((0.09, alt, 0.09), INOX, x, y + alt / 2, z, mat=METAL)
    x0, x1 = xe + 0.32, XC + X - 0.13
    xm, w = (xe + 0.24 + XC + X) / 2, XC + X - xe - 0.24
    for k in range(4):
        q = Peca()
        for j in range(2):
            h = y + 0.04 + k * passo + j * 0.265
            p.cx((w, 0.03, 1.5), INOX, xm, h, 0, mat=METAL); p.cx((w, 0.05, 0.03), OURO, xm, h + 0.01, -0.76); p.cx((0.03, 0.05, 1.5), OURO, XC + X - 0.02, h + 0.01, 0)
            q.cx((w - 0.22, 0.12, 1.2), CAL2, xm - 0.05, h + 0.07, 0.06)
            fila(q, (x0, -0.66), (x1, -0.66), 5, h + 0.01, 1.7, k + j); fila(q, (x1, -0.49), (x1, 0.64), 6, h + 0.01, 1.7, k + j + 1)
        ovos.append(q)
    for s in (-0.13, 0.13):      # elevador: trilhos, corrente e o prato
        p.cx((0.04, alt, 0.05), ACO, xe + s, y + alt / 2, -0.62)
    p.cx((0.03, alt, 0.03), OURO, xe, y + alt / 2, -0.6)
    for h in (0.55, 1.3, 1.95):
        p.cx((0.34, 0.03, 0.3), INOX, xe, y + h, -0.72, mat=METAL); p.cx((0.34, 0.07, 0.03), OXI, xe, y + h + 0.02, -0.87)
    t = y + alt
    p.cx((2 * X + 0.14, 0.24, 2 * Z + 0.14), BRANCO, XC, t + 0.1, 0, q=0.05); p.cx((2 * X + 0.16, 0.07, 2 * Z + 0.16), OURO2, XC, t + 0.08, 0, q=0.02)
    p.cx((w - 0.1, 0.03, 0.1), "ffe08a", xm, t - 0.03, -0.68, mat=LUZ)
    p.cx((0.42, 3.9 - t - 0.2, 0.5), BRANCO, xe + 0.04, (3.9 + t + 0.2) / 2, -0.4, q=0.03); p.cx((0.44, 0.06, 0.52), OXI, xe + 0.04, t + 0.28, -0.4)
    return ovos


def deposito_ovos(n):
    p, y = base_(n)
    ovos = (nivel_1, nivel_2, nivel_3, nivel_4, nivel_5)[n - 1](p, y)
    return {"corpo": p, **{"ovos_%d" % (i + 1): q for i, q in enumerate(ovos)}, "letreiro": letreiro(p, n, "OVOS", LADO_X[n - 1], 0.76, 0, 1.25, 0.32), "lampada": lampada(p, n)}


ITENS = {}      # o depósito do jogo agora sai de terceira.py (T6, vitrine). O daqui não grava mais por cima
if __name__ == "__main__":
    roda_tudo(ITENS)
