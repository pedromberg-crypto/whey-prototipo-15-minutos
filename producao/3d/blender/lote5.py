"""Lote 5: lavoura e suas plantas, tanque de peixe, galinheiro 2 a 5, embalagem, matéria-prima, casa da equipe e painel.
Uso: blender -b --factory-startup -t 4 -P producao/3d/blender/lote5.py -- [nome ou família ...]"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.dont_write_bytecode = True
from maq import *
from lote4 import saco, peixe, ovo as ovo_na_peca, OVO_CORES

TERRA, TERRA2, TERRA3 = "7a4a30", "8c5638", "653c27"
FILEIRAS = (-1.9, -1.1, -0.3, 0.5, 1.3)      # x das 5 fileiras; as plantas usam as mesmas
VIDRO, FOLHA, FOLHA2, AGUA = "bcd6dc", "7f9a3e", "98ad4a", "4f93a0"


# ------------------------------------------------------------------ lavoura, 5 x 5 m

def roda_pneu(r, l, aro=OURO, s=1):
    p = Peca()
    p.torno([(r * 0.84, -l / 2, PRETO), (r, -l * 0.36, PRETO), (r, l * 0.36, PRETO), (r * 0.84, l / 2, PRETO), (r * 0.56, l / 2, PRETO), (r * 0.52, l * 0.3, aro), (r * 0.2, l * 0.4, aro), (r * 0.12, l * 0.6, ACO)], r=(0, 0, -90 * s), n=12)
    for i in range(8):      # garras
        a = i / 8 * math.tau
        p.cx((l * 0.9, r * 0.09, r * 0.12), PRETO, 0, math.cos(a) * r, math.sin(a) * r, (math.degrees(a), 0, 0))
    return p


def lavoura(n):
    """Cinco fileiras prontas para plantar e uma faixa do lado para a ferramenta do nível."""
    p, partes = Peca(), {}
    p.cx((4.94, 0.1, 4.94), TERRA, 0, 0.05, 0)
    for x in FILEIRAS:
        k = 6 if n < 3 else 3
        for i in range(k):
            t = 0 if n > 2 else rr(-0.03, 0.03)
            p.prisma([(-0.27, 0), (0.27, 0), (0.14, 0.12), (-0.14, 0.12)], 4.6 / k, (TERRA2, TERRA3)[i % 2] if n < 3 else TERRA2, x + t, 0.095, -2.3 + 4.6 / k * (i + 0.5), v=0.05)
    beira = (MAD2, CAL, ACO, CONC, CONC)[n - 1]
    for f in (1, -1):      # beirada
        for i in range(4):
            j = rr(-0.8, 0.8) if n == 1 else 0
            p.cx((1.2, 0.18 if n < 4 else 0.14, 0.08), beira, -1.84 + i * 1.23, 0.09, f * 2.45, (0, j, 0), v=0.04); p.cx((0.08, 0.18 if n < 4 else 0.14, 1.2), beira, f * 2.45, 0.09, -1.84 + i * 1.23, (0, j, 0), v=0.04)
    # caixa da colheita, com a saída para a esteira
    bx, bz = 2.0, -2.0
    c = (MAD, VAGUA, VAGUA, "7d9a4a", BRANCO)[n - 1]
    p.cx((0.84, 1.05, 0.78), MAD2 if n < 3 else ACO, bx, 0.6, bz); p.cx((0.88, 0.98, 0.7), c, bx, 0.6, bz, v=0.03)
    for x in (-0.42, 0.42):
        for z in (-0.38, 0.38):
            p.cx((0.08, 1.1, 0.08), ARO[n - 1], bx + x, 0.6, bz + z)
    moega(p, bx, 1.12, bz, 0.86, 0.3, c, MILHO, ARO[n - 1], 0.7, solto=partes); boca(p, n, -1, lambda p, x, y, z: saco(p, x, y, z + 0.06, 0.75), bx - 0.05, 2.4)
    if n == 1:      # enxada, regador e um espantalho
        p.cano((2.1, 0.1, 0.3), (1.95, 1.45, 0.15), 0.022, MAD, n=6); p.cx((0.2, 0.03, 0.24), CINZA2, 2.02, 0.2, 0.22, (25, 0, 0)); p.torno([(0.13, 0, ZINCO), (0.12, 0.22, ZINCO), (0.1, 0.22, AZUL), (0.02, 0.21, AZUL)], 2.1, 0.1, -0.6, n=10)
        p.cano((2.1, 0.16, -0.7), (2.1, 0.36, -0.92), 0.02, ZINCO); p.cl(0.03, 0.03, ZINCO, 2.1, 0.37, -0.93, (-45, 0, 0), rt=0.055, n=8); p.tubo([(2.1, 0.28, -0.49), (2.1, 0.4, -0.45), (2.1, 0.38, -0.6)], 0.012, CINZA, n=4)
        p.cx((0.08, 1.75, 0.08), MAD2, 2.05, 0.95, 1.7); p.cx((1.1, 0.07, 0.07), MAD2, 2.0, 1.4, 1.7, (0, 90, 3))
        p.cx((0.3, 0.55, 0.42), OXI, 2.05, 1.18, 1.7, v=0.05); p.cx((0.24, 0.2, 1.05), OXI, 2.05, 1.38, 1.7); p.bola((0.15, 0.17, 0.15), CREME, 2.05, 1.66, 1.7); p.cl(0.3, 0.03, PALHA2, 2.05, 1.75, 1.7, n=10); p.cl(0.16, 0.2, PALHA2, 2.05, 1.85, 1.7, rt=0.1, n=9)
        for s in (1, -1):
            p.cl(0.03, 0.2, PALHA2, 2.05, 1.38, 1.7 + s * 0.6, (90, 0, 0), rt=0.09 if s < 0 else 0.03, n=6); p.cl(0.015, 0.02, PRETO, 1.91, 1.69, 1.7 + s * 0.05, (0, 0, 90), n=5)
    elif n == 2:      # arado de tração animal
        p.cano((2.05, 0.35, -0.9), (2.05, 0.5, 1.1), 0.05, OXI, n=6)
        for s in (1, -1):
            p.cano((2.05, 0.42, 0.6), (2.05 + s * 0.24, 1.0, 1.65), 0.03, MAD, n=6)
        p.cx((0.08, 0.5, 0.12), ACO, 2.05, 0.35, 0.35); p.prisma([(0, 0), (0.55, 0.05), (0.42, 0.34), (0.1, 0.3)], 0.05, CINZA, 2.12, 0.1, 0.55, (0, 90, 0), METAL); p.prisma([(0, 0), (0.3, 0.02), (0.05, 0.2)], 0.2, CINZA2, 2.05, 0.1, 0.1, (0, 90, 0))
        r = Peca(); r.torno([(0.2, -0.03, ACO), (0.2, 0.03, ACO), (0.16, 0.03, ACO), (0.16, -0.03, ACO)], r=(0, 0, 90), n=12, fecha=True)
        for i in range(3):
            r.cx((0.025, 0.36, 0.03), ACO, 0, 0, 0, (i * 60, 0, 0))
        partes["roda"] = (r, (2.05, 0.3, -0.75)); saco(p, 2.1, 0.1, 2.05, 1.0, 20); p.cx((0.3, 0.08, 0.5), MAD, 1.95, 0.14, -1.25)
    elif n == 3:      # tratorito vermelho com enxada rotativa
        x, z = 2.02, 0.5
        p.cx((0.34, 0.34, 0.8), OXI, x, 0.72, z - 0.35, q=0.04); p.cx((0.36, 0.06, 0.5), CREME2, x, 0.7, z - 0.4); p.cx((0.26, 0.2, 0.04), ACO, x, 0.7, z - 0.76)
        for s in (1, -1):
            p.cl(0.05, 0.03, "f7e7b0", x + s * 0.1, 0.8, z - 0.76, (90, 0, 0), n=8); p.cx((0.12, 0.04, 0.6), OXI, x + s * 0.3, 0.86, z + 0.35, q=0.01)
        p.cl(0.025, 0.4, ACO, x + 0.1, 1.05, z - 0.45, n=6); p.cl(0.035, 0.16, FERR, x + 0.1, 1.0, z - 0.45, n=7)
        p.cx((0.3, 0.12, 0.9), ACO, x, 0.48, z + 0.05); p.cx((0.3, 0.07, 0.28), COURO, x, 0.84, z + 0.4, q=0.015); p.cx((0.3, 0.26, 0.06), COURO, x, 0.98, z + 0.56, (-10, 0, 0), q=0.015)
        p.cano((x, 0.85, z), (x, 1.12, z + 0.12), 0.018, ACO, n=5); p.torno([(0.13, -0.012, PRETO), (0.13, 0.012, PRETO), (0.1, 0.012, PRETO), (0.1, -0.012, PRETO)], x, 1.13, z + 0.12, (24, 0, 0), n=10, fecha=True)
        for nome, dx, dz, r, l in (("roda_te", -0.29, 0.36, 0.36, 0.17), ("roda_td", 0.29, 0.36, 0.36, 0.17), ("roda_fe", -0.25, -0.5, 0.22, 0.12), ("roda_fd", 0.25, -0.5, 0.22, 0.12)):
            partes[nome] = (roda_pneu(r, l, OURO, 1 if dx > 0 else -1), (x + dx, 0.1 + r, z + dz))
        e = Peca(); e.cl(0.05, 0.7, ACO, 0, 0, 0, (0, 0, 90), n=7)
        for i in range(5):
            for g in (0, 90):
                e.cx((0.03, 0.36, 0.06), CINZA, -0.28 + i * 0.14, 0, 0, (g + i * 20, 0, 0))
        partes["enxada"] = (e, (x, 0.32, z + 1.1)); p.cx((0.74, 0.05, 0.42), OURO, x, 0.55, z + 1.1, (8, 0, 0)); p.cano((x, 0.5, z + 0.5), (x, 0.55, z + 1.0), 0.035, ACO, n=5)
    elif n == 4:      # caixa d'água, bomba e aspersores
        x = 2.02
        pernas(p, 0.4, 0.1, 1.5, x, 1.5, ACO, 0.035); p.cx((0.84, 0.07, 0.84), ACO, x, 1.5, 1.5); tanque(p, 0.42, 1.54, 0.75, x, 1.5, AZUL, CAL, 0.16, 0, 14, None, FOSCO)
        for g in (0, 90):
            p.cano((x - 0.28, 0.2, 1.5 - 0.28), (x + 0.28, 1.4, 1.5 - 0.28) if not g else (x - 0.28, 1.4, 1.5 + 0.28), 0.015, ACO, n=4)
        p.cx((0.5, 0.1, 0.6), CONC, x, 0.13, 0.3); motor(p, x, 0.34, 0.35, 0.14, 0.34, cor=VERDE); p.cl(0.14, 0.12, OXI, x, 0.34, 0.08, (90, 0, 0), n=10)
        curva(p, [(x, 1.5, 1.5), (x, 0.3, 1.5), (x, 0.3, 0.55)], 0.04, AZUL, FOSCO); curva(p, [(x, 0.4, 0.08), (x, 0.55, 0.08), (x, 0.55, -0.6), (1.7, 0.55, -0.6), (1.7, 0.16, -0.6)], 0.035, AZUL, FOSCO)
        p.cano((1.7, 0.15, -2.2), (1.7, 0.15, 2.3), 0.035, AZUL)
        for i, (ax, az) in enumerate(((-1.5, -1.4), (0.1, -1.4), (-1.5, 1.4), (0.1, 1.4))):
            p.cano((ax, 0.12, az), (ax, 1.75, az), 0.022, GALV, METAL, 6)
            a = Peca(); a.cl(0.05, 0.08, OURO, 0, 0, 0, n=7); a.cano((-0.18, 0.06, 0), (0.18, 0.06, 0), 0.016, OURO, n=5); a.cx((0.05, 0.05, 0.05), OXI, 0.18, 0.08, 0)
            partes["aspersor_%d" % (i + 1)] = (a, (ax, 1.79, az))
        for az in (-1.4, 1.4):
            p.cano((-1.5, 0.13, az), (1.7, 0.13, az), 0.028, AZUL)
    else:      # colheitadeira de pórtico, das que passam por cima da fileira
        c = Peca()
        for x in (-0.8, 0.8):
            for z in (-0.7, 0.7):
                c.cx((0.16, 1.35, 0.2), OXI, x, 1.05, z)
            c.cx((0.2, 0.22, 1.9), OXI, x, 1.75, 0, q=0.03); c.cx((0.06, 0.95, 1.2), CREME2, x * 0.86, 1.15, 0)
            for i in range(4):
                c.cx((0.1, 0.05, 1.1), OURO, x * 0.78, 0.8 + i * 0.2, 0)
        c.cx((1.8, 0.24, 1.7), OXI, 0, 1.9, 0, q=0.04)
        c.cx((0.86, 0.6, 0.8), OXI, 0.4, 2.3, 0.4, q=0.05); c.cx((0.88, 0.1, 0.82), CREME2, 0.4, 2.4, 0.4, q=0.02); c.cl(0.04, 0.45, ACO, 0.7, 2.75, 0.6, n=7)
        moega(c, -0.42, 2.0, 0.35, 0.8, 0.5, CREME2, MILHO, OXI, 0.7)
        c.cx((0.74, 0.12, 0.7), OXI, 0.3, 2.06, -0.5); c.cx((0.7, 0.75, 0.66), VIDRO, 0.3, 2.45, -0.5); c.cx((0.82, 0.08, 0.8), CREME2, 0.3, 2.86, -0.5, q=0.02)
        for x in (-0.05, 0.65):
            for z in (-0.83, -0.17):
                c.cx((0.06, 0.78, 0.06), OXI, x, 2.45, z)
        for x in (0.05, 0.55):
            c.cl(0.06, 0.04, "ffe08a", x, 1.92, -0.87, (90, 0, 0), n=8, mat=LUZ)
        escada(c, 0.94, -0.35, 0.7, 1.9, 0.3)
        o = (0.1, 0, 0.9)
        partes["colheitadeira"] = (c, o)
        for nome, x, z in (("roda_fe", -0.8, -0.7), ("roda_fd", 0.8, -0.7), ("roda_te", -0.8, 0.7), ("roda_td", 0.8, 0.7)):
            partes[nome] = (roda_pneu(0.34, 0.2, OURO, 1 if x > 0 else -1), (o[0] + x, 0.44, o[2] + z))
        p.cx((0.7, 0.12, 2.6), CONC, 2.05, 0.12, 0.9); p.cx((0.5, 0.9, 0.36), BRANCO, 2.1, 0.62, 1.9, q=0.03); p.cx((0.52, 0.12, 0.38), "7d9a4a", 2.1, 0.9, 1.9, q=0.02)
        for i in range(3):
            saco(p, 2.08, 0.18, 0.1 + i * 0.42, 1.0, 90 + i * 9)
    p.cx((0.07, 1.0, 0.07), ARO[n - 1], 2.36, 0.6, -1.5); p.cx((0.07, 1.0, 0.07), ARO[n - 1], 2.36, 0.6, -0.5)
    return {"corpo": p, **partes, "letreiro": letreiro(p, n, "LAVOURA", 2.42, 0.95, -1.0, 1.15, 0.27), "lampada": lampada(p, n, 2.36, -1.55, 2.5)}


def _planta(f):
    p = Peca()
    for x in FILEIRAS:
        for i in range(8):
            f(p, x + rr(-0.05, 0.05), -2.08 + i * 0.594 + rr(-0.05, 0.05), rr(0, 360), rr(0.88, 1.1))
    return {"corpo": (p, (0, 0.2, 0))}      # o pé fica na terra: crescer é aumentar a escala


def plantas_milho():
    """40 pés de milho, 5 fileiras de 8. O dono da escala é o tempo de crescer."""
    def pe(p, x, z, g, e):
        m = Matrix.Translation((x, 0, z)) @ Matrix.Rotation(math.radians(g), 4, "Y") @ Matrix.Scale(e, 4)
        p.cano(m @ Vector((0, 0, 0)), m @ Vector((0, 1.15, 0)), 0.022 * e, FOLHA, n=4, fim=0.012 * e)
        for i in range(5):
            q = m @ Matrix.Rotation(i * 2.5, 4, "Y"); y = 0.25 + i * 0.17; c = cor_de(FOLHA if i % 2 else FOLHA2, 0.08)
            a = [q @ Vector(v) for v in ((0.0, y, 0.045), (0.0, y, -0.045), (0.22, y + 0.17, -0.07), (0.22, y + 0.17, 0.07), (0.46, y + 0.02, 0))]
            a = [p.b.verts.new(v) for v in a]; p.face(a[:4], c); p.face((a[3], a[2], a[4]), c)
        p.torno([(0.02, 0, FOLHA2), (0.048, 0.06, MILHO), (0.045, 0.16, MILHO), (0.012, 0.23, "b9783f")], *(m @ Vector((0.045, 0.62, 0))), (0, 0, -16), n=5, e=e)
        for i in range(3):
            p.cano(m @ Vector((0, 1.13, 0)), m @ Vector((math.cos(i * 2.1) * 0.09, 1.34, math.sin(i * 2.1) * 0.09)), 0.012, OURO2, n=3)
    return _planta(pe)


def plantas_soja():
    """40 pés de soja: moita alta com vagens."""
    def pe(p, x, z, g, e):
        for i in range(3):
            a = math.radians(g + i * 120)
            p.bola((0.17 * e, 0.2 * e, 0.17 * e), FOLHA2 if i else FOLHA, x + math.cos(a) * 0.1, 0.24 * e + i * 0.09, z + math.sin(a) * 0.1, (0, g, 0), v=0.1)
        for i in range(3):
            a = math.radians(g + i * 120 + 30)
            p.cx((0.035, 0.11, 0.025), SOJA, x + math.cos(a) * 0.24 * e, 0.24 + i % 2 * 0.1, z + math.sin(a) * 0.24 * e, (0, -math.degrees(a), 12))
    return _planta(pe)


def plantas_amendoim():
    """40 pés de amendoim: rasteiro, com flor amarela e a vagem na terra."""
    def pe(p, x, z, g, e):
        for i in range(2):
            a = math.radians(g + i * 180)
            p.bola((0.22 * e, 0.1 * e, 0.17 * e), "6f8f3c" if i else FOLHA, x + math.cos(a) * 0.13, 0.09, z + math.sin(a) * 0.13, (0, g, 0), v=0.1)
        for i in range(2):
            a = math.radians(g + i * 180 + 50)
            p.cx((0.045, 0.045, 0.045), OURO, x + math.cos(a) * 0.13, 0.17, z + math.sin(a) * 0.13, (30, g, 30)); p.cx((0.09, 0.045, 0.045), AMEND, x + math.cos(a) * 0.27, 0.02, z + math.sin(a) * 0.24, (0, g + i * 50, 20))
    return _planta(pe)


# ------------------------------------------------------------------ tanque de peixe, 4 x 4 m

def viveiro(n):
    """Água redonda com três peixes soltos. A saída fica no canto da frente."""
    p, partes = Peca(), {}
    cx, cz, R, H = 0.2, 0.2, 1.62, (0.8, 0.85, 0.95, 1.05, 1.1)[n - 1]
    if n > 2:
        p.cx((3.94, 0.12, 3.94), CONC, 0, 0.06, 0, q=0.02)
    N = 8 if n == 1 else 20
    por = lambda a, r: (cx + math.cos(a) * r, cz + math.sin(a) * r)
    if n == 1:      # estacas e lona azul dobrada na borda
        p.torno([(R - 0.04, 0, AZUL), (R - 0.02, H, AZUL), (R + 0.07, H + 0.03, "5b8aa6"), (R + 0.09, H - 0.16, "5b8aa6"), (R + 0.03, H - 0.16, AZUL2), (R + 0.02, H, AZUL2), (R - 0.1, H, AZUL2), (R - 0.12, 0.2, AZUL2)], cx, 0, cz, n=N, fecha=True)
        for i in range(8):
            a = (i + 0.5) / 8 * math.tau; b = i / 8 * math.tau
            x, z = por(a, R + 0.12); p.cx((0.13, H + 0.2, 0.13), MAD2, x, H / 2 + 0.08, z, (rr(-2, 2), -math.degrees(a), rr(-2, 2)), v=0.05)
            for k in (0.22, 0.48):
                x, z = por(b, R * 0.924 + 0.12); p.cx((0.05, 0.16, 1.2), (MAD, MAD3)[i % 2], x, k, z, (0, -math.degrees(b), 0), v=0.05)
        p.torno([(0.12, 0, ZINCO), (0.15, 0.26, ZINCO), (0.13, 0.26, PALHA), (0.02, 0.25, PALHA)], -1.6, 0, 1.6, n=10)
        p.cano((1.75, 0, 1.75), (1.5, 1.6, 1.6), 0.02, MAD, n=5); p.torno([(0.2, -0.015, ACO), (0.2, 0.015, ACO), (0.18, 0.015, ACO), (0.18, -0.015, ACO)], 1.47, 1.78, 1.58, (75, 30, 0), n=10, fecha=True); p.cl(0.17, 0.25, "c9d6cf", 1.42, 1.7, 1.45, (75, 30, 0), rt=0.05, n=8)
    elif n == 2:      # tijolo com borda caiada
        for k in range(4):
            for i in range(N):
                a = (i + k % 2 * 0.5) / N * math.tau; x, z = por(a, R)
                p.cx((0.16, 0.185, 2 * R * math.sin(math.pi / N) * 1.02), TIJ, x, 0.1 + k * 0.19, z, (0, -math.degrees(a), 0), v=0.08)
        p.torno([(R - 0.12, H - 0.08, CAL), (R + 0.12, H - 0.08, CAL), (R + 0.12, H, CAL), (R - 0.12, H, CAL)], cx, 0, cz, n=N, fecha=True); p.torno([(R - 0.085, 0.1, AZUL2), (R - 0.085, H - 0.05, AZUL2), (R - 0.1, H - 0.05, AZUL2), (R - 0.1, 0.1, AZUL2)], cx, 0, cz, n=N, fecha=True)
        p.cx((0.12, 1.2, 0.12), CAL, -1.6, 0.6, 1.65); curva(p, [(-1.6, 0, 1.5), (-1.6, 1.15, 1.5), (-0.95, 1.15, 1.1), (-0.95, 1.0, 1.1)], 0.05, ZINCO, FOSCO); partes["registro"] = (volante(0.12, OXI, 2, 0.03), (-1.5, 0.75, 1.5))
        p.cx((0.5, 0.06, 0.5), MAD, 1.65, 0.3, 1.65); saco(p, 1.65, 0.33, 1.65, 0.95, 30)
        for x in (1.45, 1.85):
            p.cx((0.07, 0.28, 0.4), MAD2, x, 0.14, 1.65)
    else:
        c, m = {3: (CONC, FOSCO), 4: (GALV, METAL), 5: (BRANCO, FOSCO)}[n]
        p.torno([(R, 0.1, c), (R, H, c), (R - 0.1, H, AZUL2), (R - 0.1, 0.1, AZUL2)], cx, 0, cz, n=N, fecha=True, mat=m)
        f = {3: AZUL, 4: AZUL, 5: AZUL}[n]
        p.torno([(R + 0.012, H - 0.32, f), (R + 0.012, H - 0.12, f), (R - 0.02, H - 0.12, f), (R - 0.02, H - 0.32, f)], cx, 0, cz, n=N, fecha=True)
        p.torno([(R - 0.13, H - 0.02, ACO if n < 5 else INOX), (R + 0.05, H - 0.02, ACO if n < 5 else INOX), (R + 0.05, H + 0.04, ACO if n < 5 else INOX), (R - 0.13, H + 0.04, ACO if n < 5 else INOX)], cx, 0, cz, n=N, fecha=True)
        for i in range(10 if n > 3 else 0):
            a = (i + 0.5) / 10 * math.tau; x, z = por(a, R + 0.03); p.cx((0.07, H - 0.1, 0.09), ACO, x, H / 2 + 0.05, z, (0, -math.degrees(a), 0))
        # aerador de pás, com motor
        for z in (-0.32, 0.32):
            p.cx((1.0, 0.14, 0.24), OXI if n < 5 else OURO, cx - 0.25, H - 0.09, cz + 0.45 + z, q=0.03)
        p.cx((0.3, 0.06, 0.7), ACO, cx - 0.65, H + 0.02, cz + 0.45); motor(p, cx - 0.65, H + 0.17, cz + 0.45, 0.12, 0.28, cor=VERDE)
        a = Peca(); a.cl(0.03, 0.7, ACO, 0, 0, 0, (90, 0, 0), n=6)
        for z in (-0.22, 0.22):
            a.cl(0.11, 0.03, CREME2, 0, 0, z, (90, 0, 0), n=8)
            for i in range(6):
                g = i * math.pi / 3; a.cx((0.03, 0.15, 0.13), CREME2, math.sin(-g) * 0.17, math.cos(g) * 0.17, z, (0, 0, math.degrees(g)))
        partes["pas"] = (a, (cx - 0.05, H + 0.08, cz + 0.45))
        if n == 3:
            p.cx((0.5, 0.75, 0.36), CREME2, -1.62, 0.5, 1.66, q=0.03); p.cx((0.54, 0.05, 0.42), ACO, -1.62, 0.9, 1.66); curva(p, [(-1.62, 0.9, 1.66), (-1.62, 1.35, 1.66), (-0.8, 1.35, 1.0), (-0.65, H + 0.25, 0.75)], 0.025, COURO, FOSCO)
        else:
            for i, (x, z, h) in enumerate(((-1.6, 1.62, 1.3), (1.65, 1.68, 1.0)) if n == 4 else ((-1.6, 1.62, 1.9), (1.65, 1.68, 1.9))):
                tanque(p, 0.29, 0.35, h, x, z, INOX, AZUL, 0.16, 0.14, 14); pernas(p, 0.25, 0.12, 0.45, x, z, INOX, 0.03)
            curva(p, [(-1.6, 1.0, 1.35), (-1.6, 1.0, 0.75), (-1.45, 1.0, 0.75)], 0.05, AZUL, FOSCO); curva(p, [(-1.35, 0.6, 1.7), (0.0, 0.3, 1.86), (1.4, 0.6, 1.75)], 0.05, AZUL, FOSCO)
            curva(p, [(1.65, 1.0, 1.4), (1.65, 1.2, 1.3), (1.3, 1.25, 1.15), (1.15, H, 1.05)], 0.05, INOX)
        if n == 5:      # cobertura leve em arco e passarela
            for z in (-1.2, 1.35):
                pts = [(cx + math.cos(k / 8 * math.pi) * 1.72, H + math.sin(k / 8 * math.pi) * 1.35, z * 0.62 + 0.15) for k in range(9)]
                p.tubo(pts, 0.035, INOX, METAL, 5)
            for k in range(1, 8):
                a = k / 8 * math.pi; x, y = cx + math.cos(a) * 1.72, H + math.sin(a) * 1.35
                p.cano((x, y, -0.6), (x, y, 1.0), 0.018, INOX, METAL, 4)
            for k in (4, 5):      # só parte coberta, para ver a água
                a, b = k / 8 * math.pi, (k + 1) / 8 * math.pi
                p.face([(cx + math.cos(t) * 1.76, H + math.sin(t) * 1.39, z) for t, z in ((a, -0.6), (b, -0.6), (b, 1.0), (a, 1.0))], VIDRO)
    # canto da saída
    bx, bz = -1.45, -1.48
    c = (MAD, CREME2, VAGUA, AZUL, BRANCO)[n - 1]
    p.cx((0.8, 1.05, 0.72), c, bx, 0.62, bz, v=0.03); p.cx((0.9, 0.08, 0.82), ARO[n - 1], bx, 1.18, bz)
    p.cx((0.72, 0.1, 0.66), "dfeaea", bx, 1.23, bz)      # gelo
    for i in range(3):
        peixe(p, bx - 0.05, 1.31, bz - 0.2 + i * 0.2, 1.35, i * 12 - 12, "7fa3ad", (80, 0, 0))
    boca(p, n, -1, lambda p, x, y, z: [peixe(p, x, y + 0.05 + k * 0.1, z - 0.01, 1.15, 8 - k * 16) for k in range(2)], bx - 0.05, 1.86)
    ag = Peca(); ag.cl(R - 0.09, 0.04, AGUA, 0, 0, 0, n=N if n > 1 else 8, r=(0, 0 if n > 1 else 22.5, 0))
    for i in range(3):      # brilho pintado
        ag.torno([(0.35 + i * 0.36, 0.021, "79b3bb"), (0.38 + i * 0.36, 0.021, "79b3bb"), (0.38 + i * 0.36, 0.022, "79b3bb"), (0.35 + i * 0.36, 0.022, "79b3bb")], n=14, fecha=True)
    partes["agua"] = (ag, (cx, H - 0.17, cz))
    for i, (x, z, g) in enumerate(((0.75, -0.35, 20), (-0.45, -0.6, 160), (0.95, 0.75, 250))):
        f = Peca(); peixe(f, 0, 0, 0, 1.7, 0, ("7fa3ad", "c98a5a", "8fae9a")[i]); f.b.transform(Matrix.Rotation(math.radians(g), 4, "Y"))
        partes["peixe_%d" % (i + 1)] = (f, (cx + x, H - 0.14, cz + z))
    for z in (-1.75, -0.95):
        p.cx((0.08, 1.35, 0.08), ARO[n - 1], 1.82, 0.67, z)
    return {"corpo": p, **partes, "letreiro": letreiro(p, n, "PEIXES", 1.89, 1.15, -1.35, 0.98, 0.28), "lampada": lampada(p, n, 1.82, -1.8, 2.7)}


# ------------------------------------------------------------------ galinheiro 2 a 5, 4 x 3,5 m

def galinheiro(n):
    """Mesma pegada e mesmos seis ovos do nível 1: o que muda é a casa."""
    p, partes = Peca(), {}
    X, F, T, y0 = 1.72, -0.95, 1.4, 0.71
    meio, prof = (F + T) / 2, T - F
    cor = {2: VAGUA, 3: CREME2, 4: "d9b25a", 5: BRANCO}[n]
    quadro = {2: CAL, 3: ACO, 4: INOX, 5: INOX}[n]
    H = {2: 1.45, 3: 1.5, 4: 1.55, 5: 1.6}[n]
    if n == 2:
        for x in (-X + 0.1, 0, X - 0.1):
            for z in (F + 0.12, T - 0.12):
                p.cx((0.34, 0.64, 0.34), TIJ, x, 0.32, z, v=0.07)
    else:
        p.cx((3.9, 0.12, 3.44), CONC, 0, 0.06, 0, q=0.02); p.cx((2 * X, 0.56, prof), TIJ if n == 3 else ACO, 0, 0.4, meio)
        if n == 3:
            for k in range(3):
                p.cx((2 * X + 0.02, 0.025, prof + 0.02), CAL, 0, 0.26 + k * 0.15, meio)
    p.cx((2 * X + 0.12, 0.09, prof + 0.12), quadro, 0, 0.67, meio); p.cx((2 * X - 0.1, H, prof - 0.1), COURO, 0, y0 + H / 2, meio)
    # paredes: frente com porta, ninhos e janela
    jan0, jan1, jx0, jx1 = 1.55, y0 + H - 0.16, -0.68, 1.42
    def pano(x0, x1, a, b, z):
        if n == 2:
            k = max(1, round((x1 - x0) / 0.3))
            for i in range(k):
                p.cx(((x1 - x0) / k * 0.96, b - a, 0.06), cor, x0 + (x1 - x0) / k * (i + 0.5), (a + b) / 2, z, v=0.05)
        elif n == 3:
            k = max(1, round((x1 - x0) / 0.2))
            for i in range(k):
                p.cx(((x1 - x0) / k, b - a, 0.05 + i % 2 * 0.03), cor, x0 + (x1 - x0) / k * (i + 0.5), (a + b) / 2, z, v=0.015)
        else:
            p.cx((x1 - x0, b - a, 0.07), cor, (x0 + x1) / 2, (a + b) / 2, z)
    pano(-X, -1.68, y0, y0 + H, F); pano(-X, -1.05, 1.58, y0 + H, F); pano(-1.05, -0.72, y0, y0 + H, F); pano(-0.72, 1.45, y0, jan0, F); pano(-0.72, 1.45, jan1, y0 + H, F); pano(1.45, X, y0, y0 + H, F)
    pano(-X, X, y0, y0 + H, T)
    for s in (1, -1):
        if n == 2:
            for i in range(7):
                p.cx((0.06, H, prof / 7 * 0.96), cor, s * X, y0 + H / 2, F + prof / 7 * (i + 0.5), v=0.05)
        elif n == 3:
            for i in range(12):
                p.cx((0.05 + i % 2 * 0.03, H, prof / 12), cor, s * X, y0 + H / 2, F + prof / 12 * (i + 0.5), v=0.015)
        else:
            p.cx((0.07, H, prof), cor, s * X, y0 + H / 2, meio)
        for z in (F, T):
            p.cx((0.11, H + 0.04, 0.11), quadro, s * X, y0 + H / 2, z)
    if n > 3:
        p.cx((2 * X + 0.1, 0.14, prof + 0.1), VAGUA if n == 4 else OXI, 0, y0 + 0.02, meio)
    for i in range(9 if n < 5 else 5):      # tela
        p.cx((0.014, jan1 - jan0, 0.014), CINZA, jx0 + (jx1 - jx0) * i / (8 if n < 5 else 4), (jan0 + jan1) / 2, F - 0.02)
    for i in range(1, 3):
        p.cx((jx1 - jx0, 0.014, 0.014), CINZA, (jx0 + jx1) / 2, jan0 + (jan1 - jan0) * i / 3, F - 0.02)
    for y in (jan0, jan1):
        p.cx((jx1 - jx0 + 0.14, 0.07, 0.08), quadro, (jx0 + jx1) / 2, y, F - 0.02)
    for x in (jx0, jx1):
        p.cx((0.07, jan1 - jan0, 0.08), quadro, x, (jan0 + jan1) / 2, F - 0.02)
    for s in (1, -1):
        p.cx((0.07, 0.9, 0.08), OXI, -1.37 + s * 0.31, 1.15, F - 0.02)
    p.cx((0.7, 0.08, 0.08), OXI, -1.37, 1.6, F - 0.02)
    p.cx((0.46, 0.05, 1.0), MAD if n == 2 else GALV, -1.37, 0.37, F - 0.4, (-41, 0, 0))
    for k in range(4):
        d = -0.34 + k * 0.23; p.cx((0.46, 0.035, 0.045), CAL if n == 2 else ACO, -1.37, 0.4 + d * 0.656, F - 0.42 + d * 0.755, (-41, 0, 0))
    # ninhos: mesmo lugar do nível 1, para a mão achar o ovo
    w, nx = 0.385, 0.35
    a, b, zf, zb = nx - 3 * w, nx + 3 * w, F - 0.46, F - 0.02
    chapa, m = ((MAD, FOSCO), (GALV, METAL), (GALV, METAL), (INOX, METAL))[n - 2]
    p.cx((b - a + 0.06, 0.045, 0.48), chapa, nx, 0.86, (zf + zb) / 2, mat=m); p.cx((b - a + 0.06, 0.13, 0.035), OXI, nx, 0.9, zf - 0.005); p.cx((b - a + 0.1, 0.035, 0.06), quadro, nx, 0.972, zf - 0.005)
    for i in range(7):
        p.prisma([(0, 0), (0.44, 0), (0.44, 0.42), (0.3, 0.42), (0, 0.14)], 0.035, chapa, a + i * w, 0.86, zf, (0, -90, 0), mat=m)
    p.cx((b - a + 0.1, 0.035, 0.3), cor if n < 5 else OXI, nx, 1.4, F - 0.17, (-24, 0, 0))
    for i in range(6):
        x, z = b - w * (i + 0.5), (zf + zb) / 2 - 0.03
        if n < 4:
            p.torno([(0.165, 0.875, PALHA), (0.175, 0.93, PALHA2), (0.14, 0.965, OURO2), (0.07, 0.925, PALHA2)], x, 0, z, (0, i * 17, 0), n=8, sz=1.1, trama=PALHA2)
        else:      # tapete de borracha
            p.torno([(0.17, 0.882, "3f6b52"), (0.17, 0.93, "3f6b52"), (0.13, 0.955, "4f8063"), (0.06, 0.925, "4f8063")], x, 0, z, n=10)
        o = Peca(); c = (CAL2, "e6c9a0", CAL2, "dcb486", "e6c9a0", CAL2)[i]
        o.torno([(0.022, -0.058, c), (0.045, -0.03, c), (0.046, 0.002, c), (0.034, 0.038, c), (0.014, 0.06, c)], r=(62, i * 47, 12), n=6, e=1.25)
        partes["ovo_%d" % (i + 1)] = (o, (x, 0.985, z))
    # telhado
    ty = y0 + H
    if n in (2, 3):
        k = {2: 0.42, 3: 0.3}[n]; L = prof / 2 + 0.5; g = math.degrees(math.atan(k))
        for s in (1, -1):
            for i in range(9):
                p.cx((0.44, 0.045, L / math.cos(math.radians(g))), {2: (OXI, "9a4030")[i % 2], 3: ZINCO}[n], -1.76 + i * 0.44, ty + 0.1 + k * L / 2 + i % 2 * 0.03, meio + s * L / 2 - s * 0.02, (s * g, 0, 0), v=0.03)
            p.prisma([(-prof / 2, 0), (prof / 2, 0), (0, k * prof / 2 + 0.05)], 0.06, cor, s * X, ty, meio, (0, 90, 0))
        p.cx((3.96, 0.08, 0.2), CAL if n == 2 else ACO, 0, ty + 0.13 + k * L, meio)
        if n == 2:      # galo de vento
            p.cano((1.2, ty + 0.1 + k * L, meio), (1.2, ty + 0.75 + k * L, meio), 0.015, ACO, n=4); p.prisma([(-0.2, 0), (-0.05, 0.02), (0.05, -0.05), (0.16, 0.12), (0.1, 0.2), (0.02, 0.1), (-0.1, 0.1), (-0.22, 0.2)], 0.02, OXI, 1.2, ty + 0.7 + k * L, meio, (0, 25, 0))
        else:      # lanternim de ventilação
            p.cx((2.6, 0.22, 0.5), COURO, 0, ty + 0.28 + k * L, meio)
            for i in range(7):
                p.cx((0.06, 0.26, 0.54), ACO, -1.3 + i * 0.433, ty + 0.28 + k * L, meio)
            for s in (1, -1):
                p.cx((2.9, 0.04, 0.5), ZINCO, 0, ty + 0.47 + k * L, meio + s * 0.21, (s * 17, 0, 0))
    else:
        p.cx((2 * X + 0.34, 0.12, prof + 0.75), GALV if n == 4 else INOX, 0, ty + 0.12, meio - 0.1, (-3, 0, 0), mat=METAL); p.cx((2 * X + 0.38, 0.1, 0.08), VAGUA if n == 4 else OXI, 0, ty + 0.1, F - 0.45)
        for i in range(8):
            p.cx((0.04, 0.05, prof + 0.7), CINZA, -1.7 + i * 0.486, ty + 0.19, meio - 0.1, (-3, 0, 0))
        for k, z in enumerate((-0.35, 0.75)):      # ventiladores na parede do lado
            p.cx((0.12, 0.92, 0.92), quadro, X + 0.05, 1.45, z, q=0.02); p.cl(0.4, 0.14, PRETO, X + 0.06, 1.45, z, (0, 0, 90), n=14)
            v = Peca(); v.cl(0.07, 0.05, OXI, 0, 0, 0, (0, 0, 90), n=8)
            for i in range(5):
                g = i / 5 * math.tau; v.cx((0.02, 0.3, 0.15), INOX, 0, math.cos(g) * 0.2, math.sin(g) * 0.2, (math.degrees(g), 0, 0), mat=METAL)
            partes["ventilador_%d" % (k + 1)] = (v, (X + 0.145, 1.45, z))
        for k in range(3 if n == 5 else 1):
            x = -1.0 + k * 0.9; p.cl(0.17, 0.4, INOX, x, ty + 0.38, 0.7, n=12, mat=METAL); p.cl(0.28, 0.14, OXI, x, ty + 0.64, 0.7, rt=0.06, n=12)
        # silo de ração do lado esquerdo
        r, hh = (0.0, 0.0) if n == 4 else (0.24, 1.5)
        if n == 5:
            p.torno([(0.05, 0.75, INOX), (r, 1.25, INOX), (r, 2.5, INOX), (0.07, 2.72, INOX)], -1.55, 0, -1.42, n=14, mat=METAL); p.cl(r + 0.01, 0.16, OXI, -1.55, 2.15, -1.42, n=14); pernas(p, r, 0.12, 1.35, -1.55, -1.42, INOX, 0.025)
        else:      # placa evaporativa: colmeia molhada
            p.cx((0.12, 1.0, 1.7), "8a6a45", -X - 0.05, 1.4, meio)
            for i in range(8):
                p.cx((0.14, 0.03, 1.7), "a88a5c", -X - 0.05, 0.98 + i * 0.12, meio)
            p.cano((-X - 0.06, 1.95, F + 0.3), (-X - 0.06, 1.95, T - 0.3), 0.04, AZUL)
        # esteira de ovos embaixo dos ninhos
        if n == 5:
            p.cx((2.5, 0.05, 0.26), PRETO, 0.5, 0.62, F - 0.2); p.cx((2.5, 0.12, 0.03), OURO, 0.5, 0.62, F - 0.34)
            for i in range(6):
                ovo_na_peca(p, -0.5 + i * 0.4, 0.645, F - 0.2, 1.1, OVO_CORES[i % 4])
            for x in (-0.6, 1.6):
                p.cx((0.07, 0.6, 0.2), ACO, x, 0.3, F - 0.2)
    p.cx((0.8, 0.12, 0.26), GALV if n > 2 else MAD, 0.45, 0.18 if n > 2 else 0.07, -1.52); p.cx((0.72, 0.03, 0.18), OURO, 0.45, 0.245 if n > 2 else 0.135, -1.52)
    return {"corpo": p, **partes}


# ------------------------------------------------------------------ embalagem

def _palete(p, cor=MAD3):
    for i in range(6):
        p.cx((1.5, 0.03, 0.18), cor, 0, 0.135, -0.66 + i * 0.264, v=0.07)
    for x in (-0.68, 0, 0.68):
        p.cx((0.12, 0.09, 1.48), MAD2, x, 0.075, 0, v=0.05); p.cx((0.13, 0.03, 1.5), cor, x, 0.015, 0, v=0.05)


def palete():
    """Palete com 8 caixas, cada uma solta: o jogo mostra quantas já chegaram."""
    p = Peca(); _palete(p)
    r = {"corpo": p}
    for i in range(8):
        c = Peca(); caixa(c, 0, 0, 0, 0.73, 0.45, 0.73)
        for s in (1, -1):
            c.cx((0.3, 0.18, 0.006), CAL, 0.05, 0.22, s * 0.368); c.cx((0.22, 0.05, 0.008), OXI, 0.05, 0.25, s * 0.369)
        r["caixa_%d" % (i + 1)] = (c, (0.37 - i % 2 * 0.74, 0.15 + i // 4 * 0.455, -0.37 + i // 2 % 2 * 0.74))
    return r


def palete_filmado():
    """O mesmo palete fechado: filme, cantoneiras e cinta."""
    p = Peca(); _palete(p)
    for k in range(2):
        p.cx((1.47, 0.45, 1.47), PAPEL, 0, 0.375 + k * 0.455, 0, v=0.05)
    for k in range(4):
        p.cx((1.5, 0.15, 1.5), "cfdcdd" if k % 2 else "dfe9ea", 0, 0.26 + k * 0.225, 0, (0, 0, 0.8 if k % 2 else -0.8), METAL, q=0.03)
    for a in (1, -1):
        for b in (1, -1):
            p.cx((0.07, 0.95, 0.07), OURO, a * 0.735, 0.62, b * 0.735)
    p.cx((1.53, 0.035, 1.53), OXI, 0, 0.62, 0); p.cx((1.53, 0.035, 1.53), OXI, 0, 0.95, 0); p.cx((1.46, 0.03, 1.46), "dfe9ea", 0, 1.075, 0, mat=METAL)
    for s in (1, -1):
        p.cx((0.36, 0.26, 0.012), CAL, 0.3, 0.78, s * 0.765); p.cx((0.28, 0.07, 0.014), OXI, 0.3, 0.84, s * 0.766); p.cx((0.2, 0.04, 0.014), COURO, 0.3, 0.73, s * 0.766)
    return {"corpo": p}


def conteiner():
    """Contêiner de 6 m. As portas do fundo abrem e a carga aparece."""
    p, q = Peca(), Peca()
    L, H, W, y = 6.0, 2.6, 2.44, 0.16
    p.cx((W, 0.16, L), ACO, 0, y, 0); p.cx((W - 0.12, 0.03, L - 0.1), MAD, 0, y + 0.09, 0); p.cx((W - 0.04, 0.05, L - 0.04), VERDE, 0, H - 0.05, 0)
    for s in (1, -1):
        for i in range(30):
            p.cx((0.04 + i % 2 * 0.04, H - 0.4, (L - 0.2) / 30), VERDE, s * (W / 2 - 0.05), H / 2 + 0.03, -L / 2 + 0.1 + (L - 0.2) / 30 * (i + 0.5), v=0.02)
        p.cx((0.12, 0.14, L), VERDE, s * (W / 2 - 0.06), H - 0.07, 0); p.cx((0.12, 0.16, L), VERDE, s * (W / 2 - 0.06), y + 0.02, 0)
        for z in (1, -1):
            p.cx((0.16, H, 0.16), VERDE, s * (W / 2 - 0.08), H / 2, z * (L / 2 - 0.08))
            for yy in (0.07, H - 0.07):
                p.cx((0.2, 0.14, 0.2), CINZA2, s * (W / 2 - 0.09), yy, z * (L / 2 - 0.09))
        p.cx((0.02, 0.85, 3.3), CAL, s * (W / 2 + 0.02), 1.45, 0)
        q.letras("WHEY", 0, 0, 0.012, 2.5, 0.3, m0=Matrix.Translation((s * (W / 2 + 0.03), 1.45, 0)) @ Matrix.Rotation(s * math.pi / 2, 4, "Y"))
    for i in range(12):
        p.cx(((W - 0.3) / 12, H - 0.4, 0.04 + i % 2 * 0.04), VERDE, -W / 2 + 0.15 + (W - 0.3) / 12 * (i + 0.5), H / 2 + 0.03, -L / 2 + 0.05, v=0.02)
    p.cx((W - 0.2, 0.14, 0.1), VERDE, 0, H - 0.07, L / 2 - 0.05)
    c = Peca()
    for i in range(3):
        for k in range(4):
            caixa(c, -0.74 + i * 0.74, y + 0.1 + k * 0.5, 0, 0.72, 0.49, 0.72)
    r = {"corpo": p, "carga": (c, (0, 0, L / 2 - 0.6))}
    for nome, s in (("porta_e", -1), ("porta_d", 1)):
        d = Peca(); w = W / 2 - 0.17
        d.cx((w, H - 0.42, 0.06), VERDE, -s * w / 2, 0, 0)
        for k in range(3):
            d.cx((w - 0.14, 0.5, 0.03), "35867f", -s * w / 2, -0.7 + k * 0.7, 0.035)
        for x in (0.28, 0.72):
            d.cano((-s * w * x, -1.08, 0.075), (-s * w * x, 1.08, 0.075), 0.022, CLARO, METAL, 6); d.cx((0.26, 0.05, 0.04), CLARO, -s * w * x, -0.15, 0.1)
        r[nome] = (d, (s * (W / 2 - 0.16), H / 2 + 0.03, L / 2 - 0.02))
    r["letreiro"] = q
    return r


# ------------------------------------------------------------------ matéria-prima

def _saca(cor, grao, bola, extra):
    p = Peca()
    p.torno([(0.17, 0, cor), (0.215, 0.07, cor), (0.225, 0.26, cor), (0.2, 0.42, cor), (0.235, 0.44, "b0905c"), (0.24, 0.5, "b0905c"), (0.2, 0.51, cor), (0.18, 0.46, grao), (0.04, 0.54, grao)], n=12, sz=0.76)
    for i in range(14):
        a, r = i * 2.4, 0.04 * math.sqrt(i)
        bola(p, math.cos(a) * r, 0.535 - r * 0.42, math.sin(a) * r * 0.76, i)
    extra(p)
    return {"corpo": p}


def saca_milho():
    """Saca aberta de milho, com uma espiga na frente."""
    def extra(p):
        p.torno([(0.02, -0.12, FOLHA), (0.05, -0.05, MILHO), (0.048, 0.06, MILHO), (0.012, 0.14, MILHO)], 0.17, 0.045, -0.22, (90, 40, 0), n=7, trama="d09a2e")
        for s in (1, -1):
            p.cx((0.06, 0.015, 0.17), FOLHA2, 0.12 + s * 0.045, 0.03, -0.17 + s * 0.035, (12, 40 + s * 14, s * 20))
    return _saca("c9ad7c", MILHO, lambda p, x, y, z, i: p.cx((0.035, 0.03, 0.03), (MILHO, "efc763", "d09a2e")[i % 3], x, y, z, (i * 30, i * 50, 0)), extra)


def saca_soja():
    """Saca aberta de soja, com vagens."""
    def extra(p):
        for i, (x, z, g) in enumerate(((0.17, -0.2, 30), (0.08, -0.24, -15))):
            for k in range(3):
                m = Matrix.Rotation(math.radians(g), 3, "Y") @ Vector(((k - 1) * 0.045, 0, 0)); p.bola((0.036, 0.022, 0.024), FOLHA2, x + m.x, 0.022, z + m.z, (0, g, 0))
    return _saca("bfa678", SOJA, lambda p, x, y, z, i: p.bola(0.021, (SOJA, "ddd09a", "b9a566")[i % 3], x, y, z), extra)


def saca_amendoim():
    """Saca aberta de amendoim com casca."""
    def casca(p, x, y, z, i, e=1.0):
        g = i * 57
        for s in (1, -1):
            m = Matrix.Rotation(math.radians(g), 3, "Y") @ Vector((s * 0.022 * e, 0, 0)); p.bola((0.028 * e, 0.022 * e, 0.022 * e), ("c99a5c", "b98a4e", "d6ab6c")[i % 3], x + m.x, y, z + m.z, (0, g, 0))
    return _saca("cdb083", "b98a4e", lambda p, x, y, z, i: casca(p, x, y, z, i) if i % 2 == 0 else None, lambda p: [casca(p, 0.16 - k * 0.08, 0.025, -0.21 - k % 2 * 0.03, k, 1.15) for k in range(3)])


def caixa_peixe():
    """Caixote azul com gelo e cinco peixes."""
    p = Peca()
    for s in (1, -1):
        for k in range(2):
            p.cx((0.72, 0.1, 0.025), AZUL, 0, 0.09 + k * 0.125, s * 0.235, v=0.05); p.cx((0.025, 0.1, 0.47), AZUL, s * 0.35, 0.09 + k * 0.125, 0, v=0.05)
        for z in (1, -1):
            p.cx((0.05, 0.27, 0.05), AZUL2, s * 0.335, 0.135, z * 0.22)
        p.cx((0.04, 0.04, 0.2), CAL, s * 0.365, 0.235, 0)
    p.cx((0.7, 0.03, 0.46), AZUL2, 0, 0.025, 0); p.cx((0.66, 0.16, 0.42), "dfeaea", 0, 0.12, 0)
    for i in range(12):
        p.cx((0.06, 0.05, 0.06), ("eef5f5", "cfdfe2")[i % 2], rr(-0.29, 0.29), 0.205, rr(-0.17, 0.17), (rr(0, 60), rr(0, 90), rr(0, 60)))
    for i in range(5):
        peixe(p, rr(-0.03, 0.03), 0.25 + i % 2 * 0.02, -0.16 + i * 0.08, 1.3, (i % 2) * 180 + rr(-6, 6), ("7fa3ad", "8fae9a", "c98a5a")[i % 3], (62, 0, 0))
    return {"corpo": p}


# ------------------------------------------------------------------ gente

def casa_equipe():
    """Casa dos funcionários, com varanda, botas na porta e banco comprido."""
    p, q = Peca(), Peca()
    X, F, T, y, H = 2.6, -0.9, 2.1, 0.3, 2.35
    m = (F + T) / 2
    p.cx((5.4, 0.3, 4.4), TIJ, 0, 0.15, 0, v=0.03); p.cx((5.3, 0.05, 4.3), MAD, 0, 0.31, 0)
    p.cx((2 * X, H, T - F), CAL, 0, y + H / 2, m); p.cx((2 * X + 0.04, 0.55, T - F + 0.04), OXI, 0, y + 0.275, m)
    for s in (1, -1):
        for z in (F, T):
            p.cx((0.14, H, 0.14), MAD2, s * X, y + H / 2, z)
    # porta e janelas
    p.cx((1.06, 2.05, 0.08), MAD2, 0, y + 1.02, F - 0.02)
    d = Peca(); d.cx((0.86, 1.9, 0.05), AZUL, 0.43, 0, 0)
    for k in (-0.5, 0.35):
        d.cx((0.6, 0.6, 0.02), "4f7d98", 0.43, k, -0.03)
    d.cl(0.035, 0.05, OURO, 0.76, -0.05, -0.05, (90, 0, 0), n=7)
    lz = Peca()
    for x in (-1.65, 1.65):
        p.cx((1.06, 1.0, 0.08), MAD2, x, y + 1.35, F - 0.02); lz.cx((0.9, 0.84, 0.03), "f3dc9a", x, y + 1.35, F - 0.06)
        p.cx((0.05, 0.84, 0.04), CAL, x, y + 1.35, F - 0.08); p.cx((0.9, 0.05, 0.04), CAL, x, y + 1.35, F - 0.08); p.cx((1.2, 0.07, 0.2), MAD2, x, y + 0.83, F - 0.08)
        for s in (1, -1):
            p.cx((0.42, 0.98, 0.05), AZUL, x + s * 0.75, y + 1.35, F - 0.06)
            for k in range(4):
                p.cx((0.32, 0.035, 0.02), "4f7d98", x + s * 0.75, y + 1.05 + k * 0.2, F - 0.09)
    for z in (0.2, 1.3):
        p.cx((0.08, 0.9, 0.86), MAD2, X + 0.01, y + 1.35, z); lz.cx((0.03, 0.74, 0.7), "f3dc9a", X + 0.05, y + 1.35, z); p.cx((0.04, 0.74, 0.05), CAL, X + 0.07, y + 1.35, z)
    # telhado de barro em duas águas, com a varanda na frente
    cum, ty = y + H + 0.95, y + H
    A, B = m + 1.85, m
    g = math.degrees(math.atan2(cum - ty + 0.05, T + 0.3 - m))
    c = (T + 0.3 - m) / math.cos(math.radians(g))
    for s in (1, -1):
        for i in range(13):
            p.cx((0.44, 0.07, c), ("b0563a", "a34c33", "bc6244")[i % 3], -2.64 + i * 0.44, (cum + ty) / 2 + 0.05 + i % 2 * 0.03, m + s * (T + 0.3 - m) / 2, (s * g, 0, 0), v=0.04)
    for s in (1, -1):
        p.prisma([(-(T - F) / 2, 0), ((T - F) / 2, 0), (0, 0.85)], 0.1, CAL, s * X, ty - 0.02, m, (0, 90, 0))
    p.cx((5.8, 0.12, 0.24), "8f4029", 0, cum + 0.08, m)
    for i in range(13):
        p.cx((0.44, 0.05, 1.45), ("b0563a", "a34c33", "bc6244")[i % 3], -2.64 + i * 0.44, 2.4 + i % 2 * 0.03, -1.55, (-14, 0, 0), v=0.04)
    for x in (-2.5, -0.85, 0.85, 2.5):
        p.cx((0.12, 1.85, 0.12), CAL, x, y + 0.92, -2.0)
    p.cx((5.3, 0.12, 0.12), CAL, 0, y + 1.83, -2.0)
    for s in (1, -1):
        for k in (0.35, 0.75):
            p.cx((1.6, 0.07, 0.06), CAL, s * 1.68, y + k, -2.0)
    for k in range(2):
        p.cx((1.4, 0.15 * (2 - k) / 2 + 0.01, 0.3), CONC, 0, 0.075 * (2 - k) / 2, -2.3 - k * 0.28)
    # vida: banco comprido, botas, chaminé
    p.cx((1.5, 0.06, 0.34), MAD, 1.65, y + 0.45, -1.2, v=0.04)
    for x in (1.05, 2.25):
        p.cx((0.08, 0.44, 0.3), MAD2, x, y + 0.22, -1.2)
    for i in range(3):
        for s in (0, 0.13):
            p.cl(0.055, 0.26, (COURO, OURO, "3f6b52")[i], -2.2 + i * 0.4 + s, y + 0.17, -1.15, n=7); p.cx((0.1, 0.08, 0.2), (COURO, OURO, "3f6b52")[i], -2.2 + i * 0.4 + s, y + 0.06, -1.2)
    p.cx((0.5, 1.0, 0.5), TIJ, -1.5, cum - 0.05, m + 0.9, v=0.04); p.cx((0.6, 0.1, 0.6), CAL, -1.5, cum + 0.48, m + 0.9)
    p.cx((1.7, 0.36, 0.06), CAL, 0, 2.5, -2.22, (-4, 0, 0)); q.letras("EQUIPE", 0, 0, 0.038, 1.35, 0.6, m0=Matrix.Translation((0, 2.5, -2.22)) @ FRENTE)
    return {"corpo": p, "porta": (d, (-0.43, y + 0.98, F - 0.07)), "janelas": lz, "letreiro": q}


def painel():
    """Painel de controle de ponteiro e lampadinha. Nada de tela."""
    p, q = Peca(), Peca()
    p.cx((2.3, 0.12, 0.95), CONC, 0, 0.06, 0, q=0.02); p.cx((2.1, 0.7, 0.6), VAGUA, 0, 0.47, 0.08, q=0.03)
    p.prisma([(-0.36, 0.8), (0.38, 0.8), (0.38, 1.08), (0.3, 1.08), (-0.36, 0.9)], 2.14, CREME2, 0, 0, 0.0, (0, -90, 0))
    p.cx((2.14, 1.0, 0.24), VAGUA, 0, 1.56, 0.26, q=0.03); p.cx((1.98, 0.84, 0.04), CREME2, 0, 1.56, 0.13); p.cx((2.24, 0.07, 0.42), OXI, 0, 2.09, 0.22, q=0.015)
    r = {"corpo": p}
    for i in range(3):      # relógios grandes, com ponteiro solto
        x = 0.64 - i * 0.64
        p.cl(0.25, 0.06, ACO, x, 1.66, 0.1, (90, 0, 0), n=16); p.cl(0.21, 0.07, CAL2, x, 1.66, 0.098, (90, 0, 0), n=16)
        for k in range(7):
            a = math.radians(-30 + k * 40); p.cx((0.045, 0.014, 0.01), OXI if k < 2 else COURO, x + math.cos(a) * 0.17, 1.66 + math.sin(a) * 0.17, 0.06, (0, 0, math.degrees(a)))
        t = Peca(); t.prisma([(-0.012, -0.04), (0.012, -0.04), (0.004, 0.16), (-0.004, 0.16)], 0.012, OXI, 0, 0, 0); t.cl(0.025, 0.03, COURO, 0, 0, 0, (90, 0, 0), n=8)
        r["ponteiro_%d" % (i + 1)] = (t, (x, 1.66, 0.05))
    for i in range(6):      # uma lâmpada por setor
        x = 0.8 - i * 0.32
        p.cl(0.06, 0.03, ACO, x, 1.27, 0.1, (90, 0, 0), n=10); p.cx((0.2, 0.05, 0.02), CAL, x, 1.18, 0.105)
        l = Peca(); l.bola((0.045, 0.045, 0.035), "2e9e63", 0, 0, 0); r["luz_%d" % (i + 1)] = (l, (x, 1.27, 0.075))
    g = math.degrees(math.atan2(0.18, 0.66))
    na = lambda x, d, h: (x, 0.9 + (d + 0.36) * 0.273 + h, d)
    for i in range(4):      # alavancas e botões na mesa
        x = 0.78 - i * 0.3
        p.cx((0.07, 0.02, 0.24), ACO, *na(x, -0.08, 0.01), (-g, 0, 0)); p.cano(na(x, -0.08, 0), na(x, -0.12 + i % 2 * 0.12, 0.18), 0.014, CLARO, n=5); p.bola(0.035, (OXI, OURO, OXI, VERDE)[i], *na(x, -0.12 + i % 2 * 0.12, 0.19))
    for i in range(6):
        p.cl(0.035, 0.04, (OXI, OURO, VERDE)[i % 3], *na(-0.5 - i % 3 * 0.16, -0.18 + i // 3 * 0.17, 0.02), (-g, 0, 0), n=8)
    p.cx((0.3, 0.012, 0.22), CAL2, *na(-0.18, 0.13, 0.012), (-g, 6, 0))      # prancheta
    for s in (1, -1):
        p.cx((0.8, 0.5, 0.02), "7fae9d", s * 0.5, 0.45, -0.225); p.cl(0.02, 0.05, OURO, s * 0.16, 0.5, -0.24, (90, 0, 0), n=6)
    curva(p, [(1.0, 1.9, 0.3), (1.12, 1.9, 0.3), (1.12, 0.1, 0.3)], 0.035, ACO, FOSCO)
    p.cx((1.2, 0.27, 0.05), CAL, 0, 2.27, 0.16); q.letras("PAINEL", 0, 0, 0.034, 0.95, 0.4, m0=Matrix.Translation((0, 2.27, 0.16)) @ FRENTE)
    r["letreiro"] = q
    return r


ITENS = {"lavoura_%d" % n: (lambda n=n: lavoura(n)) for n in range(1, 6)}
ITENS.update({f.__name__: f for f in (plantas_milho, plantas_soja, plantas_amendoim)})
ITENS.update({"tanque_%d" % n: (lambda n=n: viveiro(n)) for n in range(1, 6)})
ITENS.update({"galinheiro_%d" % n: (lambda n=n: galinheiro(n)) for n in range(2, 6)})
ITENS.update({f.__name__: f for f in (palete, palete_filmado, conteiner, saca_milho, saca_soja, saca_amendoim, caixa_peixe, casa_equipe, painel)})
if __name__ == "__main__":
    roda_tudo(ITENS)
