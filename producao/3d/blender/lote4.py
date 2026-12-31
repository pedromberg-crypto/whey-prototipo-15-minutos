"""Lote 4: as máquinas da fábrica, 5 níveis cada. Organizador, silo, moinho, prensa, misturador e refinadora.
Uso: blender -b --factory-startup -t 4 -P producao/3d/blender/lote4.py -- [nome ou família ...]"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.dont_write_bytecode = True
from maq import *

LADO_X = (0.93, 0.93, 0.95, 0.94, 0.94)
OVO_CORES = (CAL2, "e6c9a0", CAL2, "dcb486")


def ovo(p, x, y, z, e=1.0, cor=None, n=6):
    p.torno([(0.03, 0, cor or CAL2), (0.045, 0.035, cor or CAL2), (0.036, 0.08, cor or CAL2), (0.012, 0.108, cor or CAL2)], x, y, z, n=n, e=e)


def bandeja(p, x, y, z, nx=4, nz=3, g=0):
    """Cartela de ovos."""
    p.cx((nx * 0.12, 0.04, nz * 0.12), "9a9184", x, y + 0.02, z, (0, g, 0), v=0.06)
    for i in range(nx):
        for k in range(nz):
            ovo(p, x + (i - (nx - 1) / 2) * 0.12, y + 0.03, z + (k - (nz - 1) / 2) * 0.12, 1, OVO_CORES[(i * 2 + k) % 4], 5)


def organizador(n):
    """Recebe o ovo solto e devolve na cartela, separado por cor e tamanho."""
    p, partes = Peca(), {}
    cor, cor2 = OURO2, OXI
    y = paredes(p, n, chao(p, n, 2, 2), 1.02, cor, cor2)
    boca(p, n, 1, lambda p, x, y, z: [ovo(p, x + d, y, z - 0.02, 1.2, c) for d, c in ((-0.14, CAL2), (0.0, "dcb486"), (0.15, CAL2))])
    boca(p, n, -1, lambda p, x, y, z: bandeja(p, x, y, z - 0.02, 4, 1))
    if n == 1:      # bancada com cesto, vela de olhar ovo e cartelas
        p.torno([(0.2, 0, PALHA), (0.3, 0.12, PALHA2), (0.33, 0.24, PALHA), (0.29, 0.24, PALHA2), (0.24, 0.16, PALHA)], -0.45, y, 0.42, n=11, trama=PALHA2)
        for i in range(9):
            a = i * 2.4
            ovo(p, -0.45 + math.cos(a) * 0.065 * math.sqrt(i), y + 0.17 + (0.05 if i < 4 else 0), 0.42 + math.sin(a) * 0.065 * math.sqrt(i), 1.15, OVO_CORES[i % 4])
        bandeja(p, 0.4, y, 0.4, 5, 4); bandeja(p, 0.35, y, -0.35, 5, 3, 4)
        for i in range(4):
            p.cx((0.6, 0.035, 0.42), "9a9184", -0.45, y + 0.02 + i * 0.045, -0.42, (0, rr(-6, 6), 0), v=0.08)
        for x in (-0.84, 0.84):
            p.cx((0.09, 1.2, 0.09), MAD2, x, y + 0.6, 0.0)
        p.cx((1.8, 0.1, 0.1), MAD2, 0, y + 1.2, 0)
        for x, c in ((-0.4, OXI), (0.35, VAGUA)):
            p.cano((x, y + 1.18, 0), (x, y + 0.95, 0), 0.01, PRETO, n=4); p.cl(0.2, 0.14, c, x, y + 0.9, 0, rt=0.05, n=10); p.bola(0.055, "ffe08a", x, y + 0.83, 0, mat=LUZ)
    elif n == 2:      # trilhos inclinados: o ovo rola e cai pelo tamanho
        for x in (-0.82, 0.82):
            p.cx((0.1, 1.0, 0.1), CAL, x, y + 0.5, 0.75); p.cx((0.1, 0.5, 0.1), CAL, x, y + 0.25, -0.35)
        p.cx((1.74, 0.08, 0.09), CAL, 0, y + 0.95, 0.75); p.cx((1.74, 0.08, 0.09), CAL, 0, y + 0.47, -0.35)
        for i in range(5):
            x = -0.66 + i * 0.33
            for s in (-1, 1):
                p.cano((x + s * 0.045 * (1 + i * 0.12), y + 1.02, 0.8), (x + s * 0.045 * (1 + i * 0.12), y + 0.49, -0.42), 0.014, MAD, n=4)
            for k in range(4):
                t = 0.1 + k * 0.23 + i % 2 * 0.08
                ovo(p, x, y + 1.02 - 0.53 * t, 0.8 - 1.22 * t, 1.0, OVO_CORES[(i + k) % 4], 5)
        p.cx((1.7, 0.2, 0.34), MAD, 0, y + 0.1, -0.66, v=0.04)
        for i in range(5):
            bandeja(p, -0.66 + i * 0.33, y + 0.19, -0.66, 2, 2)
        moega(p, 0, y + 0.98, 0.72, 0.6, 0.35, cor, CAL2, CAL)
    elif n == 3:      # esteira com rolete e escova
        for f in (-0.4, 0.4):
            p.cx((0.06, 0.24, 1.7), ACO, f, y + 0.3, 0)
        p.cx((0.76, 0.05, 1.62), PRETO, 0, y + 0.36, 0)
        for z in (-0.8, 0.8):
            p.cl(0.1, 0.8, GALV, 0, y + 0.32, z, (0, 0, 90), n=10, mat=METAL)
        for i in range(4):
            for k in range(3):
                ovo(p, -0.22 + k * 0.22, y + 0.385, -0.62 + i * 0.36 + k % 2 * 0.1, 1.15, OVO_CORES[(i + k) % 4])
        for x in (-0.47, 0.47):
            p.cx((0.08, 0.95, 0.12), ACO, x, y + 0.47, 0.25)
        p.cx((1.02, 0.1, 0.14), cor, 0, y + 0.95, 0.25)
        r = Peca(); r.cl(0.14, 0.82, "d8c69a", 0, 0, 0, (0, 0, 90), n=10); r.cl(0.03, 0.98, ACO, 0, 0, 0, (0, 0, 90), n=6)
        for i in range(5):
            a = i / 5 * math.tau
            r.cx((0.8, 0.05, 0.03), PALHA, 0, math.cos(a) * 0.14, math.sin(a) * 0.14, (math.degrees(a), 0, 0))
        partes["escova"] = (r, (0, y + 0.66, 0.25))
        motor(p, 0.68, y + 0.17, 0.25, 0.13, 0.34)
        bandeja(p, -0.68, y, -0.3, 2, 5); bandeja(p, -0.68, y, 0.45, 2, 4)
    elif n == 4:      # classificador: tambor de crivo e quatro calhas
        for z in (-0.72, 0.72):
            p.cx((1.3, 0.08, 0.09), INOX, -0.05, y + 0.62, z, mat=METAL)
            for x in (-0.66, 0.56):
                p.cx((0.08, 0.64, 0.08), INOX, x, y + 0.32, z, mat=METAL)
        r = Peca()
        for k in range(5):
            r.torno([(0.36, -0.03, INOX), (0.36, 0.03, INOX), (0.31, 0.03, INOX), (0.31, -0.03, INOX)], 0, 0, -0.62 + k * 0.31, (90, 0, 0), n=12, fecha=True, mat=METAL)
        for i in range(12):
            a = i / 12 * math.tau
            r.cx((0.03, 0.03, 1.3), OXI if i % 3 == 0 else INOX, math.cos(a) * 0.34, math.sin(a) * 0.34, 0, mat=METAL)
        r.cl(0.04, 1.5, ACO, 0, 0, 0, (90, 0, 0), n=8)
        partes["tambor"] = (r, (-0.05, y + 0.72, 0))
        for i in range(4):
            z = -0.54 + i * 0.36
            p.cx((0.5, 0.03, 0.28), CREME2, 0.62, y + 0.3, z, (0, 0, -24)); bandeja(p, 0.72, y, z, 2, 2)
            p.cx((0.06, 0.12, 0.2), (OXI, OURO, VAGUA, AZUL)[i], 0.42, y + 0.5, z)
        p.cx((0.3, 0.4, 0.4), cor2, -0.6, y + 0.2, 0.0, q=0.03)
    else:      # cabine clara com braço de ventosas
        p.cx((1.7, 0.1, 0.8), INOX, 0, y + 0.18, -0.1, mat=METAL)
        for i in range(3):
            bandeja(p, -0.55 + i * 0.55, y + 0.23, -0.1, 4, 4)
        for x in (-0.86, 0.86):
            p.cx((0.12, 1.25, 0.9), BRANCO, x, y + 0.62, -0.1, q=0.03)
        p.cx((1.84, 0.34, 0.96), BRANCO, 0, y + 1.4, -0.1, q=0.05); p.cx((1.86, 0.1, 0.98), cor, 0, y + 1.32, -0.1, q=0.02)
        p.cx((1.4, 0.03, 0.2), "ffe08a", 0, y + 1.225, -0.1, mat=LUZ)
        a = Peca(); a.cx((0.5, 0.08, 0.5), INOX, 0, 0.1, 0, q=0.02, mat=METAL); a.cl(0.05, 0.4, CLARO, 0, 0.3, 0, n=8)
        for i in range(3):
            for k in range(3):
                a.cl(0.03, 0.12, OXI, -0.16 + i * 0.16, 0.0, -0.16 + k * 0.16, rt=0.015, n=6)
        partes["ventosas"] = (a, (0, y + 0.68, -0.1))
        p.cl(0.3, 0.8, INOX, -0.4, y + 0.4, 0.62, n=14, mat=METAL); p.cl(0.3, 0.14, INOX, -0.4, y + 0.87, 0.62, rt=0.1, n=14, mat=METAL); p.cl(0.31, 0.1, cor2, -0.4, y + 0.6, 0.62, n=14)
        curva(p, [(-0.4, y + 0.9, 0.62), (-0.4, y + 1.75, 0.62), (0.2, y + 1.75, 0.62), (0.2, y + 1.55, 0.2)], 0.06, INOX)
        p.cx((0.5, 0.5, 0.3), BRANCO, 0.5, y + 0.25, 0.66, q=0.03); mostrador(p, 0.76, y + 0.3, 0.66, 0.09, INOX)
    return p, partes, "OVOS", y


def moinho(n):
    """Grão entra na moega, farinha sai pelo cano."""
    p, partes = Peca(), {}
    cor, cor2 = "b8744a", CREME2
    y = paredes(p, n, chao(p, n, 2, 2), 1.02, cor, cor2)
    boca(p, n, 1, lambda p, x, y, z: saco(p, x, y, z - 0.05, 0.75)); encaixe(p, -1)
    if n == 1:      # duas pedras e a manivela
        p.cl(0.66, 0.24, "8d857a", 0, y + 0.12, 0, n=14, v=0.05); p.torno([(0.68, y + 0.22, MAD2), (0.76, y + 0.3, MAD), (0.72, y + 0.3, CREME2), (0.5, y + 0.27, CREME2)], n=14)
        r = Peca(); r.cl(0.54, 0.24, "a79f92", 0, 0, 0, n=14, v=0.04); r.cl(0.13, 0.05, COURO, 0, 0.12, 0, n=8)
        for i in range(6):
            r.cx((0.36, 0.02, 0.035), "8d857a", math.cos(i * 1.047) * 0.33, 0.125, math.sin(i * 1.047) * 0.33, (0, -i * 60, 0))
        r.cx((0.6, 0.06, 0.08), MAD2, 0.4, 0.17, 0); r.cl(0.03, 0.28, MAD, 0.64, 0.32, 0, n=7)
        partes["pedra"] = (r, (0, y + 0.4, 0))
        for z in (-0.7, 0.7):
            p.cx((0.1, 1.35, 0.1), MAD2, -0.2, y + 0.67, z)
        p.cx((0.1, 0.1, 1.5), MAD2, -0.2, y + 1.0, 0); moega(p, -0.2, y + 0.78, 0, 0.62, 0.5, MAD, MILHO, MAD2, 0.25, solto=partes)
        saco(p, 0.62, y, 0.66, 0.9, 30)
    elif n == 2:      # moinho de martelo na polia
        p.cl(0.42, 0.5, ZINCO, 0, y + 0.45, 0, (90, 0, 0), n=14); p.cl(0.45, 0.06, OXI, 0, y + 0.45, 0.24, (90, 0, 0), n=14); p.cl(0.45, 0.06, OXI, 0, y + 0.45, -0.24, (90, 0, 0), n=14)
        p.cl(0.14, 0.05, CAL, 0, y + 0.45, -0.29, (90, 0, 0), n=10); p.cx((0.95, 0.1, 0.6), MAD2, 0, y + 0.05, 0)
        moega(p, -0.1, y + 0.8, 0, 0.72, 0.5, cor, MILHO, CAL, 0.3, solto=partes)
        for x in (-0.42, 0.22):
            p.cx((0.07, 0.95, 0.07), CAL, x, y + 0.47, 0.42)
        partes["roda"] = (volante(0.36, raios=3), (0.62, y + 0.45, 0)); p.cl(0.035, 0.7, ACO, 0.4, y + 0.45, 0, (0, 0, 90), n=6)
        p.cx((0.12, 0.42, 0.14), CAL, 0.74, y + 0.21, 0); saco(p, -0.6, y, -0.6, 0.85, 20); saco(p, 0.05, y, -0.68, 0.8, -10)
    elif n == 3:      # motor elétrico, ventoinha e saco de pó
        p.cl(0.4, 0.4, GALV, -0.1, y + 0.45, -0.25, (90, 0, 0), n=16, mat=METAL); p.cl(0.43, 0.05, ACO, -0.1, y + 0.45, -0.46, (90, 0, 0), n=16); p.cx((0.8, 0.1, 0.5), ACO, -0.1, y + 0.05, -0.25)
        motor(p, -0.1, y + 0.45, 0.2, 0.2, 0.42, cor=VERDE)
        moega(p, -0.1, y + 0.8, -0.25, 0.66, 0.42, cor, MILHO, ACO, 0.3, solto=partes)
        p.torno([(0.05, y + 0.5, GALV), (0.24, y + 1.05, GALV), (0.24, y + 1.5, GALV), (0.1, y + 1.62, GALV)], 0.58, 0, 0.5, n=12, mat=METAL); pernas(p, 0.24, y, y + 1.1, 0.58, 0.5, ACO, 0.02)
        curva(p, [(-0.1, y + 0.7, -0.05), (-0.1, y + 1.75, 0.5), (0.58, y + 1.75, 0.5), (0.58, y + 1.55, 0.5)], 0.06, GALV)
        saco(p, 0.58, y, 0.5, 0.8)
    elif n == 4:      # dois rolos à vista
        for z in (-0.66, 0.66):
            p.cx((1.3, 0.85, 0.12), cor, -0.05, y + 0.42, z, q=0.03); p.cl(0.1, 0.05, OURO, -0.3, y + 0.5, z + math.copysign(0.07, z), (90, 0, 0), n=10); p.cl(0.1, 0.05, OURO, 0.2, y + 0.5, z + math.copysign(0.07, z), (90, 0, 0), n=10)
        for k, (nome, x) in enumerate((("rolo_1", -0.3), ("rolo_2", 0.2))):
            r = Peca(); r.cl(0.24, 1.18, INOX, 0, 0, 0, (90, 0, 0), n=16, mat=METAL)
            for i in range(8):
                r.cx((0.02, 0.02, 1.16), CINZA, math.cos(i * 0.785) * 0.24, math.sin(i * 0.785) * 0.24, 0)
            partes[nome] = (r, (x, y + 0.5, 0))
        moega(p, -0.05, y + 0.86, 0, 0.85, 0.5, INOX, MILHO, cor2, 0.35, METAL, solto=partes)
        pernas(p, 0.5, y + 0.8, y + 1.2, -0.05, 0, INOX, 0.025)
        motor(p, 0.7, y + 0.2, 0.3, 0.16, 0.4, cor=VERDE); mostrador(p, 0.64, y + 0.62, -0.66, 0.1, INOX)
    else:      # torre com ciclones e elevador de canecas
        for i, z in enumerate((-0.42, 0.42)):
            p.torno([(0.06, y + 0.3, INOX), (0.36, y + 0.95, INOX), (0.36, y + 1.6, INOX), (0.14, y + 1.78, INOX)], -0.35, 0, z, n=14, mat=METAL); p.cl(0.37, 0.12, cor, -0.35, y + 1.4, z, n=14)
            pernas(p, 0.36, y, y + 1.1, -0.35, z, INOX, 0.025); p.cl(0.1, 0.3, ACO, -0.35, y + 0.15, z, n=8)
        curva(p, [(-0.35, y + 1.75, -0.42), (-0.35, y + 2.05, -0.42), (-0.35, y + 2.05, 0.42), (-0.35, y + 1.75, 0.42)], 0.08, INOX)
        p.cx((0.34, 2.0, 0.3), BRANCO, 0.5, y + 1.0, 0.55, q=0.03); p.cx((0.44, 0.3, 0.4), cor, 0.5, y + 2.05, 0.55, q=0.04)
        curva(p, [(0.35, y + 2.0, 0.55), (-0.05, y + 1.9, 0.5), (-0.3, y + 1.6, 0.42)], 0.07, INOX)
        for i in range(2):
            p.cx((0.6, 0.62, 0.42), BRANCO, 0.48, y + 0.31, -0.6 + i * 0.52, q=0.04); p.cx((0.62, 0.1, 0.44), cor, 0.48, y + 0.5, -0.6 + i * 0.52, q=0.02); mostrador(p, 0.79, y + 0.27, -0.6 + i * 0.52, 0.08, INOX)
        escada(p, 0.7, 0.55, y, y + 1.9, 0.24)
    return p, partes, "MOINHO", y


def saco(p, x, y, z, e=1.0, g=0, cor="c9ad7c", marca=None):
    """Saco de estopa em pé, amarrado."""
    m = Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(g), 4, "Y")
    p.torno([(0.17, 0, cor), (0.215, 0.08, cor), (0.21, 0.3, cor), (0.15, 0.42, cor), (0.05, 0.46, "8a6a3c"), (0.05, 0.485, cor), (0.1, 0.55, cor)], x, y, z, (0, g, 0), n=8, e=e, sz=0.72)
    if marca:
        q = m @ Vector((0, 0.2 * e, -0.155 * e))
        p.cl(0.085 * e, 0.012, marca, *q, (90, g, 0), n=9)


def peixe(p, x, y, z, e=1.0, g=0, cor="7fa3ad", r=(0, 0, 0)):
    """Tilápia deitada, comprida no x."""
    m = onde((x, y, z), (r[0], g + r[1], r[2]))
    aneis = [(-0.2, 0.01, 0.015), (-0.13, 0.03, 0.055), (-0.02, 0.035, 0.075), (0.09, 0.022, 0.045), (0.15, 0.01, 0.02)]
    vs = [[p.b.verts.new(m @ (Vector((a, math.sin(k * math.tau / 6) * hy, math.cos(k * math.tau / 6) * hz)) * e)) for k in range(6)] for a, hz, hy in aneis]
    for i, (a, b) in enumerate(zip(vs, vs[1:])):
        for k in range(6):
            p.face((a[k], b[k], b[(k + 1) % 6], a[(k + 1) % 6]), cor_de(cor if k < 3 else "dfe4dc", 0.05))
    p.face(vs[0], "d08a78"); p.face(vs[-1], cor)
    for t in (((0.14, 0, 0), (0.24, 0.08, 0), (0.21, 0, 0), (0.24, -0.08, 0)), ((-0.08, 0.06, 0), (0.0, 0.12, 0), (0.08, 0.04, 0))):
        p.face([m @ (Vector(q) * e) for q in t], cor_de("5f808b"))
    for s in (1, -1):
        p.cx((0.018 * e,) * 3, PRETO, *(m @ (Vector((-0.15, 0.018, s * 0.022)) * e)))


def prensa(n):
    """Aperta o peixe: óleo de ômega-3 de um lado, colágeno do outro."""
    p, partes = Peca(), {}
    cor, cor2 = AZUL, CREME2
    y = paredes(p, n, chao(p, n, 2, 2), 1.02, cor, cor2)
    boca(p, n, 1, lambda p, x, y, z: [peixe(p, x, y + 0.05 + k * 0.09, z - 0.02, 1.1, 8 - k * 16) for k in range(2)])
    encaixe(p, -1); encaixe(p, -1, 0.5)
    if n in (1, 2):      # cesto de ripas e rosca de aperto
        c, a = (MAD2, MAD) if n == 1 else (OXI, CAL)
        for z in (-0.66, 0.66):
            p.cx((0.16, 1.5, 0.16), c, -0.05, y + 0.75, z, v=0.03); p.cano((-0.05, y + 0.5, z), (0.45, y, z), 0.045, c, n=5)
        p.cx((0.22, 0.2, 1.56), c, -0.05, y + 1.5, 0); p.cl(0.56, 0.08, ZINCO, -0.05, y + 0.06, 0, n=14)
        for i in range(12):
            g = i / 12 * math.tau
            p.cx((0.05, 0.52, 0.17), a, -0.05 + math.cos(g) * 0.4, y + 0.36, math.sin(g) * 0.4, (0, -math.degrees(g), 0), v=0.07)
        for k in (0.2, 0.5):
            p.torno([(0.425, 0, ACO), (0.425, 0.05, ACO), (0.4, 0.05, ACO), (0.4, 0, ACO)], -0.05, y + k, 0, n=12, fecha=True)
        p.cl(0.38, 0.05, "8fa9ae", -0.05, y + 0.56, 0, n=12)
        for i in range(5):
            peixe(p, -0.05 + math.cos(i * 1.3) * 0.17, y + 0.62, math.sin(i * 1.3) * 0.17, 0.95, i * 70)
        r = Peca()      # rosca, prato e barra
        r.cl(0.06, 1.0, GALV, 0, 0.1, 0, n=8)
        for i in range(6):
            r.cl(0.075, 0.03, CINZA, 0, -0.2 + i * 0.12, 0, n=8)
        r.cl(0.33, 0.08, c, 0, -0.42, 0, n=12)
        if n == 1:
            r.cx((1.3, 0.08, 0.08), MAD, 0, 0.6, 0, v=0.03)
        else:
            r.torno([(0.42, 0.56, OXI), (0.42, 0.62, OXI), (0.35, 0.62, OXI), (0.35, 0.56, OXI)], n=14, fecha=True)
            for g in (0, 90):
                r.cx((0.76, 0.04, 0.06), OXI, 0, 0.59, 0, (0, g, 0))
        partes["rosca"] = (r, (-0.05, y + 1.3, 0))
        p.torno([(0.11, 0, ZINCO), (0.14, 0.24, ZINCO), (0.12, 0.24, OURO), (0.02, 0.22, OURO)], 0.68, y, -0.1, n=10); p.cano((0.45, y + 0.1, -0.05), (0.62, y + 0.3, -0.1), 0.03, ZINCO)
    elif n == 3:      # rosca deitada com motor
        p.cl(0.26, 1.15, GALV, -0.2, y + 0.5, -0.1, (90, 0, 0), n=14, mat=METAL)
        for k in range(5):
            p.cl(0.29, 0.04, ACO, -0.2, y + 0.5, -0.58 + k * 0.24, (90, 0, 0), n=14)
        for z in (-0.5, 0.3):
            p.cx((0.5, 0.3, 0.1), ACO, -0.2, y + 0.15, z)
        motor(p, -0.2, y + 0.5, 0.68, 0.2, 0.36, cor=VERDE); moega(p, -0.2, y + 0.75, 0.2, 0.7, 0.4, cor, "8fa9ae", ACO, 0.35)
        for i in range(4):
            peixe(p, -0.2 + rr(-0.15, 0.15), y + 1.22 + i * 0.03, 0.2 + rr(-0.15, 0.15), 1.1, i * 80)
        tanque(p, 0.24, y + 0.35, 0.55, 0.6, -0.4, GALV, None, 0.12, 0.15, 12, ACO); pernas(p, 0.2, y, y + 0.45, 0.6, -0.4, ACO, 0.02)
        curva(p, [(-0.2, y + 0.3, -0.4), (0.2, y + 0.12, -0.4), (0.6, y + 0.12, -0.4), (0.6, y + 0.25, -0.4)], 0.04, COBRE)
        partes["roda"] = (volante(0.22), (0.68, y + 0.5, 0.4)); p.cl(0.03, 0.8, ACO, 0.3, y + 0.5, 0.4, (0, 0, 90), n=6)
    elif n == 4:      # prensa contínua de inox
        p.cl(0.3, 1.3, INOX, -0.25, y + 0.55, 0, (90, 0, 0), n=18, mat=METAL); p.cl(0.32, 0.12, cor, -0.25, y + 0.55, -0.3, (90, 0, 0), n=18); p.cl(0.32, 0.12, cor, -0.25, y + 0.55, 0.3, (90, 0, 0), n=18)
        for z in (-0.68, 0.68):
            p.cl(0.36, 0.08, ACO, -0.25, y + 0.55, z, (90, 0, 0), n=16)
        for z in (-0.45, 0.45):
            p.cx((0.6, 0.3, 0.12), INOX, -0.25, y + 0.15, z, mat=METAL)
        moega(p, -0.25, y + 0.84, 0.1, 0.8, 0.42, INOX, "8fa9ae", cor, 0.35, METAL)
        for i in range(5):
            peixe(p, -0.25 + rr(-0.2, 0.2), y + 1.33 + i * 0.025, 0.1 + rr(-0.2, 0.2), 1.1, i * 70)
        for z, c in ((-0.45, OURO), (0.35, CAL)):
            tanque(p, 0.26, y + 0.35, 0.75, 0.55, z, INOX, c, 0.14, 0.15, 14); pernas(p, 0.22, y, y + 0.45, 0.55, z, INOX, 0.02)
            curva(p, [(-0.1, y + 0.35, z), (0.55, y + 0.1, z), (0.55, y + 0.28, z)], 0.04, INOX)
    else:      # coluna hidráulica e dois tanques altos
        for x in (-0.72, 0.02):
            for z in (-0.4, 0.4):
                p.cl(0.06, 1.75, INOX, x, y + 0.87, z, n=10, mat=METAL)
        p.cx((1.0, 0.22, 1.08), BRANCO, -0.35, y + 0.11, 0, q=0.04); p.cx((1.0, 0.32, 1.08), cor, -0.35, y + 1.75, 0, q=0.05); p.cl(0.22, 0.34, INOX, -0.35, y + 2.05, 0, n=14, mat=METAL)
        p.cl(0.36, 0.42, INOX, -0.35, y + 0.43, 0, n=18, mat=METAL); p.cl(0.33, 0.04, "8fa9ae", -0.35, y + 0.65, 0, n=16)
        a = Peca(); a.cl(0.1, 0.8, CLARO, 0, 0.45, 0, n=10, mat=METAL); a.cl(0.32, 0.12, INOX, 0, 0.0, 0, n=16, mat=METAL); a.cx((0.86, 0.1, 0.94), cor, 0, 0.12, 0, q=0.03)
        partes["pistao"] = (a, (-0.35, y + 0.95, 0))
        for z, c in ((-0.45, OURO), (0.4, CAL)):
            tanque(p, 0.3, y + 0.4, 1.35, 0.55, z, INOX, c, 0.16, 0.2, 16); pernas(p, 0.25, y, y + 0.5, 0.55, z, INOX, 0.022)
            curva(p, [(-0.1, y + 0.3, z * 0.4), (0.3, y + 0.12, z), (0.55, y + 0.12, z), (0.55, y + 0.25, z)], 0.045, INOX)
        curva(p, [(0.55, y + 1.95, -0.45), (0.55, y + 2.2, -0.45), (0.55, y + 2.2, 0.4), (0.55, y + 1.95, 0.4)], 0.04, INOX)
        mostrador(p, 0.86, y + 1.1, -0.45, 0.1, INOX); mostrador(p, 0.86, y + 1.1, 0.4, 0.1, INOX)
    return p, partes, "PRENSA", y


def misturador(n):
    """Duas entradas de pó, uma saída misturada."""
    p, partes = Peca(), {}
    cor, cor2 = CAPIM, CREME2
    y = paredes(p, n, chao(p, n, 2, 2), 1.02, cor, cor2)
    encaixe(p, 1); encaixe(p, 1, 0.5); encaixe(p, -1)
    if n == 1:      # tambor deitado que gira na manivela
        for x in (-0.72, 0.72):
            for s in (1, -1):
                p.cano((x, y + 0.75, 0), (x, y, s * 0.55), 0.05, MAD2, n=5)
            p.cx((0.12, 0.14, 0.2), MAD2, x, y + 0.78, 0)
        r = Peca()
        r.torno([(0.4, -0.52, MAD), (0.5, -0.25, MAD), (0.52, 0, MAD), (0.5, 0.25, MAD), (0.4, 0.52, MAD)], r=(0, 0, 90), n=12, trama=MAD3)
        for d, a in ((-0.42, 0.455), (-0.2, 0.52), (0.2, 0.52), (0.42, 0.455)):
            r.cl(a, 0.05, ACO, d, 0, 0, (0, 0, 90), n=12)
        r.cx((0.34, 0.05, 0.3), MAD2, 0, 0.51, 0); r.cx((0.1, 0.07, 0.06), OURO, 0, 0.54, 0); r.cl(0.045, 1.6, ACO, 0, 0, 0, (0, 0, 90), n=7)
        r.cx((0.05, 0.42, 0.07), ACO, 0.82, -0.18, 0); r.cl(0.03, 0.2, MAD, 0.92, -0.36, 0, (0, 0, 90), n=7)
        partes["tambor"] = (r, (0, y + 0.88, 0))
        saco(p, -0.45, y, 0.72, 0.75, 15); saco(p, 0.1, y, 0.76, 0.7, -10, CAL)
    elif n == 2:      # tina aberta com pás
        p.torno([(0.6, y, CAL), (0.7, y + 0.6, CAL), (0.64, y + 0.6, "c9b88f"), (0.6, y + 0.42, CREME2), (0.1, y + 0.47, CREME2)], n=16)
        for k, a in ((0.1, 0.64), (0.45, 0.7)):
            p.torno([(a, 0, OXI), (a + 0.012, 0.05, OXI), (a - 0.03, 0.05, OXI), (a - 0.03, 0, OXI)], 0, y + k, 0, n=16, fecha=True)
        for z in (-0.78, 0.78):
            p.cx((0.12, 1.3, 0.12), CAL, 0, y + 0.65, z)
        p.cx((0.16, 0.14, 1.7), OXI, 0, y + 1.3, 0)
        r = Peca(); r.cl(0.045, 1.0, ACO, 0, 0.1, 0, n=8)
        for g in (0, 90):
            r.cx((1.0, 0.08, 0.05), MAD, 0, -0.28, 0, (0, g, 0))
            for s in (1, -1):
                v = Matrix.Rotation(math.radians(g), 3, "Y") @ Vector((s * 0.42, -0.36, 0)); r.cx((0.16, 0.26, 0.04), MAD, *v, (0, g, 0), v=0.05)
        partes["pas"] = (r, (0, y + 0.82, 0))
        partes["roda"] = (volante(0.28), (0.4, y + 1.3, 0.3)); p.cl(0.03, 0.45, ACO, 0.2, y + 1.3, 0.3, (0, 0, 90), n=6)
    elif n == 3:      # panela de inox com motor em cima
        pernas(p, 0.55, y, y + 0.5, 0, 0, ACO, 0.04)
        p.torno([(0.12, y + 0.18, GALV), (0.62, y + 0.5, GALV), (0.62, y + 1.05, GALV), (0.3, y + 1.22, GALV)], n=18, mat=METAL); p.cl(0.64, 0.07, ACO, 0, y + 1.03, 0, n=18); p.cl(0.635, 0.12, cor, 0, y + 0.75, 0, n=18)
        p.cl(0.17, 0.34, VERDE, 0, y + 1.4, 0, n=12); p.cl(0.18, 0.06, ACO, 0, y + 1.6, 0, n=12); p.cl(0.05, 0.1, ACO, 0, y + 0.13, 0, n=8)
        moega(p, 0.4, y + 1.12, 0.3, 0.36, 0.28, cor2, LEITE, ACO, 0.4); moega(p, -0.42, y + 1.12, 0.3, 0.36, 0.28, cor, MILHO, ACO, 0.4)
        partes["roda"] = (volante(0.2), (0.74, y + 0.4, -0.35)); p.cl(0.03, 0.4, ACO, 0.5, y + 0.4, -0.35, (0, 0, 90), n=6)
    elif n == 4:      # duplo cone em V
        for x in (-0.76, 0.76):
            p.cx((0.18, 1.15, 0.4), cor, x, y + 0.57, 0, q=0.03); p.cl(0.16, 0.22, ACO, x, y + 1.0, 0, (0, 0, 90), n=12)
        r = Peca()
        for s in (1, -1):
            r.cano((s * 0.04, -0.34, 0), (s * 0.36, 0.36, 0), 0.27, INOX, METAL, 16); r.cano((s * 0.36, 0.36, 0), (s * 0.4, 0.45, 0), 0.29, cor2, FOSCO, 16); r.cano((s * 0.4, 0.45, 0), (s * 0.43, 0.51, 0), 0.12, OXI, FOSCO, 10)
        r.cl(0.14, 0.12, OXI, 0, -0.6, 0, n=10); r.cl(0.06, 1.4, ACO, 0, 0, 0, (0, 0, 90), n=8)
        partes["tambor"] = (r, (0, y + 1.0, 0))
        p.cx((0.36, 0.5, 0.36), CREME2, 0.68, y + 0.25, -0.62, q=0.03); mostrador(p, 0.87, y + 0.3, -0.62, 0.1, INOX); motor(p, -0.5, y + 0.16, -0.62, 0.15, 0.4)
    else:      # três moegas alimentando a calha fechada
        p.cl(0.4, 1.3, INOX, 0.05, y + 0.5, 0, (90, 0, 0), n=20, mat=METAL); p.cx((0.8, 0.3, 1.3), INOX, 0.05, y + 0.72, 0, mat=METAL)
        for z in (-0.66, 0.66):
            p.cl(0.43, 0.06, BRANCO, 0.05, y + 0.5, z, (90, 0, 0), n=20)
        for z in (-0.4, 0.4):
            p.cx((0.8, 0.22, 0.12), INOX, 0.05, y + 0.11, z, mat=METAL)
        for i, c in enumerate((LEITE, MILHO, AMEND)):
            z = -0.45 + i * 0.45
            p.torno([(0.07, y + 0.88, INOX), (0.2, y + 1.15, INOX), (0.2, y + 1.65, INOX), (0.08, y + 1.75, INOX)], 0.05, 0, z, n=14, mat=METAL); p.cl(0.206, 0.12, (VAGUA, OURO, "b9783f")[i], 0.05, y + 1.45, z, n=14)
        curva(p, [(-0.5, y, 0.7), (-0.5, y + 1.95, 0.7), (-0.5, y + 1.95, -0.45), (0.05, y + 1.95, -0.45), (0.05, y + 1.7, -0.45)], 0.055, INOX)
        for z in (0.0, 0.45):
            curva(p, [(-0.5, y + 1.95, z), (0.05, y + 1.95, z), (0.05, y + 1.7, z)], 0.045, INOX)
        partes["roda"] = (volante(0.17, raios=2, g=0.035), (0.53, y + 0.5, 0.3)); motor(p, 0.05, y + 0.5, -0.82, 0.18, 0.2, cor=cor)
        p.cx((0.26, 0.6, 0.5), BRANCO, 0.72, y + 0.3, -0.45, q=0.03); mostrador(p, 0.86, y + 0.42, -0.45, 0.1, INOX)
    return p, partes, "MISTURA", y


def refinadora(n):
    """Da base ao nobre: cada nível ganha uma coluna."""
    p, partes = Peca(), {}
    cor, cor2 = "7a4b5c", OURO2
    y = paredes(p, n, chao(p, n, 2, 2), 1.02, cor, cor2)
    encaixe(p, 1); encaixe(p, -1)
    if n == 1:      # tacho de cobre no fogareiro, com serpentina
        p.cx((0.95, 0.3, 0.95), TIJ, -0.3, y + 0.15, 0.1, v=0.05); p.cx((0.98, 0.06, 0.98), "8d857a", -0.3, y + 0.32, 0.1); p.cx((0.3, 0.2, 0.05), PRETO, -0.3, y + 0.13, -0.38); p.cx((0.2, 0.09, 0.03), "ffe08a", -0.3, y + 0.1, -0.41, mat=LUZ)
        p.torno([(0.36, y + 0.34, COBRE), (0.44, y + 0.5, COBRE), (0.42, y + 0.78, COBRE), (0.24, y + 0.95, COBRE), (0.12, y + 1.02, "9a5532"), (0.16, y + 1.1, COBRE), (0.16, y + 1.24, COBRE), (0.05, y + 1.36, COBRE)], -0.3, 0, 0.1, n=14, mat=METAL)
        p.tubo([(-0.3, y + 1.32, 0.1), (-0.15, y + 1.42, 0.06), (0.3, y + 1.25, -0.02), (0.55, y + 0.95, -0.1), (0.55, y + 0.7, -0.1)], 0.045, COBRE, METAL, 7)
        p.torno([(0.26, y, MAD), (0.3, y + 0.3, MAD), (0.27, y + 0.66, MAD)], 0.55, 0, -0.1, n=12, trama=MAD3); p.cl(0.23, 0.02, AZUL, 0.55, y + 0.665, -0.1, n=12)
        for k, a in ((0.1, 0.285), (0.5, 0.295)):
            p.cl(a, 0.04, ACO, 0.55, y + k, -0.1, n=12)
        p.cano((0.55, y + 0.12, -0.36), (0.55, y + 0.12, -0.52), 0.025, COBRE); p.torno([(0.09, 0, ZINCO), (0.12, 0.17, ZINCO), (0.1, 0.17, LEITE), (0.02, 0.16, LEITE)], 0.55, y, -0.62, n=9)
    elif n == 2:      # dois tachos e prateleira de filtro de pano
        for i, x in enumerate((-0.45, 0.35)):
            p.torno([(0.3, y + 0.25, COBRE), (0.36, y + 0.4, COBRE), (0.36, y + 0.85, COBRE), (0.14, y + 1.05, COBRE), (0.1, y + 1.15, COBRE)], x, 0, 0.35, n=14, mat=METAL); pernas(p, 0.3, y, y + 0.35, x, 0.35, ACO, 0.03); p.cl(0.375, 0.05, CAL, x, y + 0.62, 0.35, n=14)
        curva(p, [(-0.45, y + 1.1, 0.35), (-0.45, y + 1.4, 0.35), (0.35, y + 1.4, 0.35), (0.35, y + 1.1, 0.35)], 0.05, COBRE)
        for x in (-0.75, 0.7):
            p.cx((0.09, 1.0, 0.09), CAL, x, y + 0.5, -0.45)
        p.cx((1.6, 0.09, 0.12), CAL, 0, y + 1.0, -0.45)
        for i in range(3):      # coadores de pano
            x = -0.48 + i * 0.47
            p.torno([(0.03, y + 0.45, CAL2), (0.12, y + 0.65, CAL2), (0.18, y + 0.92, OXI), (0.18, y + 0.96, CAL2)], x, 0, -0.45, n=9)
            p.torno([(0.13, 0, ZINCO), (0.16, 0.22, ZINCO), (0.14, 0.22, LEITE), (0.02, 0.21, LEITE)], x, y, -0.45, n=9)
        partes["roda"] = (volante(0.2), (0.82, y + 0.5, 0.35))
    elif n == 3:      # coluna galvanizada e tanque
        p.cl(0.26, 1.7, GALV, -0.4, y + 0.95, -0.1, n=14, mat=METAL); p.cl(0.3, 0.1, ACO, -0.4, y + 0.05, -0.1, n=14)
        for k in range(5):
            p.cl(0.29, 0.05, ACO if k % 2 else cor, -0.4, y + 0.3 + k * 0.33, -0.1, n=14)
        p.cl(0.26, 0.14, GALV, -0.4, y + 1.87, -0.1, rt=0.08, n=14, mat=METAL)
        tanque(p, 0.36, y + 0.45, 0.7, 0.42, 0.3, GALV, cor, 0.18, 0.2, 16, ACO); pernas(p, 0.32, y, y + 0.55, 0.42, 0.3, ACO, 0.028)
        curva(p, [(-0.4, y + 1.9, -0.1), (-0.4, y + 2.05, -0.1), (0.42, y + 2.05, 0.3), (0.42, y + 1.3, 0.3)], 0.05, GALV)
        motor(p, 0.4, y + 0.17, -0.5, 0.15, 0.36, cor=VERDE); curva(p, [(0.4, y + 0.2, -0.3), (0.0, y + 0.2, -0.3), (-0.2, y + 0.3, -0.15)], 0.045, GALV)
        partes["roda"] = (volante(0.18), (0.84, y + 0.65, 0.3))
    elif n == 4:      # duas colunas, trocador e filtros em pé
        for z in (-0.4, 0.4):
            p.cl(0.27, 1.75, INOX, -0.42, y + 1.0, z, n=16, mat=METAL); p.cl(0.27, 0.16, INOX, -0.42, y + 1.95, z, rt=0.08, n=16, mat=METAL)
            for k in (0.45, 1.5):
                p.cl(0.285, 0.12, cor, -0.42, y + k, z, n=16)
        curva(p, [(-0.42, y + 1.95, -0.4), (-0.42, y + 2.2, -0.4), (-0.42, y + 2.2, 0.4), (-0.42, y + 1.95, 0.4)], 0.055, INOX)
        for i in range(4):
            p.cl(0.13, 0.75, INOX, 0.3 + i % 2 * 0.36, y + 0.52, -0.6 + i // 2 * 0.36, n=12, mat=METAL); p.cl(0.14, 0.08, OURO2, 0.3 + i % 2 * 0.36, y + 0.93, -0.6 + i // 2 * 0.36, n=12)
        p.cl(0.2, 0.75, INOX, 0.42, y + 0.45, 0.45, (90, 0, 0), n=14, mat=METAL); p.cx((0.44, 0.25, 0.4), cor, 0.42, y + 0.12, 0.45, q=0.02)
        curva(p, [(-0.2, y + 0.5, 0.4), (0.1, y + 0.45, 0.4), (0.25, y + 0.45, 0.4)], 0.045, INOX); curva(p, [(0.3, y + 0.95, -0.42), (0.3, y + 1.25, -0.42), (-0.2, y + 1.25, -0.42)], 0.045, INOX)
        partes["roda"] = (volante(0.15, raios=2, g=0.035), (0.68, y + 0.45, 0.62)); mostrador(p, 0.82, y + 0.2, 0.3, 0.09, INOX)
    else:      # três colunas altas, passarela e bateria de membranas
        for i, z in enumerate((-0.58, 0.0, 0.58)):
            h = (1.7, 2.1, 2.45)[i]
            p.cl(0.25, h, INOX, -0.5, y + h / 2 + 0.1, z, n=16, mat=METAL); p.cl(0.25, 0.16, INOX, -0.5, y + h + 0.18, z, rt=0.08, n=16, mat=METAL); p.cl(0.265, 0.14, cor, -0.5, y + h - 0.2, z, n=16); p.cl(0.29, 0.1, ACO, -0.5, y + 0.05, z, n=14)
            p.cl(0.263, 0.06, OURO2, -0.5, y + 0.5, z, n=16)
        curva(p, [(-0.5, y + 1.95, -0.58), (-0.5, y + 2.4, -0.58), (-0.5, y + 2.4, 0.0)], 0.05, INOX); curva(p, [(-0.5, y + 2.35, 0.0), (-0.5, y + 2.75, 0.0), (-0.5, y + 2.75, 0.58)], 0.05, INOX)
        for x in (0.05, 0.82):
            for z in (-0.72, 0.72):
                p.cx((0.06, 1.15, 0.06), ACO, x, y + 0.57, z)
        for k in range(4):      # membranas deitadas
            for x in (0.24, 0.62):
                p.cl(0.115, 1.3, BRANCO, x, y + 0.2 + k * 0.28, 0, (90, 0, 0), n=12); p.cl(0.12, 0.08, cor, x, y + 0.2 + k * 0.28, -0.62, (90, 0, 0), n=12); p.cl(0.12, 0.08, cor, x, y + 0.2 + k * 0.28, 0.62, (90, 0, 0), n=12)
        p.cx((0.85, 0.05, 1.5), ACO, 0.44, y + 1.33, 0)
        for z in (-0.72, 0.72):
            p.cx((0.04, 0.6, 0.04), OURO, 0.84, y + 1.65, z)
        for k in (1.65, 1.95):
            p.cx((0.04, 0.04, 1.46), OURO, 0.84, y + k, 0)
        partes["roda"] = (volante(0.15, raios=2, g=0.035), (0.88, y + 0.76, 0.35))
    return p, partes, "REFINO", y


def silo(n):
    """Guarda o grão. Quanto maior o nível, mais alto."""
    p, partes = Peca(), {}
    cor = GALV
    y = chao(p, n, 2, 2)
    boca_y = lambda s: boca(p, n, s, (lambda p, x, y, z: saco(p, x, y, z - s * 0.05, 0.75)), Z=0.9)
    if n == 1:      # tulha de tábua com telhado
        yy = y + 1.05
        paredes(p, 1, y, 1.0, MAD3, MAD2, 0.82, 0.82)
        for i in range(6):
            for f in (1, -1):
                p.cx((1.7, 0.14, 0.06), (MAD, MAD3)[i % 2], 0, yy + 0.17 + i * 0.16, f * 0.8, (0, 0, rr(-0.8, 0.8)), v=0.05); p.cx((0.06, 0.14, 1.6), (MAD3, MAD)[i % 2], f * 0.82, yy + 0.17 + i * 0.16, 0, v=0.05)
        g = Peca(); g.cx((1.55, 0.7, 1.5), MILHO, 0, 0.42, 0); g.cl(1.0, 0.18, MILHO, 0, 0.86, 0, (0, 45, 0), rt=0.2, n=4); partes["nivel"] = (g, (0, yy, 0)); cantos(p, yy, 1.1, MAD2, 0.84, 0.84, 0.12, 1)
        for z in (-0.75, 0.75):
            p.cx((0.1, 0.55, 0.1), MAD2, 0, yy + 1.3, z)
        for s in (1, -1):
            for i in range(5):
                p.cx((1.15, 0.04, 0.42), FERR if (i, s) in ((1, 1), (3, -1)) else ZINCO, s * 0.5, yy + 1.43 + i % 2 * 0.03, -0.8 + i * 0.4, (0, 0, -s * 24), v=0.04)
        nome_y, h = 0.72, 3.0
    else:
        H = (0, 0, 2.3, 2.75, 3.4, 4.6)[n]
        yb = y + (1.0 if n < 4 else 1.1)
        c2 = {2: MAD, 3: ACO, 4: VAGUA, 5: VAGUA}[n]
        top = paredes(p, n, y, yb - y, {2: VAGUA, 3: VAGUA, 4: VAGUA, 5: OURO}[n], {2: OXI, 3: ACO, 4: CREME2, 5: VAGUA}[n], 0.83, 0.83)
        r = 0.82 if n < 5 else 0.86
        if n == 2:
            for i in range(16):      # aduelas
                a = i / 16 * math.tau
                p.cx((0.07, H - 0.9, 0.33), MAD if i % 2 else MAD3, math.cos(a) * r, top + (H - 0.9) / 2, math.sin(a) * r, (0, -math.degrees(a), 0), v=0.05)
            for k in range(4):
                p.torno([(r + 0.05, 0, ACO), (r + 0.06, 0.05, ACO), (r + 0.02, 0.05, ACO), (r + 0.02, 0, ACO)], 0, top + 0.12 + k * 0.38, 0, n=16, fecha=True)
            t = top + H - 0.9
            p.torno([(r + 0.12, 0, OXI), (r * 0.5, 0.32, FERR), (0.12, 0.55, OXI), (0.12, 0.66, OXI)], 0, t, 0, n=12)
        else:
            t = top + H - 0.9
            N = {3: 6, 4: 8, 5: 7}[n]
            perfil = []
            for k in range(N):      # chapa ondulada em anéis
                h0 = (t - top) / N
                perfil += [(r - 0.025, k * h0, cor if n < 5 else INOX), (r, (k + 0.5) * h0, cor if n < 5 else INOX)]
            p.torno(perfil + [(r, t - top, cor)], 0, top, 0, n=18, mat=METAL)
            p.torno([(r + 0.07, 0, GALV), (r * 0.55, 0.3, GALV), (0.16, 0.48, OXI), (0.16, 0.6, OXI)], 0, t, 0, n=18, mat=METAL)
            for i in range(6):
                a = i / 6 * math.tau + 0.26
                p.cx((0.05, t - top, 0.06), c2 if n > 3 else ACO, math.cos(a) * (r + 0.02), (top + t) / 2, math.sin(a) * (r + 0.02), (0, -math.degrees(a), 0))
            if n > 3:
                p.torno([(r + 0.012, 0, VAGUA), (r + 0.012, 0.26, VAGUA)], 0, t - 0.55, 0, n=18)
            escada(p, r + 0.08, 0.0, top, t + 0.1, 0.28)
        p.cx((0.05, 0.9, 0.2), MAD2 if n == 2 else ACO, 0, top + 0.75, -r - 0.03); p.cx((0.04, 0.8, 0.13), CAL, 0, top + 0.75, -r - 0.05)      # visor do nível
        g = Peca(); g.cx((0.15, 0.7, 0.05), MILHO, 0, 0.35, 0)
        p.cx((0.2, 0.86, 0.06), ACO, 0, top + 0.75, -r - 0.045)
        partes["nivel"] = (g, (0, top + 0.4, -r - 0.075))
        if n == 4:      # ventoinha lateral
            p.cl(0.3, 0.24, CREME2, -0.55, top + 0.32, 0.72, (90, 0, 0), n=14); p.cl(0.24, 0.26, PRETO, -0.55, top + 0.32, 0.72, (90, 0, 0), n=12)
            v = Peca()
            for i in range(4):
                v.cx((0.09, 0.2, 0.02), INOX, *(Matrix.Rotation(i * math.pi / 2, 3, "Z") @ Vector((0, 0.11, 0))), (0, 0, i * 90), mat=METAL)
            v.cl(0.05, 0.06, OXI, 0, 0, 0, (90, 0, 0), n=8)
            partes["ventoinha"] = (v, (-0.55, top + 0.32, 0.87))
        if n == 5:      # elevador de canecas até o topo
            p.cx((0.26, t + 0.55 - top, 0.24), BRANCO, -0.6, (top + t + 0.55) / 2, 0.8, q=0.02); p.cx((0.38, 0.36, 0.34), OURO, -0.6, t + 0.68, 0.8, q=0.04)
            curva(p, [(-0.6, t + 0.75, 0.72), (-0.35, t + 0.8, 0.4), (-0.05, t + 0.5, 0.06)], 0.08, INOX)
            for k in range(4):
                p.cx((0.3, 0.05, 0.28), VAGUA, -0.6, top + 0.5 + k * 0.85, 0.8)
        if n == 3:
            curva(p, [(-0.7, top, 0.7), (-0.7, t + 0.45, 0.7), (-0.1, t + 0.45, 0.1)], 0.09, GALV)
        nome_y, h = 0.72, 3.0
    boca_y(1); boca_y(-1)
    return p, partes, "SILO", nome_y


ALT = {"organizador": 0.76, "moinho": 0.76, "prensa": 0.76, "misturador": 0.76, "refinadora": 0.76, "silo": 0.74}


def monta(f, n):
    p, partes, nome, _ = f(n)
    x = LADO_X[n - 1] - (0.03 if f is silo else 0)
    return {"corpo": p, **partes, "letreiro": letreiro(p, n, nome, x, ALT[f.__name__], 0, 1.25, 0.32), "lampada": lampada(p, n)}


ITENS = {"%s_%d" % (f.__name__, n): (lambda f=f, n=n: monta(f, n)) for f in (organizador, silo, moinho, prensa, misturador, refinadora) for n in range(1, 6)}
if __name__ == "__main__":
    roda_tudo(ITENS)
