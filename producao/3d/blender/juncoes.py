"""Peças dos ajustes visuais de 31/12/2026: canto reto da esteira, sinais de somar e dividir, setas da mesa e o cercado das galinhas.
O canto tem 1 m: entra por +z e sai pela esquerda (e) ou pela direita (d). A correia guarda na cor onde está, como em linhas.py.
Uso: blender -b --factory-startup -t 4 -P producao/3d/blender/juncoes.py"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import base
from base import *
from base import _material

LINHAS = os.path.normpath(os.path.join(AQUI, "../../../modelos/fazenda/linhas"))
INICIO = base.SAIDA
base.SAIDA = LINHAS
MATS.append(_material("faz_correia", 0.8, 0))
CORREIA = 3
CONC, TEAL, TEAL2, NATA, AMAR, AZUL_E = "bdb7a9", "2f8580", "23655f", "f1e4c4", "f2b632", "3d9bd6"


def correia(p, pts):
    """Um pedaço da fita: [(x, z, metro, largura de 0 a 1)]."""
    f = p.b.faces.new([p.b.verts.new((x, 0.6, z)) for x, z, _, _ in pts])
    f.material_index = CORREIA
    for l, (_, _, s, w) in zip(f.loops, pts):
        l[p.cor] = ((s + 0.3) / 1.6, w, 0, 1)


for nome, e in (("e", 1), ("d", -1)):      # e = 1 vira para a esquerda (-x)
    p = Peca()
    M = 0.425
    for a, b in ((-M, 0), (0, M)):      # metade que chega: anda para -z, até a diagonal
        q = [(a, 0.5), (b, 0.5), (b, -b), (a, -a)]
        correia(p, [(e * x, z, 0.5 - z, 0.5 + e * x / 0.85) for x, z in q])
        q = [(-0.5, a), (-0.5, b), (-b, b), (-a, a)]      # metade que sai: anda para o lado
        correia(p, [(e * x, z, 0.5 - x, 0.5 - e * z / 0.85) for x, z in q])
    p.cx((1.17, 0.02, 0.05), ACO, 0, 0.6, 0, (0, e * 45, 0), mat=METAL)      # a barra em que uma fita passa para a outra
    p.cx((0.96, 0.032, 0.96), TEAL2, 0, 0.484, 0)
    for (x, z, lx, lz) in ((0.46, 0, 0.08, 1.0), (0, -0.46, 1.0, 0.08)):      # as guardas de fora
        p.cx((lx, 0.16, lz), TEAL, e * x, 0.56, z)
        p.cx((max(lx - 0.02, 0.06), 0.035, max(lz - 0.02, 0.06)), NATA, e * x, 0.657, z)
    p.cx((0.08, 0.195, 0.08), TEAL, e * -0.46, 0.577, 0.46)
    p.cx((0.12, 0.23, 0.12), AMAR, e * 0.46, 0.585, -0.46, q=0.015)
    for x, z in ((0.4, -0.4), (0.4, 0.3), (-0.3, -0.4)):
        p.cx((0.09, 0.42, 0.09), ACO, e * x, 0.27, z)
        p.cx((0.18, 0.09, 0.18), CONC, e * x, 0.045, z, q=0.015, v=0.03)
    grava("esteira_canto_" + nome, {"corpo": p})


# ------------------------------------------------------------------ somar e dividir: a mesma caixa nas quatro faces, para ler de qualquer lado
def barra(p, x0, y0, x1, y1, z, l=0.05):
    c = math.hypot(x1 - x0, y1 - y0)
    p.cx((l, c + l * 0.5, 0.014), "fbf7ea", (x0 + x1) / 2, (y0 + y1) / 2, z, (0, 0, math.degrees(math.atan2(y1 - y0, x1 - x0)) - 90))


def ponta(p, x, y, g, z, t=0.062):
    a = math.radians(g)
    r = lambda u, v: (x + u * math.cos(a) - v * math.sin(a), y + u * math.sin(a) + v * math.cos(a))
    p.prisma([r(-t, 0), r(t, 0), r(0, t * 1.15)], 0.014, "fbf7ea", 0, 0, z - 0.007)


for nome, cor, escura in (("somar", "3f8f4f", "2b6638"), ("dividir", "9a3f5c", "6d2a40")):
    p = Peca()
    p.cl(0.022, 0.2, ACO, 0, 0.1, 0, n=8)
    p.cx((0.34, 0.34, 0.34), escura, 0, 0.35, 0, q=0.02)
    p.cx((0.4, 0.03, 0.4), OURO, 0, 0.53, 0, q=0.008)
    p.cx((0.4, 0.03, 0.4), OURO, 0, 0.17, 0, q=0.008)
    f = Peca()
    f.cx((0.31, 0.3, 0.02), cor, 0, 0.35, 0.168)
    z, y = 0.182, 0.35
    if nome == "somar":
        barra(f, -0.09, y - 0.105, 0, y - 0.005, z); barra(f, 0.09, y - 0.105, 0, y - 0.005, z)
        barra(f, 0, y - 0.005, 0, y + 0.04, z); ponta(f, 0, y + 0.045, 0, z, 0.075)
    else:
        barra(f, 0, y - 0.11, 0, y - 0.035, z)
        for l in (-1, 1):
            barra(f, 0, y - 0.035, l * 0.062, y + 0.03, z); ponta(f, l * 0.064, y + 0.034, -l * 42, z, 0.062)
    grava("sinal_" + nome + "_corpo", {"corpo": p})
    grava("sinal_" + nome + "_face", {"corpo": f})
for nome, cor in (("entra", AZUL_E), ("sai", AMAR)):      # deitada na mesa, apontando para -z
    p = Peca()
    pts = [(-0.07, 0.17), (-0.07, 0.0), (-0.16, 0.0), (0, -0.17), (0.16, 0.0), (0.07, 0.0), (0.07, 0.17)]
    p.prisma([(x * 1.18, z * 1.14) for x, z in pts][::-1], 0.026, PRETO, 0, 0.6, 0, (90, 0, 0))
    p.prisma(pts[::-1], 0.03, cor, 0, 0.606, 0, (90, 0, 0))
    grava("seta_" + nome, {"corpo": p})


# ------------------------------------------------------------------ o cercado, na frente da porta das galinhas. A origem é a do galinheiro
base.SAIDA = INICIO
X0, X1, Z0, Z1 = -3.0, -0.45, -4.45, -1.35
p = Peca()
T, T2 = "f1e6cc", "d9c9a4"


def lado(ax, az, bx, bz):
    c = math.hypot(bx - ax, bz - az)
    g = -math.degrees(math.atan2(bz - az, bx - ax))
    for y in (0.17, 0.44):
        p.cx((c, 0.055, 0.03), T2, (ax + bx) / 2, y, (az + bz) / 2, (0, g, 0), v=0.03)
    n = round(c / 0.155)
    nx, nz = (bz - az) / c * 0.028, -(bx - ax) / c * 0.028
    for i in range(1, n):
        x, z = ax + (bx - ax) * i / n, az + (bz - az) * i / n
        h = 0.55 + rr(-0.02, 0.02)
        m = onde((x + nx, 0, z + nz), (0, g, rr(-1.5, 1.5)))
        v = [(-0.042, 0.04), (0.042, 0.04), (0.042, h - 0.045), (0, h), (-0.042, h - 0.045)]
        q = [[p.b.verts.new(m @ Vector((a, b, k))) for a, b in v] for k in (-0.011, 0.011)]
        p.face(q[1], T); p.face(q[0][::-1], T)
        for k in range(5):
            p.face((q[0][k], q[0][(k + 1) % 5], q[1][(k + 1) % 5], q[1][k]), T2)


for a in ((X0, Z1, X0, Z0), (X0, Z0, X1, Z0), (X1, Z0, X1, Z1)):
    lado(*a)
lado(X0, Z1, -1.95, Z1)      # do canto até a parede da casa
for x, z in ((X0, Z1), (X0, Z0), (X1, Z0), (X1, Z1), ((X0 + X1) / 2, Z0), (X0, (Z0 + Z1) / 2), (X1, (Z0 + Z1) / 2), (-1.95, Z1)):
    p.cx((0.1, 0.66, 0.1), T, x, 0.33, z, q=0.01)
    p.cx((0.13, 0.04, 0.13), OXI, x, 0.675, z, q=0.008)
p.cx((0.8, 0.09, 0.2), MAD, X0 + 0.7, 0.07, Z0 + 0.4, q=0.01)      # o cocho
p.cx((0.72, 0.03, 0.13), "e0b04a", X0 + 0.7, 0.112, Z0 + 0.4)
p.cl(0.17, 0.05, ZINCO, X1 - 0.45, 0.03, Z0 + 0.45, n=12, mat=METAL)      # o bebedouro
p.cl(0.1, 0.2, TIJ, X1 - 0.45, 0.15, Z0 + 0.45, n=12)
p.bola((0.1, 0.05, 0.1), TIJ, X1 - 0.45, 0.25, Z0 + 0.45)
grava("cercado", {"corpo": p})
