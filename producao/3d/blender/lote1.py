"""Lote 1: as formas simples do começo do jogo, agora como modelos.
Uso: blender -b --factory-startup -t 4 -P producao/3d/blender/lote1.py -- [nome ...]"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.dont_write_bytecode = True
from base import *


def disco(r, cor=LEITE, n=14):
    p = Peca()
    p.torno([(r, -0.006, cor), (r, 0.006, cor)], n=n)
    return p


def balde():
    p = Peca()
    parede = lambda y: 0.134 + y * 0.147
    p.torno([(0.13, 0.0, ACO), (0.142, 0.0, ACO), (0.146, 0.03, ZINCO), (parede(0.1) + 0.008, 0.1, CINZA), (parede(0.1) + 0.014, 0.112, CINZA), (parede(0.12) + 0.008, 0.124, ZINCO),
             (parede(0.21) + 0.008, 0.21, CINZA), (parede(0.21) + 0.014, 0.222, CINZA), (parede(0.23) + 0.008, 0.234, ZINCO),
             (parede(0.29) + 0.008, 0.29, CLARO), (0.19, 0.3, CLARO), (0.186, 0.31, CLARO), (parede(0.29), 0.298, CINZA), (parede(0.0), 0.012, CINZA2)], n=14, mat=METAL)
    for s in (1, -1):      # orelhas de ferro com rebite, onde a alça prende
        p.prisma([(-0.028, -0.035), (0.028, -0.035), (0.02, 0.03), (-0.02, 0.03)], 0.012, ACO, s * 0.187, 0.268, 0, (0, 90, 0))
        p.cl(0.009, 0.014, CLARO, s * 0.196, 0.262, 0, (0, 0, 90), n=6)
    alca = lambda a: (math.cos(a) * 0.186, 0.27 + math.sin(a) * 0.206, -math.sin(a) * 0.03)
    p.tubo([alca(i / 12 * math.pi) for i in range(13)], 0.008, ACO, n=5)
    p.tubo([alca(math.pi * k) for k in (0.38, 0.46, 0.54, 0.62)], 0.019, MAD, n=6)      # pegada de madeira
    return {"corpo": p, "leite": (disco(0.158), (0, 0.03, 0))}


def latao(p, x, y, z, e=1.0, n=12, faixa=VAGUA):
    """Latão de leite, sem a tampa. O gargalo termina em y + 0,52."""
    p.torno([(0.15, 0, CINZA), (0.166, 0.025, ZINCO), (0.166, 0.13, faixa), (0.166, 0.2, ZINCO), (0.166, 0.36, CINZA), (0.172, 0.37, CINZA), (0.166, 0.385, CLARO),
             (0.105, 0.465, ZINCO), (0.1, 0.505, CINZA), (0.122, 0.515, CINZA), (0.118, 0.525, CINZA)], x, y, z, n=n, mat=METAL, e=e)
    for s in (1, -1):
        p.tubo([(x + s * a * e, y + b * e, z) for a, b in ((0.125, 0.44), (0.17, 0.455), (0.182, 0.41), (0.162, 0.35))], 0.012 * e, CINZA2, n=4)


def tampa(e=1.0, n=12):
    p = Peca()
    p.torno([(0.095, -0.02, CINZA), (0.128, -0.02, CINZA), (0.128, 0.004, CINZA), (0.1, 0.018, CINZA2), (0.03, 0.022, CINZA2), (0.03, 0.036, CINZA2)], n=n, mat=METAL, e=e)
    return p


def carrinho():
    p = Peca()
    for i in range(5):      # assoalho de ripas
        p.cx((0.142, 0.03, 1.13), MAD, -0.296 + i * 0.148, 0.435, 0.0, (0, rr(-0.5, 0.5), 0), v=0.09)
    for z in (-0.42, 0.42):
        p.cx((0.7, 0.05, 0.07), MAD2, 0, 0.395, z)
    for s in (1, -1):
        x = s * 0.365
        p.cx((0.03, 0.09, 1.15), VAGUA, x, 0.5, 0, v=0.03)      # tábua pintada em cima da crua
        p.cx((0.028, 0.075, 1.13), MAD, x, 0.592, 0, (0.6 * s, 0, 0), v=0.05)
        for z in (-0.5, 0.48):
            p.cx((0.035, 0.27, 0.05), MAD2, s * 0.373, 0.52, z)
        p.cano((s * 0.3, 0.4, -0.6), (s * 0.31, 0.4, 0.5), 0.024, MAD2, n=5)      # varal inteiro: roda, assoalho e cabo
        p.cano((s * 0.31, 0.4, 0.5), (s * 0.33, 0.85, 1.05), 0.023, MAD2, n=6)
        p.cano((s * 0.329, 0.83, 1.02), (s * 0.336, 0.862, 1.15), 0.03, COURO, n=6)
        p.cx((0.045, 0.4, 0.05), MAD2, s * 0.32, 0.2, 0.46, (-4, 0, 0))
        p.cx((0.09, 0.03, 0.12), ACO, s * 0.32, 0.015, 0.475)
        p.cx((0.03, 0.27, 0.05), ACO, s * 0.09, 0.32, -0.6, (0, 0, 0))
    p.cx((0.64, 0.05, 0.05), MAD2, 0, 0.44, -0.6)
    p.cano((-0.32, 0.2, 0.46), (0.32, 0.2, 0.46), 0.016, MAD2, n=5)
    p.cx((0.72, 0.1, 0.03), OXI, 0, 0.51, -0.572, v=0.03)
    lat = {}
    for i, z in enumerate((-0.38, -0.01, 0.36)):
        latao(p, 0, 0.45, z, n=10)
        lat["tampa_%d" % i] = (tampa(n=10), (0, 0.985, z))
    r = Peca()      # roda de madeira com aro de ferro
    r.torno([(0.23, -0.032, CINZA2), (0.23, 0.032, CINZA2), (0.205, 0.032, MAD), (0.178, 0.026, MAD), (0.178, -0.026, MAD), (0.205, -0.032, CINZA2)], r=(0, 0, 90), n=12, fecha=True)
    for i in range(3):
        r.cx((0.03, 0.37, 0.04), MAD, 0, 0, 0, (i * 60 + 10, 0, 0), v=0.06)
    r.cl(0.05, 0.12, OXI, 0, 0, 0, (0, 0, 90), n=8)
    r.cl(0.018, 0.23, ACO, 0, 0, 0, (0, 0, 90), n=6)
    return {"corpo": p, "roda": (r, (0, 0.23, -0.62)), **lat}


def caixote():
    p = Peca()
    for i in range(5):
        p.cx((0.7, 0.018, 0.09), MAD, 0, 0.031, -0.19 + i * 0.095, (0, rr(-0.4, 0.4), 0), v=0.1)
    for x in (-0.24, 0.24):
        p.cx((0.06, 0.022, 0.47), MAD2, x, 0.011, 0)
    for s in (1, -1):
        for y, h, c in ((0.062, 0.076, MAD), (0.131, 0.05, "9a6b42")):      # duas ripas de cada lado, com vão
            p.cx((0.74, h, 0.018), c, 0, y + rr(-0.002, 0.002), s * 0.241, (0, 0, rr(-0.3, 0.3)), v=0.06)
            p.cx((0.018, h, 0.464), c, s * 0.356, y, 0, v=0.06)
        for t in (1, -1):
            p.cx((0.036, 0.13, 0.036), MAD2, s * 0.329, 0.1, t * 0.214)
            for y in (0.062, 0.131):
                p.cl(0.007, 0.006, CINZA2, s * 0.33, y, t * 0.251, (90, 0, 0), n=4)
        p.tubo([(s * 0.366, 0.128, -0.075), (s * 0.378, 0.1, -0.04), (s * 0.38, 0.093, 0), (s * 0.378, 0.1, 0.04), (s * 0.366, 0.128, 0.075)], 0.009, CREME, n=4)      # alça de corda
    return {"corpo": p}


# ------------------------------------------------------------------ venda e cozinha: a frente é +z

def lata(p, x, y, z, cor, r=0.09, h=0.24):
    p.torno([(r, 0, CINZA), (r, h * 0.16, cor), (r, h * 0.84, CINZA), (r, h, CINZA)], x, y, z, n=7)


def garrafa(p, x, y, z, cor):
    p.torno([(0.055, 0, cor), (0.055, 0.17, cor), (0.02, 0.24, cor), (0.02, 0.3, CREME), (0.02, 0.33, CREME)], x, y, z, n=6)


def vidro(p, x, y, z, cor, e=1.0):
    p.torno([(0.105, 0, cor), (0.11, 0.17, CAL), (0.085, 0.205, OXI), (0.095, 0.215, OXI), (0.095, 0.26, OXI)], x, y, z, n=6, e=e)


def saco(p, x, y, z, e=1.0, giro=0, conteudo=None):
    """Saco de pano, de boca amarrada ou aberta, com o que tem dentro à vista."""
    t = [(0.2, 0, CREME), (0.25, 0.1, CREME), (0.24, 0.3, CREME)]
    t += [(0.2, 0.42, "bfa977"), (0.22, 0.46, "bfa977"), (0.17, 0.45, conteudo), (0.05, 0.49, conteudo)] if conteudo else [(0.1, 0.44, PALHA), (0.07, 0.47, PALHA), (0.12, 0.56, CREME)]
    p.torno(t, x, y, z, (0, giro, 0), n=8, e=e)


def tabuas(p, x0, x1, y0, topo, z, n, cor, v=0.06, e=0.06, lado=False):
    """Parede de tábuas em pé. topo pode mudar ao longo dela. lado = corre no eixo z, em x = z."""
    w = (x1 - x0) / n
    for i in range(n):
        m = x0 + w * (i + 0.5)
        h = (topo(m) if callable(topo) else topo) - y0 + rr(-0.012, 0.012)
        p.cx((e, h, w * 0.965) if lado else (w * 0.965, h, e), cor, *((z, y0 + h / 2, m) if lado else (m, y0 + h / 2, z)), v=v)


def venda():
    p = Peca()
    teto = lambda z: 2.86 - (z + 0.3) * 0.158
    for z in (-1.9, -0.4, 1.1):
        p.cx((5.1, 0.05, 0.14), MAD2, 0, 0.025, z)
    for i in range(8):
        p.cx((5.2, 0.045, 0.41), MAD, 0, 0.068, -2.1 + 3.4 / 8 * (i + 0.5), v=0.09)
    tabuas(p, -2.5, 2.5, 0.09, teto(-2.0) - 0.05, -2.0, 11, CREME, 0.05)
    for s in (1, -1):
        tabuas(p, -1.97, 0.05, 0.09, lambda z: teto(z) - 0.05, s * 2.45, 5, MAD, 0.08, lado=True)
        tabuas(p, -1.97, 0.05, 0.09, 0.95, s * 2.482, 5, VAGUA, 0.05, 0.03, lado=True)      # barra pintada
        p.cx((0.15, teto(1.1) - 0.09, 0.15), MAD2, s * 2.42, 0.09 + (teto(1.1) - 0.09) / 2, 1.1, (0, 0, s * 0.6))
        p.cx((0.1, 0.1, 0.62), MAD2, s * 2.42, 2.4, 0.88, (42, 0, 0))
        p.cx((0.12, teto(0.05) - 0.14, 0.12), MAD2, s * 2.42, teto(0.05) / 2 + 0.02, 0.05)
    p.cx((4.9, 0.13, 0.11), MAD2, 0, teto(1.1) - 0.1, 1.1)
    p.cx((4.9, 0.11, 0.1), MAD2, 0, teto(-1.0) - 0.08, -1.0)
    # balcão: tábuas pintadas de verde-água, gastas embaixo
    tabuas(p, -2.3, 2.3, 0.09, 0.93, 0.6, 12, VAGUA, 0.05, 0.05)
    p.cx((4.6, 0.13, 0.03), MAD2, 0, 0.16, 0.635)
    p.cx((4.64, 0.09, 0.09), OXI, 0, 0.955, 0.6)
    for s in (1, -1):
        p.cx((0.06, 0.88, 0.5), MAD, s * 2.28, 0.53, 0.34)
    for i, z in enumerate((0.1, 0.35, 0.6)):
        p.cx((4.8, 0.06, 0.243), "a0713f", 0, 1.03, z, v=0.05)
    # estrado de quem vende
    p.cx((1.1, 0.06, 0.8), MAD, 0.3, 0.57, -0.55); p.cx((1.0, 0.46, 0.7), MAD2, 0.3, 0.32, -0.55)
    # toldo listrado, com barrado
    for i in range(9):
        x, c = -2.4 + i * 0.6, OXI if i % 2 == 0 else CAL
        p.cx((0.6, 0.05, 3.62), c, x, 2.86, -0.3, (9, 0, 0), v=0.02)
        p.prisma([(-0.3, 0), (0.3, 0), (0.3, -0.13), (0.17, -0.23), (-0.17, -0.23), (-0.3, -0.13)], 0.03, c, x, teto(1.48) + 0.01, 1.485, (4, 0, 0), v=0.02)
    # prateleiras cheias
    for k, y in enumerate((1.35, 1.95)):
        p.cx((4.5, 0.05, 0.4), MAD2, 0, y, -1.78)
        for x in (-1.7, 0, 1.7):
            p.prisma([(0, 0), (0.3, 0), (0, -0.2)], 0.04, MAD2, x, y - 0.02, -1.97, (0, -90, 0))
        fila = "llvg_ccl_gggvv_llcv" if k == 0 else "vv_gglll_cc_llgg_vl"
        for i, t in enumerate(fila):
            x, z, y1 = -2.1 + i * 4.2 / (len(fila) - 1), -1.75 + rr(-0.03, 0.05), y + 0.025
            if t == "l":
                lata(p, x, y1, z, (OXI, OURO, VERDE, AZUL)[(i * 3 + k) % 4])
            elif t == "g":
                garrafa(p, x, y1, z, ("4f6b45", "7a4a26", AZUL2)[(i + k) % 3])
            elif t == "v":
                vidro(p, x, y1, z, (PALHA2, FERR, "8f964f")[(i + k) % 3])
            elif t == "c":
                p.cx((0.2, 0.17, 0.2), (CAL2, OURO2)[i % 2], x, y1 + 0.085, z, (0, rr(-8, 8), 0)); p.cx((0.205, 0.06, 0.205), (OXI, AZUL)[i % 2], x, y1 + 0.085, z)
    # em cima do balcão, só nas pontas: o meio é de quem vende
    p.cx((0.34, 0.09, 0.26), OXI, -1.55, 1.105, 0.36, q=0.02)      # balança
    p.cl(0.03, 0.26, ACO, -1.55, 1.27, 0.36, n=6)
    p.cl(0.13, 0.05, CAL, -1.55, 1.33, 0.385, (90, 0, 0), n=10); p.cx((0.014, 0.1, 0.01), OXI, -1.54, 1.36, 0.415, (0, 0, -25))
    p.cx((0.5, 0.025, 0.04), ACO, -1.55, 1.4, 0.36)
    for s in (1, -1):
        p.torno([(0.05, 0, OURO), (0.13, 0.05, OURO), (0.12, 0.05, OURO2), (0.05, 0.015, OURO2)], -1.55 + s * 0.24, 1.41, 0.36, n=8)
    vidro(p, 1.35, 1.06, 0.42, OURO2, 1.15); vidro(p, 1.66, 1.06, 0.34, FERR, 1.15)
    for i in range(2):      # queijos na tábua
        p.torno([(0.15, 0, OURO2), (0.16, 0.03, OURO2), (0.16, 0.08, "e3cf9c"), (0.14, 0.1, "e3cf9c")], 2.05 + i * 0.02, 1.085 + i * 0.1, 0.36, n=10)
    p.cx((0.42, 0.025, 0.36), MAD2, 2.05, 1.073, 0.36)
    # pendurados na viga da frente
    for x, c in ((-1.95, OXI), (-1.72, OURO2)):
        p.cano((x, teto(1.1) - 0.1, 1.02), (x, 1.98, 1.02), 0.008, COURO, n=4)
        for i in range(4):
            p.bola((0.06, 0.055, 0.06), c, x + (-1) ** i * 0.035, 2.03 + i * 0.085, 1.02, v=0.06)
    p.cano((1.85, teto(1.1) - 0.1, 1.02), (1.85, 2.3, 1.02), 0.01, COURO, n=4)      # lampião
    p.torno([(0.08, 0, COURO), (0.08, 0.04, OURO2), (0.06, 0.16, COURO), (0.1, 0.17, COURO), (0.03, 0.24, COURO)], 1.85, 2.06, 1.02, n=8)
    # no pé dos postes
    saco(p, -2.05, 0.09, 0.98, 0.9, 10, PALHA2); saco(p, -1.6, 0.09, 1.0, 0.78, 40)
    p.cx((0.5, 0.28, 0.36), MAD, 2.02, 0.23, 0.98, (0, -6, 0), v=0.05); p.cx((0.44, 0.02, 0.3), COURO, 2.02, 0.365, 0.98, (0, -6, 0))
    for i in range(5):
        p.bola(0.075, ("c9772e", OURO)[i % 3 == 0], 1.88 + i % 3 * 0.14, 0.39, 0.91 + i // 3 * 0.14, v=0.05)
    # placa
    for x in (-1.0, 1.0):
        p.cx((0.1, 1.02, 0.1), MAD2, x, 3.09, 1.07)
    p.cx((2.56, 0.8, 0.06), MAD2, 0, 3.55, 1.15)
    for i in range(3):
        p.cx((2.4, 0.212, 0.05), CAL, 0, 3.335 + i * 0.215, 1.17, v=0.03)
    q = Peca()
    q.letras("VENDA", 0, 3.55, 1.198, 1.95)
    return {"corpo": p, "letreiro": q}


def cozinha():
    p = Peca()
    # fogão: base de pedra, dois pés de tijolo, boca funda e tampo de chapa
    p.cx((1.76, 0.1, 1.0), "8d857a", 0, 0.05, 0)
    for x, w in ((-0.58, 0.54), (0.58, 0.54)):
        p.cx((w, 0.7, 0.93), TIJ, x, 0.45, 0)
    p.cx((0.64, 0.7, 0.5), COURO, 0, 0.45, -0.2)
    p.cx((0.64, 0.17, 0.93), TIJ, 0, 0.715, 0); p.cx((0.64, 0.06, 0.93), "8a4a36", 0, 0.13, 0)
    for fi in range(6):      # fiadas de tijolo na frente e nos lados
        y = 0.145 + fi * 0.115
        for x in ([-0.72, -0.46] if fi % 2 else [-0.78, -0.58, -0.38]):
            for s in (1, -1):
                if rnd.random() < 0.72:
                    p.cx((0.2 if fi % 2 == 0 and abs(x) < 0.7 else 0.14, 0.095, 0.03), (TIJ, "b56a4b", "93492f")[rnd.randrange(3)], s * x, y, 0.466, v=0.05)
        for z in (-0.3, 0.02, 0.3):
            if rnd.random() < 0.4:
                p.cx((0.03, 0.095, 0.2), ("b56a4b", "93492f")[rnd.randrange(2)], 0.85, y, z + fi % 2 * 0.08, v=0.05)
    p.prisma([(-0.4, 0), (0.4, 0), (0.34, 0.11), (-0.34, 0.11)], 0.05, "93492f", 0, 0.63, 0.465)      # verga da boca
    p.cx((1.82, 0.06, 1.06), "8d857a", 0, 0.83, 0, q=0.012)
    p.cx((1.6, 0.02, 0.86), ACO, -0.02, 0.87, 0)
    for x, r in ((-0.15, 0.3), (0.52, 0.17)):      # bocas da chapa
        p.torno([(r, 0, COURO), (r, 0.006, COURO), (r - 0.025, 0.006, COURO), (r - 0.025, 0, COURO)], x, 0.877, 0, n=14, fecha=True)
    p.torno([(0.09, 0, COURO), (0.13, 0.07, COURO), (0.13, 0.12, OXI), (0.09, 0.19, OXI), (0.03, 0.21, COURO), (0.03, 0.24, COURO)], 0.52, 0.88, 0.02, n=8)      # chaleira
    p.cano((0.41, 0.98, 0.06), (0.33, 1.07, 0.1), 0.02, COURO, n=5, fim=0.012)
    p.tubo([(0.42, 1.04, 0.02), (0.45, 1.17, 0.02), (0.59, 1.17, 0.02), (0.62, 1.04, 0.02)], 0.01, COURO, n=4)
    for i, (x, z, g) in enumerate(((-0.12, 0.3, 12), (0.1, 0.34, -16), (0.0, 0.26, 70))):      # lenha queimando
        p.cl(0.045, 0.42, (MAD2, COURO, MAD)[i], x, 0.2 + i // 2 * 0.07, z, (90, g, 0), n=6)
    p.cl(0.12, 2.05, ACO, 0.68, 1.9, -0.3, n=8)      # chaminé
    p.cl(0.15, 0.08, CINZA2, 0.68, 0.92, -0.3, n=8); p.cl(0.135, 0.05, CINZA2, 0.68, 1.75, -0.3, n=8); p.cl(0.2, 0.1, OXI, 0.68, 2.95, -0.3, rt=0.04, n=8)
    # bancada dos potes, com lenha embaixo
    for i in range(4):
        p.cx((0.68, 0.045, 0.17), "a0713f", -1.45, 0.7775, -0.264 + i * 0.176, v=0.07)
    for x in (-1.74, -1.16):
        for z in (-0.29, 0.29):
            p.cx((0.07, 0.76, 0.07), MAD2, x, 0.38, z)
    for z in (-0.29, 0.29):
        p.cx((0.56, 0.08, 0.04), MAD2, -1.45, 0.7, z)
    p.cx((0.62, 0.03, 0.62), MAD, -1.45, 0.12, 0)
    for i in range(7):
        a, b = (i, 0) if i < 4 else (i - 3.5, 1)
        p.cl(0.068, 0.6 + rr(-0.04, 0.05), (MAD, "9c6e45", MAD2)[i % 3], -1.655 + a * 0.137, 0.2 + b * 0.118, rr(-0.02, 0.03), (90, 0, 0), n=6, v=0.05)
    # cobertura
    teto = lambda z: 2.7 - z * 0.123
    for x in (-1.5, 1.5):
        for z in (-0.9, 0.9):
            h = teto(z) - 0.08
            p.cx((0.13, h, 0.13), MAD2, x, h / 2, z, (0, 0, rr(-0.5, 0.5)), v=0.05); p.cx((0.2, 0.12, 0.2), "8d857a", x, 0.06, z)
        p.cx((0.1, 0.1, 2.2), MAD2, x, teto(0) - 0.09, 0, (7, 0, 0))
        s = 1 if x > 0 else -1
        p.cx((0.5, 0.08, 0.08), MAD2, x - s * 0.18, teto(0.9) - 0.32, 0.9, (0, 0, -45 * s))
    for z in (0.9, -0.9):
        p.cx((3.2, 0.11, 0.1), MAD2, 0, teto(z) - 0.14, z)
    for i in range(12):      # telhas de barro, como as da casa
        for k in range(3):
            z = -0.76 + k * 0.75
            p.cx((0.29, 0.05, 0.8), "a34a34", -1.562 + i * 0.284, teto(z) + i % 2 * 0.035 - k * 0.004, z, (9, 0, 0), v=0.09)
    # utensílios na trave de trás
    p.cano((-0.75, 1.75, -0.86), (0.4, 1.75, -0.86), 0.014, ACO, n=5)
    for x in (-1.5, 1.5):
        p.cano((x, 1.75, -0.88), (x * 0.5 if x < 0 else 0.4, 1.75, -0.86), 0.014, ACO, n=5)
    p.cl(0.15, 0.04, COURO, -0.6, 1.46, -0.84, (90, 0, 0), n=10); p.cx((0.03, 0.2, 0.02), COURO, -0.6, 1.67, -0.84)
    p.cx((0.025, 0.26, 0.015), CLARO, -0.22, 1.62, -0.84); p.bola((0.05, 0.05, 0.035), CLARO, -0.22, 1.47, -0.83)
    p.cx((0.025, 0.24, 0.015), MAD, 0.08, 1.63, -0.84); p.cx((0.07, 0.12, 0.015), MAD, 0.08, 1.47, -0.84)
    # placa pendurada na viga
    for x in (-0.42, 0.42):
        p.cano((x, 2.46, 0.97), (x, 2.36, 0.97), 0.01, COURO, n=4)
    p.cx((1.16, 0.27, 0.035), MAD2, 0, 2.25, 0.97); p.cx((1.09, 0.2, 0.03), CAL, 0, 2.25, 0.98)
    q = Peca()
    q.letras("COZINHA", 0, 2.25, 0.998, 0.94)
    f = Peca()      # brasa e labaredas baixas
    for x, z, r in ((-0.14, 0.4, 0.07), (0.0, 0.43, 0.08), (0.13, 0.4, 0.065), (0.05, 0.33, 0.08), (-0.07, 0.32, 0.07)):
        f.bola((r, r * 0.55, r * 0.8), OURO, x, -0.085, z - 0.38, mat=LUZ)
    for x, h, g in ((-0.13, 0.17, 8), (-0.02, 0.25, -5), (0.1, 0.19, 6)):
        f.cl(0.05, h, OURO, x, -0.07 + h / 2, -0.02, (0, 0, g), rt=0.0, n=5, mat=LUZ)
    return {"corpo": p, "fogo": (f, (0, 0.27, 0.38)), "letreiro": q}


# ------------------------------------------------------------------ panelas, ordenhadeira e o que é de mão

def colher(r, h):
    p = Peca()
    a, b = Vector((r * 0.55, -0.1, 0)), Vector((r * 0.8, 0.5, 0))
    p.cano(a, b, 0.013, MAD, n=6, fim=0.017)
    g = -math.degrees(math.atan2(b.x - a.x, b.y - a.y))
    p.cx((0.075, 0.13, 0.018), MAD, *(a + (b - a) * 0.03), (0, 0, g), q=0.007)
    return p, (0, h, 0)


def panela_pequena():
    """Ferro preto, barriguda, com argolas."""
    p = Peca()
    p.torno([(0.165, 0, PRETO), (0.212, 0.045, PRETO), (0.23, 0.13, "332c29"), (0.224, 0.215, "332c29"), (0.236, 0.235, "3d3633"), (0.236, 0.26, "3d3633"), (0.219, 0.26, PRETO), (0.219, 0.19, PRETO), (0.195, 0.05, PRETO), (0.15, 0.015, PRETO)], n=14)
    for s in (1, -1):
        p.tubo([(s * 0.22, 0.2, -0.07), (s * 0.3, 0.215, -0.075), (s * 0.33, 0.218, 0), (s * 0.3, 0.215, 0.075), (s * 0.22, 0.2, 0.07)], 0.012, PRETO, n=5)
    return {"corpo": p, "leite": (disco(0.212), (0, 0.21, 0)), "colher": colher(0.23, 0.21)}


def panela_grande():
    """Alumínio batido, reto e claro, com alças de tacho e fundo queimado."""
    p = Peca()
    p.torno([(0.335, 0, CINZA2), (0.355, 0.02, CINZA2), (0.36, 0.05, CINZA), (0.36, 0.085, CLARO), (0.36, 0.3, ZINCO), (0.367, 0.312, ZINCO), (0.36, 0.325, CLARO), (0.36, 0.395, "d8dedf"), (0.38, 0.41, "d8dedf"), (0.374, 0.42, "d8dedf"), (0.348, 0.41, ZINCO), (0.34, 0.015, CINZA)], n=14, mat=METAL)
    for s in (1, -1):
        for z in (-0.09, 0.09):
            p.cx((0.02, 0.06, 0.05), CINZA2, s * 0.362, 0.33, z)
        p.tubo([(s * 0.36, 0.33, -0.09), (s * 0.43, 0.35, -0.085), (s * 0.455, 0.355, 0), (s * 0.43, 0.35, 0.085), (s * 0.36, 0.33, 0.09)], 0.014, CINZA2, n=5)
    p.cx((0.1, 0.055, 0.012), OURO, 0, 0.2, 0.355)
    return {"corpo": p, "leite": (disco(0.338), (0, 0.34, 0)), "colher": colher(0.36, 0.34)}


def ordenhadeira():
    p = Peca()
    # estrado de tábuas em cima de dois paus
    for z in (-0.27, 0.27):
        p.cx((0.95, 0.06, 0.09), MAD2, 0, 0.03, z, v=0.04)
    for i in range(6):
        p.cx((0.15, 0.035, 0.75), MAD, -0.395 + i * 0.158, 0.0775, 0, (0, rr(-0.5, 0.5), 0), v=0.09)
    # motor: cárter verde, cilindro com aletas, tanque vermelho e escapamento
    x = -0.2
    p.cx((0.36, 0.06, 0.44), ACO, x, 0.125, -0.02)
    p.cx((0.31, 0.24, 0.36), VERDE, x, 0.27, -0.02, q=0.03)
    p.cx((0.2, 0.03, 0.02), OURO, x, 0.34, 0.165)
    p.cl(0.085, 0.1, VERDE, x, 0.35, 0.19, (90, 0, 0), n=10); p.cl(0.028, 0.16, CLARO, x, 0.35, 0.26, (90, 0, 0), n=8, mat=METAL)
    p.cl(0.07, 0.17, ACO, x, 0.45, -0.1, n=8)
    for i in range(4):
        p.cl(0.1, 0.016, CINZA, x, 0.41 + i * 0.036, -0.1, n=10, mat=METAL)
    p.cl(0.085, 0.045, VERDE, x, 0.55, -0.1, n=8)
    p.cl(0.022, 0.05, CAL, x, 0.595, -0.1, n=6); p.cl(0.01, 0.04, OURO, x, 0.63, -0.1, n=5)
    for z in (-0.02, 0.12):
        p.cx((0.03, 0.2, 0.03), ACO, x - 0.12, 0.47, z)
    p.torno([(0.05, -0.15, OXI), (0.085, -0.13, OXI), (0.085, 0.07, OURO), (0.085, 0.1, OXI), (0.085, 0.13, OXI), (0.05, 0.15, OXI)], x - 0.1, 0.62, 0.05, (90, 0, 0), n=10)
    p.cl(0.028, 0.04, CLARO, x - 0.1, 0.715, 0.05, n=6)
    p.tubo([(x + 0.06, 0.52, -0.12), (x + 0.13, 0.52, -0.16), (x + 0.15, 0.56, -0.18), (x + 0.15, 0.7, -0.18), (x + 0.15, 0.77, -0.23)], 0.022, FERR, n=6)
    p.cl(0.042, 0.13, FERR, x + 0.15, 0.62, -0.18, n=8)
    # bomba de vácuo atrás, com a correia
    p.cl(0.075, 0.14, OXI, 0.03, 0.2, -0.24, (90, 0, 0), n=10); p.cx((0.16, 0.06, 0.14), ACO, 0.03, 0.125, -0.24)
    for a, b in (((x, 0.42, -0.32), (0.03, 0.27, -0.32)), ((x, 0.28, -0.32), (0.03, 0.14, -0.32))):
        p.cano(a, b, 0.012, COURO, n=4)
    p.cl(0.075, 0.03, CINZA2, x, 0.35, -0.32, (90, 0, 0), n=10); p.cl(0.07, 0.03, CINZA2, 0.03, 0.205, -0.32, (90, 0, 0), n=10)
    p.cl(0.03, 0.16, ACO, x, 0.35, -0.26, (90, 0, 0), n=6)
    # latão do leite, com tampa, relógio de vácuo e mangueira da bomba
    latao(p, 0.28, 0.095, 0, 1.2, n=12, faixa=OXI)
    p.torno([(0.14, 0.725, CINZA2), (0.155, 0.725, CINZA2), (0.155, 0.75, CINZA2), (0.12, 0.768, ACO), (0.04, 0.772, ACO)], 0.28, 0, 0, n=12, mat=METAL)
    p.cx((0.09, 0.03, 0.07), OURO, 0.3, 0.784, 0.05)
    p.cl(0.062, 0.03, ACO, 0.37, 0.66, 0.165, (72, 28, 0), n=10); p.cl(0.05, 0.034, CAL2, 0.371, 0.661, 0.168, (72, 28, 0), n=10)
    p.tubo([(0.05, 0.27, -0.24), (0.07, 0.42, -0.25), (0.13, 0.62, -0.2), (0.2, 0.76, -0.1), (0.25, 0.77, -0.06)], 0.014, COURO, n=5)
    # volante: pesado, com raios e manivela
    r = Peca()
    r.torno([(0.2, -0.03, OXI), (0.2, 0.03, OXI), (0.192, 0.036, OURO), (0.178, 0.036, OXI), (0.15, 0.03, OXI), (0.15, -0.03, OXI)], r=(90, 0, 0), n=16, fecha=True)
    for i in range(4):
        r.cx((0.036, 0.15, 0.03), OXI, *(Matrix.Rotation(math.radians(i * 90), 3, "Z") @ Vector((0, 0.085, 0))), (0, 0, i * 90), v=0.03)
    r.cl(0.045, 0.08, ACO, 0, 0, 0, (90, 0, 0), n=8); r.cl(0.022, 0.1, CLARO, 0, 0, 0.005, (90, 0, 0), n=6, mat=METAL)
    r.cl(0.014, 0.09, MAD, 0.172, 0, 0.06, (90, 0, 0), n=6)
    # mangueira até a teta: coletor e quatro teteiras
    m = Peca()
    tx, ty, tz = -1.7, 0.52, -0.48
    m.tubo([(0.28, 0.765, 0), (0.26, 0.85, -0.01), (0.17, 0.91, -0.04), (0.0, 0.92, -0.08), (-0.25, 0.88, -0.14), (-0.55, 0.74, -0.22), (-0.85, 0.54, -0.3), (-1.15, 0.36, -0.38), (-1.42, 0.27, -0.45), (-1.6, 0.27, -0.48), (tx, 0.32, tz)], 0.02, COURO, n=5)
    m.torno([(0.02, -0.035, CLARO), (0.05, -0.015, CLARO), (0.05, 0.015, OXI), (0.03, 0.04, OXI)], tx, 0.35, tz, n=8, mat=METAL)
    for a in (-1, 1):
        for b in (-1, 1):
            c = (tx + a * 0.05, tz + b * 0.05)
            m.tubo([(tx + a * 0.03, 0.35, tz + b * 0.03), (c[0], 0.43, c[1])], 0.009, COURO, n=4)
            m.torno([(0.016, 0.42, CLARO), (0.026, 0.435, CLARO), (0.026, 0.53, COURO), (0.028, 0.535, COURO), (0.028, 0.555, COURO)], c[0], 0, c[1], n=6, mat=METAL)
    return {"corpo": p, "roda": (r, (-0.2, 0.35, 0.3)), "mangueira": m}


def banquinho():
    p = Peca()
    p.torno([(0.19, 0.335, MAD2), (0.215, 0.345, MAD2), (0.215, 0.375, "a0713f"), (0.2, 0.39, "a0713f"), (0.12, 0.38, "94683d")], n=10)
    pes = [Vector((math.cos(a), 0, math.sin(a))) for a in (math.radians(90 + i * 120) for i in range(3))]
    for d in pes:
        p.cano(d * 0.12 + Vector((0, 0.345, 0)), d * 0.245 + Vector((0, 0.0, 0)), 0.03, MAD, n=6, fim=0.02, v=0.06)
    for i in range(3):
        a, b = (pes[k] * 0.195 + Vector((0, 0.14, 0)) for k in (i, (i + 1) % 3))
        p.cano(a, b, 0.011, MAD2, n=5)
    return {"corpo": p}


def estaca():
    """Pau roliço, torto, lascado em cima, com a corda dada em volta."""
    p = Peca()
    m = lambda y: onde((-0.032 + y * 0.075, y, 0.01 * math.sin(y * 5)), (0, y * 25, -4))
    aneis = []
    perfil = [(0.1, 0.0, MAD2), (0.09, 0.12, MAD), (0.084, 0.5, MAD), (0.09, 0.86, MAD), (0.096, 0.97, "c39a62"), (0.055, 1.045, "c39a62")]
    for r, y, _ in perfil:
        aneis.append([p.b.verts.new(m(y) @ Vector((math.cos(a) * r, (0.02 if k % 3 == 0 else 0) * (y > 0.95), math.sin(a) * r))) for k, a in ((k, k / 8 * math.tau) for k in range(8))])
    for q, a, b in zip(perfil, aneis, aneis[1:]):
        for k in range(8):
            p.face((a[k], b[k], b[(k + 1) % 8], a[(k + 1) % 8]), cor_de(q[2], 0.06))
    p.face(aneis[0], MAD2); p.face(aneis[-1], "c39a62")
    for i in range(3):
        y = 0.655 + i * 0.043
        p.torno([(0.084, -0.019, PALHA2), (0.113, 0, "d9bd85"), (0.084, 0.019, PALHA2)], *(m(y) @ Vector((0, 0, 0))), (3 - i * 3, i * 20, -4 + i * 3), n=8, fecha=True)
    p.tubo([(0.1, 0.68, 0.055), (0.105, 0.55, 0.07)], 0.015, "d9bd85", n=4)
    return {"corpo": p}


def corda():
    """Maço de corda: voltas soltas, cada uma no seu lugar, presas por um nó em cima."""
    p = Peca()
    voltas = ((0.132, 0.0, 0.0, -0.042, 7), (0.118, 0.006, -0.012, -0.016, -9), (0.13, -0.004, -0.002, 0.012, 5), (0.112, 0.004, 0.012, 0.04, -7))
    for i, (R, dx, dy, z, g) in enumerate(voltas):
        m = onde((dx, dy, z), (g * 0.8, g, 0))
        p.tubo([m @ Vector((math.cos(a) * R * (0.96 if i % 2 else 1), math.sin(a) * R, 0)) for a in (math.radians(k * 30 + i * 13) for k in range(12))], 0.0135, "d9bd85", n=5, fecha=True, cor2="cbab70")
    for k in (-0.013, 0.013):      # nó
        p.tubo([(k, 0.146, -0.05), (k, 0.15, 0.0), (k * 1.2, 0.146, 0.052), (k * 1.4, 0.098, 0.056)], 0.011, PALHA2, n=4)
    return {"corpo": p}


ITENS = {f.__name__: f for f in (balde, carrinho, caixote, venda, cozinha, panela_pequena, panela_grande, ordenhadeira, banquinho, estaca, corda)}
if __name__ == "__main__":
    pedidos = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    for i, (nome, f) in enumerate(ITENS.items()):
        if not pedidos or nome in pedidos:
            rnd.seed(7 + i)
            grava(nome, f())
