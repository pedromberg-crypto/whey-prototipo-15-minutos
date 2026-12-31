"""Esteira de borracha com setas e cano esmaltado com visor. Cada peça tem 1 m, da entrada (+z) à saída (-z).
O jogo estica e entorta as peças pelo caminho que o jogador puxou (prototipo/linha_3d.gd). As "dobra" têm mais cortes, para isso.
Correia, líquido e vidro levam no vermelho da cor onde estão no metro, e no verde onde estão na largura ou em volta do cano.
Uso: blender -b --factory-startup -t 4 -P producao/3d/blender/linhas.py"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import base
from base import *
from base import _material

base.SAIDA = os.path.normpath(os.path.join(AQUI, "../../../modelos/fazenda/linhas"))
for m in ("correia", "liquido", "vidro"):
    MATS.append(_material("faz_" + m, 0.8, 0))
CORREIA, LIQ, VID = 3, 4, 5
CONC, TEAL, TEAL2, NATA = "bdb7a9", "2f8580", "23655f", "f1e4c4"
AMAR_MESA = "f2b632"
Y0 = 0.35      # o meio do cano. O alto da esteira fica em 0,6


def barra(p, x0, x1, y0, y1, cor, n=1):
    a = [[p.b.verts.new((x, y, 0.5 - i / n)) for x, y in ((x0, y0), (x1, y0), (x1, y1), (x0, y1))] for i in range(n + 1)]
    for i in range(n):
        for k in range(4):
            p.face((a[i][k], a[i][(k + 1) % 4], a[i + 1][(k + 1) % 4], a[i + 1][k]), cor)
    p.face(a[0], cor); p.face(a[-1], cor)


def quadro(p, n):
    for l in (1, -1):
        barra(p, *sorted((l * 0.42, l * 0.5)), 0.48, 0.64, TEAL, n)
        barra(p, *sorted((l * 0.43, l * 0.49)), 0.64, 0.675, NATA, n)
        barra(p, *sorted((l * 0.47, l * 0.508)), 0.515, 0.535, NATA, n)
        for z in (0.18, -0.18):
            p.cl(0.022, 0.02, CLARO, l * 0.508, 0.585, z, (0, 0, 90), n=6)
    barra(p, -0.44, 0.44, 0.468, 0.5, TEAL2, n)


def correia(p, antes, depois, n=12):
    """A fita de cima. Nas pontas ela dá a volta no tambor."""
    R, YC = 0.09, 0.51
    ss = [i / n for i in range(n + 1)]
    if depois:
        ss = [s for s in ss if s < 0.9] + [0.9 + 0.283 * i / 8 for i in range(9)]
    if antes:
        ss = [0.1 - 0.283 * (8 - i) / 8 for i in range(9)] + [s for s in ss if s > 0.1]
    an = []
    for s in ss:
        z, y = 0.5 - s, 0.6
        if depois and s > 0.9:
            a = (s - 0.9) / R
            z, y = -0.4 - math.sin(a) * R, YC + math.cos(a) * R
        elif antes and s < 0.1:
            a = (0.1 - s) / R
            z, y = 0.4 + math.sin(a) * R, YC + math.cos(a) * R
        an.append([p.b.verts.new((x, y, z)) for x in (-0.425, 0, 0.425)])
    for a, b, s, t in zip(an, an[1:], ss, ss[1:]):
        for k in range(2):
            f = p.b.faces.new((a[k], a[k + 1], b[k + 1], b[k]))
            f.material_index, f.smooth = CORREIA, True
            for l, (q, x) in zip(f.loops, ((s, k), (s, k + 1), (t, k + 1), (t, k))):
                l[p.cor] = ((q + 0.3) / 1.6, x / 2, 0, 1)


def tambor(p, fim):
    z = -0.4 if fim else 0.4
    p.cl(0.085, 0.84, ACO, 0, 0.51, z, (0, 0, 90), n=14)
    for l in (1, -1):
        p.cl(0.115, 0.05, OURO, l * 0.49, 0.53, z, (0, 0, 90), n=14)
        p.cl(0.04, 0.06, ACO, l * 0.495, 0.53, z, (0, 0, 90), n=8)


p = Peca(); quadro(p, 1); grava("esteira_reto", {"corpo": p})
p = Peca(); quadro(p, 10); correia(p, 0, 0); grava("esteira_dobra", {"corpo": p})
for nome, a, d in (("meio", 0, 0), ("comeco", 1, 0), ("fim", 0, 1), ("so", 1, 1)):
    p = Peca()
    correia(p, a, d)
    if a:
        tambor(p, 0)
    if d:
        tambor(p, 1)
    grava("correia_" + nome, {"corpo": p})
p = Peca()      # pernas: a altura muda na rampa
for l in (1, -1):
    p.cx((0.09, 0.42, 0.13), ACO, l * 0.4, 0.27, 0, (0, 0, l * 3), q=0.01)
    p.cx((0.18, 0.09, 0.24), CONC, l * 0.4, 0.045, 0, q=0.015, v=0.03)
p.cx((0.7, 0.07, 0.07), ACO, 0, 0.17, 0)
grava("esteira_pe", {"corpo": p})
p, g = Peca(), Peca()
p.cl(0.115, 0.2, NATA, 0.6, 0.3, 0.34, (0, 0, 90), n=14)
for i in range(4):
    p.cl(0.126, 0.014, CINZA, 0.53 + i * 0.045, 0.3, 0.34, (0, 0, 90), n=14)
p.cx((0.22, 0.06, 0.2), ACO, 0.6, 0.17, 0.34)
p.cx((0.06, 0.17, 0.08), ACO, 0.6, 0.085, 0.34)
p.cx((0.09, 0.07, 0.1), OURO, 0.6, 0.435, 0.34, q=0.01)
for i in range(5):
    a = i / 5 * math.tau
    g.cx((0.012, 0.09, 0.045), "e9edec", 0, math.cos(a) * 0.05, math.sin(a) * 0.05, (math.degrees(a), 0, 25))
g.cl(0.028, 0.03, OXI, 0, 0, 0, (0, 0, 90), n=8)
grava("esteira_motor", {"corpo": p, "roda": (g, (0.712, 0.3, 0.34))})


# ------------------------------------------------------------------ cano

def flui(p, z0, z1, raio, mat, n=14, cortes=6, nivel=None, cor=None):
    an = []
    for i in range(cortes + 1):
        z = z0 + (z1 - z0) * i / cortes
        an.append([p.b.verts.new((math.sin(k / n * math.tau) * raio, Y0 + min(-math.cos(k / n * math.tau) * raio, 9 if nivel is None else nivel), z)) for k in range(n)])
    s = [0.5 - (z0 + (z1 - z0) * i / cortes) for i in range(cortes + 1)]
    for i in range(cortes):
        for k in range(n):
            f = p.b.faces.new((an[i][k], an[i][(k + 1) % n], an[i + 1][(k + 1) % n], an[i + 1][k]))
            f.material_index, f.smooth = mat, True
            for l, (a, b) in zip(f.loops, ((i, k), (i, k + 1), (i + 1, k + 1), (i + 1, k))):
                l[p.cor] = cor_de(cor) if cor else ((s[a] + 0.3) / 1.6, b / n, 0.0, 1.0)
    if mat != VID:
        for r, i in ((an[0], 0), (an[-1], cortes)):
            f = p.b.faces.new(r)
            f.material_index = mat
            for l in f.loops:
                l[p.cor] = cor_de(cor) if cor else ((s[i] + 0.3) / 1.6, 0.5, 0.0, 1.0)


def anel(p, z, r, h, cor, n=14):
    p.cl(r, h, cor, 0, Y0, z, (90, 0, 0), n=n)


def parafusos(p, z, r, e=0.032):
    for k in range(6):
        a = (k + 0.5) / 6 * math.tau
        p.cano((math.sin(a) * r, Y0 + math.cos(a) * r, z - e), (math.sin(a) * r, Y0 + math.cos(a) * r, z + e), 0.013, CLARO, n=5)


def junta(p):
    for l in (-1, 1):
        anel(p, -0.5 + l * 0.017, 0.152, 0.028, TEAL)
    parafusos(p, -0.5, 0.131)


ESM = "f1e6cc"
p = Peca()
flui(p, 0.5, 0.2, 0.112, FOSCO, cortes=1, cor=ESM); flui(p, -0.2, -0.5, 0.112, FOSCO, cortes=1, cor=ESM)
flui(p, 0.2, -0.2, 0.118, VID, cortes=1)
flui(p, 0.2, -0.2, 0.1, LIQ, 16, 6, 0.05)
for z in (0.2, -0.2):
    anel(p, z, 0.135, 0.04, OURO)
for a in (40, 140, 220, 320):
    x, h = 0.127 * math.cos(math.radians(a)), 0.127 * math.sin(math.radians(a))
    p.cano((x, Y0 + h, 0.2), (x, Y0 + h, -0.2), 0.01, OURO, n=4)
junta(p)
grava("cano_reto", {"corpo": p})
p = Peca(); flui(p, 0.5, -0.5, 0.112, FOSCO, cortes=1, cor=ESM); junta(p); grava("cano_liso", {"corpo": p})
p = Peca()
flui(p, 0.5, -0.5, 0.112, FOSCO, cortes=10, cor=ESM)
for z in (0.44, -0.44):
    anel(p, z, 0.128, 0.1, OURO)
grava("cano_dobra", {"corpo": p})
p = Peca()
p.cx((0.34, 0.12, 0.22), CONC, 0, 0.06, 0, q=0.018, v=0.03)
p.cx((0.12, Y0 - 0.2, 0.09), ACO, 0, 0.1 + (Y0 - 0.2) / 2, 0)
anel(p, 0, 0.128, 0.07, ACO)
grava("cano_pe", {"corpo": p})
p = Peca()
anel(p, -0.455, 0.19, 0.05, TEAL, 16)
anel(p, -0.41, 0.15, 0.04, OURO)
parafusos(p, -0.455, 0.165)
grava("cano_flange", {"corpo": p})
p = Peca()      # onde um cano nasce no meio do outro
p.torno([(0.02, -0.19, TEAL), (0.13, -0.17, TEAL), (0.2, -0.06, TEAL), (0.215, -0.05, OURO), (0.215, 0.05, OURO), (0.2, 0.06, TEAL), (0.13, 0.17, TEAL), (0.05, 0.2, OURO), (0.05, 0.25, OURO), (0.0, 0.25, OURO)], 0, Y0, 0, n=16)
p.cx((0.34, 0.12, 0.34), CONC, 0, 0.06, 0, q=0.018, v=0.03)
p.cx((0.12, 0.12, 0.12), ACO, 0, 0.15, 0)
grava("cano_juncao", {"corpo": p})
p = Peca()      # mesa de esferas: onde esteiras se juntam, se dividem ou se cruzam
p.cx((1.06, 0.11, 1.06), TEAL, 0, 0.515, 0, q=0.015)
p.cx((1.075, 0.022, 1.075), NATA, 0, 0.53, 0)
p.cx((0.98, 0.012, 0.98), CINZA, 0, 0.572, 0)
for i in range(7):
    for k in range(7):
        p.bola((0.042, 0.03, 0.042), CLARO, -0.39 + i * 0.13, 0.573, -0.39 + k * 0.13, sub=1, mat=METAL)
for x in (0.49, -0.49):
    for z in (0.49, -0.49):
        p.cx((0.1, 0.17, 0.1), AMAR_MESA, x, 0.6, z, q=0.015)
        p.cx((0.09, 0.44, 0.09), ACO, x * 0.84, 0.26, z * 0.84)
        p.cx((0.18, 0.09, 0.18), CONC, x * 0.84, 0.045, z * 0.84, q=0.015, v=0.03)
grava("esteira_mesa", {"corpo": p})


# ------------------------------------------------------------------ entradas e saídas das máquinas
# Aqui a origem fica no chão, na parede da máquina, e +z é para fora. "tampa" só aparece com a boca livre.
# "brilho" é o contorno que pulsa com o cano ou a esteira na mão.
AMARELO, AZUL_E = "f2b632", "3d9bd6"


def gota(p, x, y, z, r, cor):
    pts = [(math.sin(a) * r, -math.cos(a) * r) for a in (math.radians(g) for g in range(-130, 131, 26))] + [(0, r * 1.9)]
    p.prisma([(x + a, y + b) for a, b in pts], 0.02, cor, 0, 0, z)


def ovo(p, x, y, z, r, cor):
    p.prisma([(x + math.sin(a) * r * (0.92 - 0.16 * math.cos(a + math.pi)), y - math.cos(a) * r * 1.25) for a in (i / 14 * math.tau for i in range(14))], 0.02, cor, 0, 0, z)


def placa(p, y, z, cor, sai, icone, l=0.98, h=0.27):
    """A palavra no meio, o que passa à esquerda e a seta à direita: para cima sai, para baixo entra."""
    p.cx((l + 0.07, h + 0.07, 0.05), MAD2, 0, y, z, q=0.012)
    p.cx((l, h, 0.05), cor, 0, y, z + 0.012, q=0.008)
    f = z + 0.05
    p.letras("SAIDA" if sai else "ENTRADA", 0, y - 0.005, f - 0.008, l * (0.42 if sai else 0.52), 0.0, "2a1c17" if sai else "fbf7ea", None)
    if sai:
        p.cx((0.05, 0.022, 0.012), "2a1c17", 0.004, y + 0.078, f - 0.004, (0, 0, 28))
    icone(p, -l * 0.385, y - 0.018 if icone is gota else y, f - 0.006, 0.055, "fbf7ea")
    s, x = (1 if sai else -1), l * 0.385
    p.prisma([(x - 0.075, y - 0.01 * s), (x + 0.075, y - 0.01 * s), (x, y + 0.095 * s)][::s], 0.02, "fbf7ea", 0, 0, f - 0.006)
    p.cx((0.05, 0.08, 0.02), "fbf7ea", x, y - 0.045 * s, f - 0.006)


for nome, sai, cor in (("saida", 1, AMARELO), ("entrada", 0, AZUL_E)):
    p, t, b, w = Peca(), Peca(), Peca(), Peca()      # cano: bocal com registro
    anel(p, 0.02, 0.215, 0.06, ACO, 16)
    anel(p, 0.15, 0.135, 0.24, "f1e6cc", 14)
    anel(p, 0.075, 0.165, 0.05, OURO, 14)
    anel(p, 0.27, 0.205, 0.075, cor, 18)
    anel(p, 0.315, 0.175, 0.03, OURO, 16)
    parafusos(p, 0.27, 0.178, 0.052)
    p.cx((0.3, 0.1, 0.2), CONC, 0, 0.05, 0.15, q=0.015, v=0.03)
    p.cx((0.12, 0.16, 0.1), ACO, 0, 0.17, 0.15)
    for x in (0.4, -0.4):
        p.cx((0.05, 0.64, 0.05), MAD2, x, 0.66, 0.02)
    p.cx((0.85, 0.05, 0.05), MAD2, 0, 0.36, -0.01)
    placa(p, 0.98, 0.03, cor, sai, gota)
    p.cl(0.03, 0.2, ACO, 0, 0.55, 0.15, n=8)      # o volante
    w.torno([(0.115, -0.018, cor), (0.14, 0, cor), (0.115, 0.018, cor), (0.09, 0, cor)], n=16, fecha=True)
    for a in (0, 60, 120):
        w.cx((0.22, 0.02, 0.025), cor, 0, 0, 0, (0, a, 0))
    w.cl(0.035, 0.05, OURO, 0, 0.005, 0, n=8)
    w.cl(0.022, 0.05, "fbf7ea", 0.115, 0.03, 0, n=8)      # o pino mostra o giro
    anel(t, 0.335, 0.15, 0.04, cor, 18)
    gota(t, 0, Y0 - 0.02, 0.362, 0.058, "fbf7ea")
    b.torno([(0.235, -0.03, cor), (0.27, 0, cor), (0.235, 0.03, cor), (0.222, 0, cor)], 0, Y0, 0.27, (90, 0, 0), n=24, fecha=True)
    grava("boca_cano_" + nome, {"corpo": p, "tampa": t, "brilho": b, "volante": (w, (0, 0.65, 0.15))})

    p, t, b = Peca(), Peca(), Peca()      # esteira: portal com cortina de borracha
    for x in (0.565, -0.565):
        p.cx((0.11, 1.06, 0.2), TEAL, x, 0.53, 0.12, q=0.012)
        p.cx((0.13, 0.32, 0.215), cor, x, 0.82, 0.12, q=0.01)
        p.cx((0.2, 0.08, 0.28), CONC, x, 0.04, 0.12, q=0.015, v=0.03)
        for y in (0.2, 0.56):
            p.cl(0.022, 0.02, CLARO, x, y, 0.225, (90, 0, 0), n=6)
    p.cx((1.26, 0.1, 0.22), TEAL, 0, 1.09, 0.12, q=0.015)
    p.cx((1.02, 0.03, 0.1), ACO, 0, 1.03, 0.1)
    placa(p, 1.24, 0.13, cor, sai, ovo, 1.1, 0.27)
    for i in range(8):      # a cortina: tiras de borracha, por cima dos ovos
        p.cx((0.118, 0.19 + rr(-0.012, 0.012), 0.012), "2f3638", -0.434 + i * 0.124, 0.935, 0.1 + (i % 2) * 0.012, (rr(-4, 4), 0, 0))
    p.cx((1.02, 0.09, 0.1), TEAL2, 0, 0.42, 0.06)
    for x in (0.46, -0.46):      # a mesa de roletes que espera a esteira
        t.cx((0.07, 0.13, 0.5), cor, x, 0.555, 0.42, q=0.01)
        t.cx((0.05, 0.5, 0.05), ACO, x, 0.25, 0.6)
    for i in range(5):
        t.cl(0.04, 0.86, CLARO, 0, 0.565, 0.22 + i * 0.1, (0, 0, 90), n=10, mat=METAL)
    for x in (0.655, -0.655):
        b.cx((0.05, 1.42, 0.06), cor, x, 0.72, 0.23)
    for y in (1.43,):
        b.cx((1.36, 0.05, 0.06), cor, 0, y, 0.23)
    grava("boca_esteira_" + nome, {"corpo": p, "tampa": t, "brilho": b})
p = Peca()      # a mangueira que liga o latão da ordenhadeira no bocal
p.tubo([(0.34, 0.8, -0.38), (0.34, 0.72, -0.12), (0.3, 0.5, -0.02), (0.16, 0.38, -0.02), (0, Y0, -0.02)], 0.045, COURO, n=8)
p.cl(0.06, 0.08, OURO, 0.34, 0.8, -0.38, (90, 0, 0), n=10)
grava("boca_mangueira", {"corpo": p})
p = Peca()
p.prisma([(-0.32, 0.12), (0, -0.16), (0.32, 0.12), (0.32, -0.06), (0, -0.34), (-0.32, -0.06)][::-1], 0.02, "ffffff", 0, 0, 0, (90, 0, 0))
grava("seta", {"corpo": p})


# ------------------------------------------------------------------ ponta solta: a linha para aqui, e continua para +z
LARANJA, LAR2 = "f08a24", "c4621a"
p = Peca()
anel(p, -0.05, 0.155, 0.05, TEAL, 16)
anel(p, 0.0, 0.17, 0.06, LARANJA, 16)
p.torno([(0.15, 0, LARANJA), (0.13, 0.05, LARANJA), (0.07, 0.085, LARANJA), (0.0, 0.095, LARANJA)], 0, Y0, 0.03, (90, 0, 0), n=16)
p.tubo([(-0.07, Y0, 0.09), (-0.07, Y0, 0.17), (0.07, Y0, 0.17), (0.07, Y0, 0.09)], 0.018, LAR2, n=6)
for a in range(3):      # borboletas de aperto
    g = math.radians(a * 120 + 90)
    p.cx((0.05, 0.05, 0.07), OURO, math.cos(g) * 0.185, Y0 + math.sin(g) * 0.185, 0, (0, 0, a * 120), q=0.01)
p.cx((0.3, 0.1, 0.2), CONC, 0, 0.05, -0.06, q=0.015, v=0.03)
p.cx((0.12, 0.16, 0.09), ACO, 0, 0.17, -0.06)
grava("ponta_cano", {"corpo": p})
p = Peca()
for x in (0.5, -0.5):
    p.cx((0.09, 0.9, 0.09), ACO, x, 0.45, 0.05, q=0.01)
    p.cx((0.18, 0.09, 0.2), CONC, x, 0.045, 0.05, q=0.015, v=0.03)
    p.cl(0.05, 0.05, OURO, x, 0.92, 0.05, n=8)
p.cx((1.02, 0.2, 0.06), "fbf7ea", 0, 0.755, 0.05, q=0.01)      # o batente listrado
for i in range(5):
    p.prisma([(-0.05, -0.095), (0.05, -0.095), (0.1, 0.095), (0.0, 0.095)], 0.072, LARANJA, -0.42 + i * 0.2, 0.755, 0.05)
p.cx((0.94, 0.06, 0.05), "2f3638", 0, 0.66, 0.02)
grava("ponta_esteira", {"corpo": p})
