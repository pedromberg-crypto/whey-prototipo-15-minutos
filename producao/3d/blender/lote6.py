"""Lote 6: a moradia da vaca, 5 níveis. Baia 3 x 3, curral 6 x 6, curral grande 8 x 8, estábulo 9 x 9 e galpão leiteiro 10 x 10.
Uso: blender -b --factory-startup -t 4 -P producao/3d/blender/lote6.py -- [nome ou família ...]"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.dont_write_bytecode = True
from maq import *
VIDRO = "bcd6dc"

LADO_M = (3, 6, 8, 9, 10)
SAIDA_X = (0, -0.5, -0.5, 0, -0.5)      # meio do metro por onde o leite sai, em -z
RACAO, LEITE_CANO = "9fae4a", "f1c84b"
COCHO_Z, VACA_Z = 0.95, 2.4      # corredor no meio: cocho dos dois lados e a vaca atrás dele


def vacas(n):
    """Onde ficam as vacas que aparecem: x, y, z e giro. A vaca sem giro olha para -z."""
    if n == 1:
        return [(0, 0.05, 0.35, 0)]
    if n == 2:
        return [(x, 0.05, 0.15, 0) for x in (-1.95, -0.65, 0.65, 1.95)]
    xs = {3: (-2.5, 0, 2.5), 4: (-3.15, -1.05, 1.05, 3.15), 5: (-3.6, -1.8, 0, 1.8, 3.6)}[n]
    return [(x, 0.05, s * VACA_Z, 0 if s > 0 else 180) for s in (-1, 1) for x in xs]


def palha(p, x, z, n=5, r=0.5):
    for _ in range(n):
        p.cx((0.32, 0.012, 0.03), (PALHA, PALHA2)[rnd.random() > 0.5], x + rr(-r, r), 0.075, z + rr(-r, r), (0, rr(0, 180), 0))


def fardo(p, x, y, z, g=0):
    p.cx((0.8, 0.4, 0.45), PALHA2, x, y + 0.2, z, (0, g, 0), v=0.07)
    m = Matrix.Rotation(math.radians(g), 3, "Y")
    for d in (-0.2, 0.2):
        v = m @ Vector((d, 0, 0)); p.cx((0.03, 0.41, 0.46), OXI, x + v.x, y + 0.2, z + v.z, (0, g, 0))


def cocho(p, n, x, z, l):
    """Devolve a ração, que é parte solta: a origem fica no fundo, para baixar pela escala em y."""
    if n == 1:
        p.cx((l, 0.08, 0.5), MAD2, x, 0.2, z)
        for s in (0.24, -0.24):
            p.cx((l, 0.36, 0.06), MAD, x, 0.36, z + s, (s * 40, 0, 0), v=0.03)
        for d in (l / 2 - 0.03, 0.03 - l / 2):
            p.cx((0.07, 0.5, 0.56), MAD2, x + d, 0.28, z)
    else:
        c, b = ((VAGUA, CAL), (AZUL, AZUL2), ("c9c4b6", GALV), (INOX, VAGUA))[n - 2]
        p.cx((l, 0.42, 0.5), c, x, 0.26, z, mat=METAL if n == 5 else FOSCO)
        for s in (0.25, -0.25):
            p.cx((l + 0.06, 0.07, 0.06), b, x, 0.49, z + s)
        for d in (l / 2, -l / 2):
            p.cx((0.06, 0.07, 0.56), b, x + d, 0.49, z)
    q = Peca()
    q.cx((l - 0.14, 0.24, 0.38), RACAO, 0, 0.12, 0, v=0.02)
    for i in range(int(l / 0.35)):
        q.cx((0.2, 0.05, 0.16), ("b3bf5c", "8a9a3c")[i % 2], -l / 2 + 0.22 + i * 0.35, 0.25, rr(-0.08, 0.08), (rr(-12, 12), rr(0, 90), rr(-12, 12)))
    return q, (x, 0.3, z)


def teteira(p, x, z, s, alto):
    """Desce da linha de leite até o úbere. s = lado para onde fica a vaca."""
    curva(p, [(x + 0.42, alto, z), (x + 0.42, 0.75, z), (x + 0.2, 0.42, z + s * 0.45)], 0.022, PRETO, FOSCO, 5)
    p.cl(0.07, 0.09, GALV, x + 0.14, 0.43, z + s * 0.55, n=8)


def cerca(p, n, M, vao=None):
    """Cerca em volta. vao = (de, até) em z, aberto no lado +x para a porteira."""
    cor = (MAD2, CAL, ACO)[n - 1]
    k = max(1, round(2 * M / 1.6))
    pts = [-M + 2 * M / k * i for i in range(k + 1)]
    def poste_(x, z):
        if n < 3:
            p.cx((0.14, 1.36, 0.14), cor, x, 0.68, z, (rr(-2, 2) if n == 1 else 0, 0, rr(-2, 2) if n == 1 else 0), v=0.03)
        else:
            p.cl(0.06, 1.3, cor, x, 0.65, z, n=7); p.cl(0.08, 0.05, VAGUA, x, 1.31, z, n=7)
    for a in pts:
        poste_(a, M); poste_(a, -M)
    for a in pts[1:-1]:
        poste_(-M, a)
        if not vao or not vao[0] - 0.3 < a < vao[1] + 0.3:
            poste_(M, a)
    if vao:
        poste_(M, vao[0]); poste_(M, vao[1])
    trechos = [((0, M), (2 * M, 0)), ((0, -M), (2 * M, 0)), ((-M, 0), (0, 2 * M))] + ([((M, (-M + vao[0]) / 2), (0, vao[0] + M)), ((M, (M + vao[1]) / 2), (0, M - vao[1]))] if vao else [((M, 0), (0, 2 * M))])
    for y in ((0.5, 1.0) if n == 1 else (0.4, 0.75, 1.1)):
        for (x, z), (lx, lz) in trechos:
            if n < 3:
                t = rr(-0.8, 0.8) if n == 1 else 0
                p.cx((lx, 0.13, 0.05) if lx else (0.05, 0.13, lz), cor if n == 2 else MAD, x, y, z, (0, 0, t) if lx else (t, 0, 0), v=0.03)
            else:
                p.cano((x - lx / 2, y, z - lz / 2), (x + lx / 2, y, z + lz / 2), 0.032, GALV, METAL, 6)


def porteira(n, l, alt=1.1):
    """Abre girando no eixo y. A dobradiça é a origem e a folha corre para +z."""
    p, c = Peca(), (MAD, CAL, GALV, VAGUA, BRANCO)[n - 1]
    for k in range(4):
        p.cx((0.05, 0.11, l), c, 0, 0.25 + k * (alt - 0.3) / 3, l / 2, v=0.03)
    for z in (0.05, l - 0.05):
        p.cx((0.07, alt - 0.05, 0.09), c, 0, 0.14 + (alt - 0.05) / 2, z)
    p.cano((0.03, 0.27, 0.08), (0.03, alt - 0.06, l - 0.08), 0.028, OXI if n < 4 else ACO, n=5)
    p.cx((0.12, 0.06, 0.16), ACO, 0, alt - 0.25, l - 0.03)
    return p


def telhado(W, D, y, sobe, c1, c2, empena=None, passo=0.6, claro=()):
    """Duas águas, com a cumeeira no x. É parte solta: o jogo pode esconder para mostrar as vacas."""
    p = Peca()
    h, g = D / 2, math.degrees(math.atan2(sobe, D / 2))
    k = round(W / passo)
    for s in (1, -1):
        for i in range(k):
            c = "f1e6b8" if i in claro else c1 if i % 2 else c2
            p.cx((W / k + 0.01, 0.05, math.hypot(h, sobe)), c, -W / 2 + W / k * (i + 0.5), y + sobe / 2 + i % 2 * 0.03, s * h / 2, (s * g, 0, 0), v=0.03)
    if empena:
        for s in (1, -1):
            p.prisma([(-h + 0.25, 0), (h - 0.25, 0), (0, sobe - 0.12)], 0.08, empena, s * (W / 2 - 0.14), y, 0, (0, 90, 0))
    for s in (1, -1):
        p.cx((W, 0.1, 0.06), CAL if empena else ACO, 0, y - 0.02, s * (h - 0.03))
    return p, y + sobe


def placa(p, n, x, y, z, l=2.6):
    """CURRAL em cima e, embaixo, a tábua lisa onde o jogo escreve o total de vacas."""
    aro = ARO[n - 1]
    p.cx((l + 0.14, 0.66, 0.07), aro, x, y, z); p.cx((l, 0.52, 0.04), CAL, x, y, z - 0.03)
    p.cx((l * 0.72, 0.36, 0.07), aro, x, y - 0.52, z); p.cx((l * 0.68, 0.28, 0.04), VAGUA, x, y - 0.52, z - 0.03)
    q = Peca()
    q.letras("CURRAL", 0, 0, 0.056, l * 0.74, (1.0, 0.6, 0.4, 0.3, 0.3)[n - 1], m0=Matrix.Translation((x, y, z)) @ FRENTE)
    return q


def saida_leite(p, W, x):
    p.cl(0.14, 0.4, CLARO, x, 0.35, -(W / 2 - 0.21), (90, 0, 0), n=10); p.cl(0.2, 0.08, LEITE_CANO, x, 0.35, -(W / 2 - 0.05), (90, 0, 0), n=12); p.cl(0.11, 0.02, "142b38", x, 0.35, -(W / 2 - 0.001), (90, 0, 0), n=10)


def bebedouro(p, x, z, l=0.9, cor=CONC):
    """Tina de água com boia."""
    p.cx((l, 0.5, 0.55), cor, x, 0.27, z); p.cx((l - 0.14, 0.02, 0.41), "4aa3cf", x, 0.53, z); p.bola(0.05, OXI, x + l * 0.25, 0.55, z)


def curral_1():
    """Baia individual: a primeira cobertura da vaca. Cocho, vaca e saída no mesmo lugar do cercado atual."""
    p, partes, W = Peca(), {}, 3
    p.cx((2.96, 0.05, 2.96), "8f5f40", 0, 0.025, 0)
    for i in range(7):
        p.cx((2.2, 0.025, 0.24), MAD, 0, 0.055, -0.35 + i * 0.255, (0, rr(-0.6, 0.6), 0), v=0.06)
    palha(p, 0, 0.5, 16, 0.9)
    cerca(p, 1, 1.4)
    partes["racao"] = cocho(p, 1, 0, -1.03, 1.5)
    for x in (-1.38, 1.38):      # meia-água sobre a vaca
        p.cx((0.13, 2.35, 0.13), MAD2, x, 1.17, 1.36, (0, 0, rr(-1, 1))); p.cx((0.13, 2.7, 0.13), MAD2, x, 1.35, -0.45, (0, 0, rr(-1, 1)))
        p.cano((x, 1.95, -0.45), (x, 2.55, 0.15), 0.04, MAD2, n=5)
    p.cx((2.95, 0.11, 0.11), MAD2, 0, 2.68, -0.45); p.cx((2.95, 0.11, 0.11), MAD2, 0, 2.34, 1.36)
    q = Peca()
    for i in range(6):
        q.cx((0.52, 0.04, 2.5), FERR if i in (1, 4) else ZINCO, -1.3 + i * 0.52, 2.6 + i % 2 * 0.03, 0.32, (10.6, 0, 0), v=0.04)
    for x in (-0.6, 0.7):
        q.cx((0.3, 0.1, 0.26), TIJ, x, 2.63, 0.5, (10, 15, 0))
    partes["telhado"] = q
    for k in range(3):      # fundo de tábua, para dar abrigo
        p.cx((2.7, 0.24, 0.05), (MAD, MAD3)[k % 2], 0, 1.35 + k * 0.29, 1.4, (0, 0, rr(-0.8, 0.8)), v=0.05)
    p.torno([(0.13, 0, ZINCO), (0.17, 0.3, ZINCO), (0.15, 0.3, "4aa3cf"), (0.02, 0.29, "4aa3cf")], -1.08, 0.05, -1.05, n=10)
    # leite: do latão para a saída
    p.torno([(0.16, 0, ZINCO), (0.17, 0.3, OXI), (0.17, 0.36, ZINCO), (0.17, 0.45, ZINCO), (0.1, 0.56, ZINCO), (0.1, 0.62, CINZA2), (0.13, 0.62, CINZA2), (0.13, 0.66, CINZA2)], 1.05, 0.05, 0.95, n=10)
    p.cx((0.16, 0.44, 0.4), VAGUA, 1.22, 0.82, 0.45, (0, 0, 2)); p.cx((0.26, 0.04, 0.5), ZINCO, 1.22, 1.07, 0.45, (0, 0, -8))
    curva(p, [(1.2, 0.65, 0.45), (1.2, 0.35, 0.45), (1.2, 0.35, -1.28), (0, 0.35, -1.28)], 0.05, LEITE_CANO, FOSCO, 6)
    curva(p, [(1.12, 0.75, 0.45), (0.75, 0.3, 0.5), (0.2, 0.42, 0.52)], 0.026, PRETO, FOSCO, 5); p.cl(0.08, 0.1, GALV, 0.12, 0.44, 0.52, n=8)
    saida_leite(p, W, 0)
    return {"corpo": p, **partes, "letreiro": letreiro(p, 1, "CURRAL", 1.47, 0.76, -0.6, 0.95, 0.26), "lampada": lampada(p, 1, 1.4, -1.4, 2.5)}


def curral_2():
    """Curral aberto de tábua caiada, com rancho no fundo e um cocho comprido."""
    p, partes, W = Peca(), {}, 6
    p.cx((5.94, 0.05, 5.94), "a8714c", 0, 0.025, 0)
    for i in range(12):      # chão batido, manchado
        p.cl(rr(0.3, 0.7), 0.012, ("9a6442", "b57d55")[i % 2], rr(-2.1, 2.1), 0.052, rr(-2.1, 2.1), n=8)
    palha(p, 0, 1.6, 26, 1.3); palha(p, -1.2, 1.7, 10, 0.8)
    cerca(p, 2, 2.88, (1.0, 2.3)); partes["porteira"] = (porteira(2, 1.16), (2.88, 0, 1.07))
    for i, x in enumerate((-1.3, 1.3)):
        partes["racao_%d" % (i + 1)] = cocho(p, 2, x, -1.22, 2.5)
    # rancho: meia-água de telha, aberta na frente
    for x in (-2.7, 0, 2.7):
        p.cx((0.14, 2.9, 0.14), CAL, x, 1.45, -0.15); p.cx((0.14, 2.4, 0.14), CAL, x, 1.2, 2.72)
        p.cano((x, 2.1, -0.15), (x, 2.7, 0.45), 0.045, CAL, n=5); p.cx((0.1, 0.12, 2.95), CAL, x, 2.64, 1.28, (9.9, 0, 0))
    p.cx((5.6, 0.13, 0.13), CAL, 0, 2.88, -0.15); p.cx((5.6, 0.13, 0.13), CAL, 0, 2.38, 2.72)
    q = Peca()
    for i in range(12):
        q.cx((0.49, 0.06, 3.5), (OXI, "9a4030", "a34c33")[i % 3], -2.68 + i * 0.4875, 2.76 + i % 2 * 0.03, 1.22, (9.9, 0, 0), v=0.03)
    partes["telhado"] = q
    for i in range(12):
        p.cx((0.44, 1.05, 0.05), VAGUA, -2.53 + i * 0.46, 1.72, 2.8, v=0.05)
    # leite: linha amarela atrás do cocho, latões e a saída
    p.cx((0.34, 0.6, 0.5), VAGUA, 2.35, 0.9, -2.2); p.cx((0.42, 0.05, 0.58), CAL, 2.35, 1.22, -2.2); mostrador(p, 2.54, 0.95, -2.2, 0.13, CAL); p.cx((0.08, 0.6, 0.08), CAL, 2.35, 0.32, -2.2)
    for x in (1.75, 1.35):
        p.torno([(0.17, 0, ZINCO), (0.18, 0.32, OXI), (0.18, 0.38, ZINCO), (0.18, 0.5, ZINCO), (0.1, 0.62, ZINCO), (0.1, 0.68, CINZA2), (0.14, 0.68, CINZA2), (0.14, 0.72, CINZA2)], x, 0.05, -2.4, n=10)
    curva(p, [(2.35, 0.62, -2.2), (2.35, 0.35, -2.2), (0.9, 0.35, -2.05), (-0.5, 0.35, -2.05), (-0.5, 0.35, -2.7)], 0.05, LEITE_CANO, FOSCO, 6)
    p.cano((-2.6, 2.2, 0.75), (2.6, 2.2, 0.75), 0.035, LEITE_CANO); curva(p, [(2.55, 2.2, 0.75), (2.55, 2.2, -0.6), (2.55, 1.05, -2.0)], 0.035, LEITE_CANO, FOSCO, 5)
    for x, _, z, _ in vacas(2):
        teteira(p, x, 0.75, -1, 2.2)
    bebedouro(p, -2.2, -2.35, 0.95, TIJ); fardo(p, -2.25, 0.05, 2.4, 6); fardo(p, -2.2, 0.45, 2.4, -8)
    for x in (-0.9, 0.9):
        p.cx((0.11, 2.9, 0.11), CAL, x + 0.7, 1.45, -2.84)
    saida_leite(p, W, -0.5)
    return {"corpo": p, **partes, "letreiro": placa(p, 2, 0.7, 2.55, -2.86, 2.1), "lampada": lampada(p, 2, 2.86, -2.86, 2.7)}


def _miolo(p, n, W, partes):
    """Do nível 3 em diante: corredor no meio, cocho dos dois lados, divisória de cano e linha de leite."""
    M, xs = W / 2, sorted({v[0] for v in vacas(n)})
    d = xs[1] - xs[0]
    l = xs[-1] - xs[0] + d * 0.86
    p.cx((W - 0.3, 0.02, 1.34), "cfc9ba" if n < 5 else "dfe3e0", 0, 0.06, 0)
    r = 0
    for s in (-1, 1):
        for k in range(2):
            r += 1; partes["racao_%d" % r] = cocho(p, n, (k - 0.5) * l / 2, s * COCHO_Z, l / 2 - 0.04)
        for x in xs:      # cama
            p.cx((d * 0.8, 0.025, 2.1), {3: "a8884e", 4: "3d4a48", 5: "3f6b52"}[n], x, 0.06, s * VACA_Z)
        for i in range(len(xs) + 1):      # divisória
            x = xs[0] - d / 2 + i * d
            if abs(x) > M - 0.25:
                continue
            c = GALV if n < 5 else INOX
            p.tubo([(x, 0.05, s * 1.35), (x, 1.15, s * 1.35), (x, 1.15, s * 2.7), (x, 0.55, s * 3.0), (x, 0.55, s * 1.35)], 0.028, c, METAL, 5)
        p.cano((xs[0] - d * 0.45, 1.2, s * 1.35), (xs[-1] + d * 0.45, 1.2, s * 1.35), 0.03, GALV if n < 5 else INOX, METAL, 5)
        zl, alto = s * 3.35, 2.15
        p.cano((-M + 0.35, alto, zl), (M - 0.35, alto, zl), 0.045 if n < 5 else 0.055, LEITE_CANO)
        for x in xs:
            teteira(p, x, zl, -s, alto)
    a = -M + 0.35      # as duas linhas se juntam e descem na saída
    curva(p, [(a, 2.15, 3.35), (a, 2.15, -3.35), (a, 0.35, -3.35), (a, 0.35, -M + 0.4), (SAIDA_X[n - 1], 0.35, -M + 0.4)], 0.05, LEITE_CANO, FOSCO, 6)
    saida_leite(p, W, SAIDA_X[n - 1])


def curral_3():
    """Curral grande de cano e chapa, com telhado de zinco sobre o corredor."""
    p, partes, W = Peca(), {}, 8
    p.cx((7.94, 0.05, 7.94), CONC, 0, 0.025, 0)
    for i in range(5):
        for s in (1, -1):
            p.cx((7.4, 0.012, 0.03), "a59f91", 0, 0.052, s * (1.5 + i * 0.5))
    cerca(p, 3, 3.86, (-0.68, 0.68)); partes["porteira"] = (porteira(3, 1.24), (3.86, 0, -0.62))
    _miolo(p, 3, W, partes); palha(p, 0, 2.4, 20, 1.6); palha(p, 0, -2.4, 20, 1.6)
    for x in (-3.7, 0, 3.7):
        for s in (1, -1):
            p.cx((0.12, 2.9, 0.12), ACO, x if x else 1.25, 1.45, s * 2.95)
        p.cx((0.1, 0.12, 5.9), ACO, x if x else 1.25, 2.86, 0)
        p.cx((0.08, 0.95, 0.08), ACO, x if x else 1.25, 3.35, 0)
    t, cum = telhado(7.9, 6.5, 2.93, 0.98, ZINCO, "b7beb9", None, 0.66, (5, 6))
    for i in (2, 9):
        for s in (1,):
            t.cx((0.6, 0.02, 1.4), FERR, -3.95 + 7.9 / 12 * (i + 0.5), 3.54, s * 1.35, (16.8, 0, 0))
    t.cx((7.9, 0.07, 0.34), ACO, 0, cum + 0.05, 0); partes["telhado"] = t
    bebedouro(p, -2.9, -3.45, 1.0); bebedouro(p, -2.9, 3.45, 1.0)
    motor(p, 3.1, 0.25, -3.45, 0.16, 0.4, cor=VERDE); p.cx((0.3, 0.6, 0.45), VAGUA, 2.55, 0.65, -3.5); mostrador(p, 2.71, 0.72, -3.5, 0.11, ACO)
    curva(p, [(2.55, 0.95, -3.5), (2.55, 2.15, -3.5), (2.55, 2.15, -3.35)], 0.04, LEITE_CANO, FOSCO, 5)
    fardo(p, 3.2, 0.05, 3.4, 90); fardo(p, 2.7, 0.05, 3.45, 84); fardo(p, 2.95, 0.45, 3.42, 90)
    for x in (-0.25, 1.85):
        p.cx((0.1, 2.75, 0.1), ACO, x, 1.37, -3.86)
    return {"corpo": p, **partes, "letreiro": placa(p, 3, 0.8, 2.42, -3.88, 2.3), "lampada": lampada(p, 3, 3.86, -3.86, 2.7)}


def _meia_parede(p, n, M, vao, alt):
    """Parede baixa: quem passa enxerga as vacas."""
    c = {4: OXI, 5: BRANCO}[n]
    for (x, z), (lx, lz) in (((0, M), (2 * M, 0)), ((0, -M), (2 * M, 0)), ((-M, (M + vao) / 2), (0, M - vao)), ((-M, -(M + vao) / 2), (0, M - vao)), ((M, (M + vao) / 2), (0, M - vao)), ((M, -(M + vao) / 2), (0, M - vao))):
        L = lx or lz
        if n == 4:
            k = round(L / 0.5)
            for i in range(k):
                o = -L / 2 + L / k * (i + 0.5)
                p.cx((L / k * 0.96, alt, 0.07) if lx else (0.07, alt, L / k * 0.96), c, x + (o if lx else 0), 0.05 + alt / 2, z + (0 if lx else o), v=0.05)
        else:
            p.cx((L, alt, 0.1) if lx else (0.1, alt, L), c, x, 0.05 + alt / 2, z); p.cx((L + 0.02, 0.2, 0.12) if lx else (0.12, 0.2, L + 0.02), VAGUA, x, 0.22, z)
        p.cx((L + 0.06, 0.08, 0.15) if lx else (0.15, 0.08, L + 0.06), CAL if n == 4 else INOX, x, 0.09 + alt, z)


def curral_4():
    """Estábulo vermelho de madeira, com lanternim, lampiões e 8 baias."""
    p, partes, W, M = Peca(), {}, 9, 4.36
    p.cx((8.94, 0.05, 8.94), CONC, 0, 0.025, 0)
    _meia_parede(p, 4, M, 0.75, 1.0); _miolo(p, 4, W, partes)
    for s in (1, -1):
        partes["porteira_%d" % (1 if s > 0 else 2)] = (porteira(4, 1.4), (s * M, 0, -0.7))
        for x in (-4.36, -2.1, 2.1, 4.36):
            p.cx((0.16, 3.1, 0.16), CAL, x, 1.55, s * M)
            if abs(x) < 4:
                p.cx((0.12, 3.1, 0.12), CAL, x, 1.55, s * 1.35)
            p.cano((x, 2.5, s * M), (x, 3.05, s * (M - 0.55)), 0.045, CAL, n=5)
        for z in (-0.78, 0.78):
            p.cx((0.14, 3.1, 0.14), CAL, s * M, 1.55, z)
        p.cx((8.85, 0.14, 0.14), CAL, 0, 3.08, s * M)
    for x in (-4.36, -2.1, 2.1, 4.36):
        p.cx((0.12, 0.14, 8.7), CAL, x, 3.08, 0)
    t, cum = telhado(9.1, 9.1, 3.16, 1.75, "8f979a", "a3aaa5", OXI, 0.65)
    t.cx((3.0, 0.42, 0.8), OXI, 0, cum + 0.16, 0)      # lanternim
    for i in range(5):
        for s in (1, -1):
            t.cx((0.42, 0.24, 0.03), COURO, -1.1 + i * 0.55, cum + 0.2, s * 0.405)
    for s in (1, -1):
        t.cx((3.3, 0.05, 0.62), GALV, 0, cum + 0.5, s * 0.27, (s * 24, 0, 0)); t.cx((0.05, 1.0, 1.0), CAL, s * 4.46, 3.75, 0); t.cx((0.07, 0.84, 0.84), COURO, s * 4.46, 3.75, 0)
        for g in (45, -45):
            t.cx((0.09, 1.15, 0.08), CAL, s * 4.46, 3.75, 0, (g, 0, 0))
    t.cl(0.02, 0.6, ACO, 0, cum + 0.95, 0, n=5); t.prisma([(-0.3, 0), (0.15, 0.03), (0.32, 0.16), (0.2, 0.2), (0.12, 0.13), (-0.26, 0.14)], 0.03, COURO, 0, cum + 1.2, 0, (0, 20, 0))
    partes["telhado"] = t
    lz = Peca()
    for x in (-2.1, 2.1):
        p.cano((x, 3.0, 0), (x, 2.6, 0), 0.012, PRETO, n=4); p.cl(0.22, 0.14, VAGUA, x, 2.55, 0, rt=0.06, n=10); lz.bola(0.08, "ffe08a", x, 2.46, 0, mat=LUZ)
    partes["luz"] = lz
    for s in (1, -1):
        bebedouro(p, 0, s * 3.95, 1.1)
    p.torno([(0.38, 0.1, INOX), (0.38, 1.35, INOX), (0.12, 1.5, INOX), (0.12, 1.58, OXI)], 3.75, 0, -3.8, n=14, mat=METAL); p.cl(0.39, 0.14, VAGUA, 3.75, 1.05, -3.8, n=14)
    for k in range(3):
        fardo(p, -3.75, 0.05 + k * 0.4, 3.9, k * 5 - 5)
    return {"corpo": p, **partes, "letreiro": placa(p, 4, 0, 2.86, -4.46, 3.0), "lampada": lampada(p, 4, 3.2, -4.42, 2.75)}


def curral_5():
    """Galpão leiteiro: branco, claro e ventilado. Dez baias à vista, claraboia, ventiladores e tanque de leite."""
    p, partes, W, M = Peca(), {}, 10, 4.86
    p.cx((9.94, 0.05, 9.94), "c9ccc6", 0, 0.025, 0)
    _meia_parede(p, 5, M, 0.75, 0.85); _miolo(p, 5, W, partes)
    for s in (1, -1):
        partes["porteira_%d" % (1 if s > 0 else 2)] = (porteira(5, 1.4, 1.0), (s * M, 0, -0.7))
        for x in (-4.86, -2.7, 2.7, 4.86):
            p.cx((0.14, 3.3, 0.18), INOX, x, 1.65, s * M, mat=METAL)
        for z in (-0.8, 0.8):
            p.cx((0.14, 3.3, 0.14), INOX, s * M, 1.65, z, mat=METAL)
        p.cx((9.85, 0.18, 0.12), VAGUA, 0, 3.25, s * M)
    for x in (-4.86, -2.7, 2.7, 4.86):
        p.cx((0.1, 0.18, 9.7), INOX, x, 3.27, 0, mat=METAL)
    t, cum = telhado(10.1, 10.1, 3.36, 1.35, "dfe5e4", "c9d1d1", BRANCO, 0.72, (2, 7, 11))
    t.cx((8.6, 0.2, 0.7), VIDRO, 0, cum + 0.12, 0)      # claraboia
    for i in range(8):
        t.cx((0.07, 0.24, 0.76), INOX, -4.2 + i * 1.2, cum + 0.13, 0, mat=METAL)
    t.cx((8.8, 0.06, 0.8), VAGUA, 0, cum + 0.27, 0)
    for s in (1, -1):
        t.cx((0.1, 0.16, 8.8), VAGUA, s * 5.0, 3.42, 0)
    partes["telhado"] = t
    k = 0
    for x in (-1.8, 1.8):      # ventiladores sobre as vacas
        for s in (1, -1):
            k += 1
            p.cano((x, 3.3, s * 1.9), (x, 2.75, s * 1.9), 0.02, ACO, n=5)
            p.torno([(0.42, -0.07, BRANCO), (0.42, 0.07, BRANCO), (0.38, 0.07, ACO), (0.38, -0.07, ACO)], x, 2.45, s * 1.9, (90 - s * 18, 0, 0), n=14, fecha=True)
            v = Peca(); v.bola(0.07, VAGUA, 0, 0, 0)
            for i in range(4):
                a = i * math.pi / 2; v.cx((0.13, 0.3, 0.02), CLARO, -math.sin(a) * 0.2, math.cos(a) * 0.2, 0, (0, 0, math.degrees(a)), METAL)
            partes["ventilador_%d" % k] = (v, (x, 2.45, s * 1.9))
    lz = Peca()
    for x in (-3.4, 0, 3.4):
        p.cx((1.3, 0.06, 0.2), ACO, x, 3.12, 0); lz.cx((1.2, 0.04, 0.12), "ffe08a", x, 3.07, 0, mat=LUZ)
    partes["luz"] = lz
    # tanque de resfriar leite, deitado, no canto da frente
    p.cl(0.42, 1.7, INOX, 3.55, 0.75, -4.3, (0, 0, 90), n=18, mat=METAL)
    for d in (-0.7, 0.7):
        p.cl(0.435, 0.08, VAGUA, 3.55 + d, 0.75, -4.3, (0, 0, 90), n=18); p.cx((0.1, 0.4, 0.6), ACO, 3.55 + d, 0.22, -4.3)
    p.cl(0.14, 0.12, OXI, 3.55, 1.2, -4.3, n=10); curva(p, [(3.2, 1.1, -4.3), (3.2, 2.15, -4.3), (3.2, 2.15, -3.35)], 0.05, LEITE_CANO, FOSCO, 6)
    p.cx((0.6, 1.3, 0.35), BRANCO, 2.2, 0.7, -4.5, q=0.03); p.cx((0.62, 0.12, 0.37), VAGUA, 2.2, 1.1, -4.5, q=0.02)
    for i in range(3):
        p.cl(0.06, 0.03, (OXI, OURO, VERDE)[i], 2.03 + i * 0.17, 0.85, -4.31, (90, 0, 0), n=8)
    for s in (1, -1):
        bebedouro(p, -2.2 if s < 0 else 2.2, s * 4.35, 1.2, INOX)
    e = Peca()      # escova giratória, o luxo da vaca
    e.cl(0.17, 0.75, OURO, 0, 0, 0, n=10)
    for i in range(10):
        a = i / 10 * math.tau; e.cx((0.03, 0.72, 0.06), "e9c257", math.cos(a) * 0.18, 0, math.sin(a) * 0.18, (0, -math.degrees(a), 0))
    p.cx((0.09, 1.9, 0.09), INOX, -4.5, 0.98, 4.4, mat=METAL); p.cx((0.5, 0.08, 0.08), INOX, -4.28, 1.9, 4.4, mat=METAL); partes["escova"] = (e, (-4.08, 1.45, 4.4))
    return {"corpo": p, **partes, "letreiro": placa(p, 5, 0, 3.04, -4.95, 3.2), "lampada": lampada(p, 5, 3.75, -4.93, 2.85)}


ITENS = {f.__name__: f for f in (curral_1, curral_2, curral_3, curral_4, curral_5)}
if __name__ == "__main__":
    roda_tudo(ITENS)
