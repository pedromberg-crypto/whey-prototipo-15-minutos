"""Lote 2: a próxima etapa do jogo. Ovos, mexedor e a primeira caminhonete.
Uso: blender -b --factory-startup -t 4 -P producao/3d/blender/lote2.py -- [nome ...]"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.dont_write_bytecode = True
from base import *

VIDRO, FAROL, BICO, CRISTA = "bcd6dc", "f7e7b0", "d98a2e", "b23a2a"


def ovo(cor=CAL2, e=1.0, r=(0, 0, 0)):
    p = Peca()
    p.torno([(0.022, -0.058, cor), (0.045, -0.03, cor), (0.046, 0.002, cor), (0.034, 0.038, cor), (0.014, 0.06, cor)], r=r, n=6, e=e)
    return p


OVOS = (CAL2, "e6c9a0", CAL2, "dcb486", "e6c9a0", CAL2)


def galinheiro():
    """Casinha de tábua em palafita. Seis ninhos na frente, na altura da mão; portinha e rampa do lado."""
    p = Peca()
    teto = lambda z: 2.5 - z * 0.105
    X, F, T = 1.72, -0.95, 1.4      # meia largura, frente e fundo
    for x in (-X + 0.05, 0, X - 0.05):
        for z in (F + 0.05, T - 0.05):
            p.cx((0.14, 0.66, 0.14), MAD2, x, 0.33, z, v=0.05); p.cx((0.26, 0.08, 0.26), "8d857a", x, 0.04, z)
    p.cx((2 * X + 0.1, 0.1, T - F + 0.1), MAD2, 0, 0.66, (F + T) / 2)
    p.cx((2 * X - 0.12, 1.5, T - F - 0.12), COURO, 0, 1.46, (F + T) / 2)      # o escuro de dentro
    cores = (MAD, "9b7046", MAD, VAGUA, "9b7046", MAD)
    n = 10
    for i in range(n):      # frente e fundo
        x = -X + 2 * X / n * (i + 0.5)
        porta, janela = i in (0, 1), 3 <= i <= 8
        h = teto(F) - 0.71 - 0.06
        if porta:
            p.cx((0.33, h - 0.85, 0.05), cores[i % 6], x, 0.71 + 0.85 + (h - 0.85) / 2, F, v=0.05)
        elif janela:
            p.cx((0.33, 0.82, 0.05), cores[i % 6], x, 1.12, F, v=0.05)
            p.cx((0.33, 0.33, 0.05), cores[(i + 1) % 6], x, teto(F) - 0.06 - 0.165, F, v=0.05)
        else:
            p.cx((0.33, h, 0.05), cores[i % 6], x, 0.71 + h / 2, F, v=0.05)
        h = teto(T) - 0.77
        p.cx((0.33, h, 0.05), cores[(i + 2) % 6], x, 0.71 + h / 2, T, (0, 0, rr(-0.5, 0.5)), v=0.05)
    for s in (1, -1):
        for i in range(7):
            z = F + (T - F) / 7 * (i + 0.5)
            h = teto(z) - 0.77
            p.cx((0.05, h, 0.32), cores[(i + (s > 0) * 2) % 6], s * X, 0.71 + h / 2, z, (rr(-0.5, 0.5), 0, 0), v=0.05)
        for z in (F, T):
            p.cx((0.1, teto(z) - 0.68, 0.1), MAD2, s * X, 0.68 + (teto(z) - 0.68) / 2, z)
    # janela de tela na frente
    y0, y1, x0, x1 = 1.53, teto(F) - 0.39, -X + 2 * X / n * 3, X - 2 * X / n
    for k in range(11):
        p.cx((0.012, y1 - y0, 0.012), CINZA, x0 + (x1 - x0) * k / 10, (y0 + y1) / 2, F - 0.02)
    for k in range(1, 4):
        p.cx((x1 - x0, 0.012, 0.012), CINZA, (x0 + x1) / 2, y0 + (y1 - y0) * k / 4, F - 0.025)
    for y in (y0, y1):
        p.cx((x1 - x0 + 0.1, 0.06, 0.06), CAL, (x0 + x1) / 2, y, F - 0.02)
    # portinha com batente vermelho e rampa
    px = -X + 2 * X / n
    for s in (1, -1):
        p.cx((0.06, 0.88, 0.06), OXI, px + s * 0.31, 1.14, F - 0.02)
    p.cx((0.7, 0.07, 0.06), OXI, px, 1.59, F - 0.02)
    p.cx((0.5, 0.6, 0.03), OXI, px, 1.95, F - 0.035); p.cx((0.36, 0.05, 0.02), CAL, px, 1.95, F - 0.055)      # tampa levantada
    p.cx((0.46, 0.05, 1.0), MAD, px, 0.37, F - 0.4, (-41, 0, 0), v=0.04)
    for k in range(5):
        d = -0.38 + k * 0.19
        p.cx((0.46, 0.035, 0.045), CAL, px, 0.4 - d * -0.656, F - 0.42 + d * 0.755, (-41, 0, 0))
    # ninhos: caixa de seis vãos, com palha
    w, nx = 0.385, 0.35
    a, b = nx - 3 * w, nx + 3 * w
    zf, zb = F - 0.46, F - 0.02
    p.cx((b - a + 0.06, 0.045, 0.48), MAD2, nx, 0.86, (zf + zb) / 2)
    p.cx((b - a + 0.06, 0.13, 0.035), OXI, nx, 0.9, zf - 0.005, v=0.03)
    p.cx((b - a + 0.1, 0.035, 0.06), CAL, nx, 0.972, zf - 0.005)
    for i in range(7):
        p.prisma([(0, 0), (0.44, 0), (0.44, 0.42), (0.3, 0.42), (0, 0.14)], 0.035, MAD, a + i * w, 0.86, zf, (0, -90, 0), v=0.06)
    p.cx((b - a + 0.1, 0.035, 0.3), VAGUA, nx, 1.4, F - 0.17, (-24, 0, 0))      # tampa dos ninhos, aberta
    for x in (a + 0.12, b - 0.12):
        p.cano((x, 1.24, F - 0.1), (x, 1.36, F - 0.27), 0.012, ACO, n=4)
        p.cano((x, 0.84, zf + 0.06), (x, 0.7, F - 0.02), 0.025, MAD2, n=5)
    ovos = {}
    for i in range(6):
        x, z = b - w * (i + 0.5), (zf + zb) / 2 - 0.03
        p.torno([(0.165, 0.875, PALHA), (0.175, 0.93, PALHA2), (0.14, 0.965, OURO2), (0.07, 0.925, PALHA2)], x, 0, z, (0, i * 17, 0), n=8, sz=1.1, trama=PALHA2)
        for k in range(3):
            g = rr(0, 360)
            p.cx((0.16, 0.01, 0.018), OURO2, x + math.cos(g) * 0.11, 0.965, z + math.sin(g) * 0.12, (rr(-14, 14), g, rr(-14, 14)))
        ovos["ovo_%d" % (i + 1)] = (ovo(OVOS[i], 1.25, (62, i * 47, 12)), (x, 0.985, z))
    # telhado de zinco, com folhas de ferrugem
    for i in range(9):
        p.cx((0.47, 0.045, 3.5), FERR if i in (2, 6) else ZINCO, -1.77 + i * 0.4425, teto(0) + 0.055 + i % 2 * 0.035, 0, (6, 0, 0), v=0.04)
    for z in (F, T):
        p.cx((3.7, 0.1, 0.1), MAD2, 0, teto(z) - 0.02, z)
    for x in (-X, X):
        p.cx((0.09, 0.09, 3.3), MAD2, x, teto(0) - 0.01, 0, (6, 0, 0))
    for x in (-0.75, 0.6):
        p.cx((0.34, 0.12, 0.3), TIJ, x, teto(0.9) + 0.17, 0.9, (6, 14, 0))
    # cocho de milho e bebedouro
    p.cx((0.8, 0.05, 0.24), MAD, 0.5, 0.05, -1.45); p.cx((0.74, 0.05, 0.16), OURO, 0.5, 0.085, -1.45)
    for s in (1, -1):
        p.cx((0.8, 0.11, 0.03), MAD2, 0.5, 0.085, -1.45 + s * 0.12, (s * 14, 0, 0)); p.cx((0.03, 0.12, 0.26), MAD2, 0.5 + s * 0.4, 0.07, -1.45)
    p.torno([(0.2, 0, OXI), (0.21, 0.05, OXI), (0.17, 0.05, AZUL), (0.12, 0.045, CAL), (0.12, 0.26, CAL), (0.05, 0.33, OXI), (0.05, 0.36, OXI)], 1.35, 0, -1.4, n=9)
    return {"corpo": p, **ovos}


def galinha():
    p = Peca()
    pena, asa = "b0683a", "8a4a2a"
    p.casco([(-0.155, 0.225, 0.028, 0.03, PALHA2), (-0.125, 0.215, 0.07, 0.075, pena), (-0.05, 0.2, 0.1, 0.095, pena), (0.035, 0.203, 0.104, 0.093, pena), (0.095, 0.225, 0.08, 0.075, asa), (0.14, 0.26, 0.04, 0.045, asa)], 8)
    for s in (1, -1):      # asas em duas camadas
        p.prisma([(-0.085, 0.03), (-0.03, 0.055), (0.06, 0.045), (0.125, 0.0), (0.06, -0.04), (-0.04, -0.045)], 0.024, asa, s * 0.1, 0.215, 0.0, (0, -90 - s * 7, 0), v=0.03)
        p.prisma([(-0.07, 0.02), (-0.02, 0.04), (0.045, 0.025), (0.06, 0.0), (0.0, -0.025), (-0.05, -0.022)], 0.02, PALHA2, s * 0.115, 0.225, -0.012, (0, -90 - s * 7, 0))
    for x, g, l, c in ((-0.028, 38, 0.15, COURO), (0.028, 38, 0.15, COURO), (0.0, 26, 0.175, "2f4a42"), (-0.016, 52, 0.125, asa), (0.016, 52, 0.125, asa)):
        a = math.radians(g)
        p.cx((0.02, l, 0.062), c, x, 0.262 + math.cos(a) * l / 2, 0.112 + math.sin(a) * l / 2, (g, 0, 0), q=0.008 if x == 0 else 0)
    c = Peca()
    c.torno([(0.066, -0.055, PALHA2), (0.052, 0.01, PALHA2), (0.038, 0.055, OURO2), (0.041, 0.085, OURO2), (0.036, 0.11, OURO2), (0.018, 0.125, OURO2)], 0, 0, 0, (-7, 0, 0), n=8)
    c.cl(0.019, 0.058, BICO, 0, 0.075, -0.07, (-98, 0, 0), rt=0.002, n=5)
    c.prisma([(-0.036, 0), (0.034, -0.005), (0.042, 0.03), (0.02, 0.02), (0.012, 0.047), (-0.006, 0.024), (-0.018, 0.05), (-0.03, 0.022)], 0.014, CRISTA, 0, 0.113, -0.018, (0, 90, 0))
    for s in (1, -1):
        c.bola((0.008, 0.02, 0.012), CRISTA, s * 0.012, 0.04, -0.054, sub=1)
        c.cx((0.008, 0.015, 0.015), COURO, s * 0.037, 0.088, -0.028)
    pes = {}
    for nome, s in (("pe_e", -1), ("pe_d", 1)):
        q = Peca()
        q.torno([(0.02, -0.055, pena), (0.036, -0.02, pena), (0.03, 0.02, pena)], n=6)
        q.cano((0, -0.045, 0), (0, -0.132, 0.008), 0.0085, BICO, n=5)
        for g in (-28, 0, 28):
            q.cx((0.012, 0.012, 0.062), BICO, math.sin(math.radians(-g)) * 0.028, -0.134, -0.022 * math.cos(math.radians(g)), (0, g, 0))
        q.cx((0.011, 0.011, 0.032), BICO, 0, -0.134, 0.022)
        pes[nome] = (q, (s * 0.048, 0.14, 0.0))
    return {"corpo": p, "cabeca": (c, (0, 0.26, -0.115)), **pes}


def cesta():
    p = Peca()
    # trançado: xadrez de duas palhas, por fora e na beirada
    p.torno([(0.165, 0.0, PALHA), (0.185, 0.012, PALHA), (0.212, 0.06, PALHA), (0.228, 0.11, PALHA), (0.236, 0.16, PALHA), (0.232, 0.195, PALHA), (0.212, 0.195, PALHA), (0.208, 0.15, PALHA)], n=14, sz=0.74, trama=PALHA2)
    p.tubo([(math.cos(a) * 0.23, 0.2 + (i % 2) * 0.006, math.sin(a) * 0.17) for i, a in ((i, i / 12 * math.tau) for i in range(12))], 0.015, PALHA2, n=4, fecha=True, cor2=PALHA)
    p.torno([(0.206, 0.12, OURO2), (0.15, 0.142, OURO2), (0.02, 0.128, OURO2)], n=9, sz=0.72)      # cama de palha
    for i in range(4):
        a = i * 1.6 + 0.3
        p.cx((0.13, 0.007, 0.012), (OURO2, PALHA2)[i % 2], math.cos(a) * 0.15, 0.15, math.sin(a) * 0.1, (rr(-10, 10), rr(0, 180), rr(-10, 16)))
    alca = [(math.cos(a) * 0.226, 0.17 + math.sin(a) * 0.235, 0) for a in (i / 10 * math.pi for i in range(11))]
    p.tubo(alca, 0.014, PALHA, n=5, cor2=PALHA2)
    p.tubo([(x, y + 0.003, z) for x, y, z in alca[4:7]], 0.021, OXI, n=6)      # pano na pegada
    ovos = {}
    for i in range(6):
        x, z = (i % 3 - 1) * 0.108 + (0.012 if i > 2 else -0.012), (0.058 if i > 2 else -0.058)
        ovos["ovo_%d" % (i + 1)] = (ovo(OVOS[i], 1.0, (68, i * 53 + 20, 8)), (x, 0.178 + (0.006 if i % 3 == 1 else 0), z))
    return {"corpo": p, **ovos}


def pote_ovo():
    """A forma do pote de whey, com faixa amarela e um ovo no rótulo, dos dois lados."""
    p = Peca()
    p.torno([(0.155, -0.21, CAL2), (0.17, -0.19, CAL2), (0.17, -0.145, OURO), (0.17, 0.045, CAL2), (0.17, 0.07, CAL2), (0.135, 0.11, CAL2), (0.156, 0.11, COURO), (0.156, 0.19, COURO), (0.14, 0.21, COURO)], n=12, onda=(6, 7))
    for s in (1, -1):
        def forma(pts, cor, d):
            p.face([(s * (0.166 + d), y - 0.05, s * z) for z, y in pts], cor)
        roda = lambda rx, n: [(math.cos(i / n * math.tau) * rx, math.sin(i / n * math.tau) * rx) for i in range(n)]
        forma(roda(0.083, 12), OXI, 0.004)
        def casca(k, dx=0.0, dy=0.0):
            return [(dx + math.cos(a) * (0.047 - 0.011 * math.sin(a)) * k, dy + math.sin(a) * (0.074 if math.sin(a) > 0 else 0.046) * k - 0.012) for a in (i / 12 * math.tau for i in range(12))]
        forma(casca(1.0), "e0cfae", 0.006)
        forma(casca(0.88, 0.004, 0.003), "fdfaf0", 0.008)
        forma([(-0.022, 0.016), (-0.012, 0.036), (-0.018, 0.038), (-0.03, 0.018)], CAL2, 0.0095)
    return {"corpo": p}


def mexedor():
    """Cavalete de ferro em cima da panela grande, com motor de um lado e engrenagem no meio."""
    p = Peca()
    for s in (1, -1):      # dois pés de cada lado, por fora das alças
        x = s * 0.515
        p.cx((0.06, 0.03, 0.78), MAD2, x, 0.015, 0)
        for z in (-0.3, 0.3):
            p.cano((x, 0.02, z), (x, 0.62, z * 0.35), 0.02, ACO, n=6)
        p.cx((0.05, 0.05, 0.3), ACO, x, 0.62, 0)
        p.cx((0.03, 0.03, 0.44), ACO, x, 0.27, 0)
    p.cx((1.08, 0.055, 0.2), OXI, 0, 0.665, 0, q=0.012)
    p.cx((1.08, 0.02, 0.05), OURO, 0, 0.7, -0.085)
    # motor
    p.cl(0.115, 0.26, VERDE, -0.3, 0.83, 0.0, (0, 0, 90), n=12)
    for i in range(4):
        p.cl(0.127, 0.014, VERDE, -0.38 + i * 0.05, 0.83, 0, (0, 0, 90), n=12)
    p.cl(0.09, 0.05, ACO, -0.455, 0.83, 0, (0, 0, 90), n=10); p.cx((0.2, 0.05, 0.17), ACO, -0.3, 0.715, 0)
    p.cx((0.11, 0.07, 0.09), CREME, -0.32, 0.965, 0); p.cl(0.02, 0.03, OXI, -0.32, 1.012, 0, n=6)
    p.cl(0.024, 0.12, CLARO, -0.12, 0.83, 0, (0, 0, 90), n=6, mat=METAL)
    p.cl(0.05, 0.07, OURO, -0.075, 0.83, 0, (0, 0, 90), n=8)      # pinhão
    # mancais da engrenagem e do eixo da pá
    for z in (-0.075, 0.075):
        p.prisma([(-0.06, 0), (0.06, 0), (0.035, 0.2), (-0.035, 0.2)], 0.025, ACO, 0.13, 0.69, z)
    p.cano((0.13, 0.86, -0.11), (0.13, 0.86, 0.11), 0.018, CLARO, METAL, 6)
    p.torno([(0.06, 0.69, ACO), (0.06, 0.73, ACO), (0.035, 0.75, ACO), (0.035, 0.63, ACO)], n=8, fecha=True)
    p.torno([(0.05, 0.6, ACO), (0.05, 0.64, ACO), (0.03, 0.65, ACO)], n=8)
    p.torno([(0.055, 0.7, CAL), (0.06, 0.78, OURO), (0.03, 0.83, OURO), (0.03, 0.85, OURO)], 0.42, 0, 0, n=8)      # copo de óleo
    p.tubo([(-0.44, 0.76, 0.06), (-0.52, 0.72, 0.12), (-0.525, 0.5, 0.13), (-0.525, 0.1, 0.24)], 0.012, COURO, n=4)
    # engrenagem dentada, de ferro vermelho
    r = Peca()
    pts = []
    for k in range(12):
        for d, R in ((0.0, 0.18), (0.1, 0.225), (0.4, 0.225), (0.5, 0.18)):
            a = (k + d) / 12 * math.tau
            pts.append((math.cos(a) * R, math.sin(a) * R))
    r.prisma(pts, 0.05, OXI)
    r.cl(0.135, 0.056, FERR, 0, 0, 0, (90, 0, 0), n=12); r.cl(0.05, 0.085, OURO, 0, 0, 0, (90, 0, 0), n=8)
    for k in range(5):
        a = k / 5 * math.tau
        r.cl(0.025, 0.06, COURO, math.cos(a) * 0.092, math.sin(a) * 0.092, 0, (90, 0, 0), n=6)
    # pá: eixo e âncora de madeira, que raspa o fundo
    q = Peca()
    q.cl(0.018, 0.68, CLARO, 0, 0.44, 0, n=8, mat=METAL)
    q.cl(0.04, 0.07, ACO, 0, 0.5, 0, n=8)
    q.cx((0.56, 0.05, 0.03), MAD, 0, 0.1, 0, v=0.03)
    for s in (1, -1):
        q.cx((0.05, 0.24, 0.028), MAD, s * 0.262, 0.2, 0, (0, 0, s * -3), v=0.05)
        q.cx((0.2, 0.09, 0.02), MAD, s * 0.13, 0.15, 0, (s * 22, 0, 0), v=0.05)
    q.cx((0.08, 0.08, 0.045), MAD2, 0, 0.11, 0)
    return {"corpo": p, "roda": (r, (0.13, 0.86, 0)), "pa": q}


def paralama(p, x, z, cor, R=0.43, w=0.34, a0=-8, a1=188, n=6, e=0.035):
    """Arco por cima da roda, com a boca aberta."""
    f, d = [], []
    for i in range(n + 1):
        a = math.radians(a0 + (a1 - a0) * i / n)
        f.append((math.cos(a) * (R + e), math.sin(a) * (R + e))); d.append((math.cos(a) * R, math.sin(a) * R))
    for i in range(n):
        p.prisma([f[i], f[i + 1], d[i + 1], d[i]], w, cor, x, 0.35, z, (0, 90, 0))


def caminhonete():
    """Caminhonete de fazenda, dos anos 50: bicuda, de para-lama redondo e caçamba de ripa. O avô do caminhão."""
    p = Peca()
    cor, cor2 = VAGUA, "5f8d81"
    for x in (0.4, -0.4):
        p.cx((0.1, 0.12, 4.2), "4b3a30", x, 0.5, 0.05)
    for z in (-1.42, 1.4):
        p.cano((-0.75, 0.35, z), (0.75, 0.35, z), 0.045, ACO, n=6)
    # cabine e capô
    p.cx((1.56, 0.72, 1.14), cor, 0, 0.98, -0.42, q=0.07)
    p.cx((1.42, 0.66, 1.0), cor, 0, 1.6, -0.38, q=0.13)
    p.cx((1.13, 0.4, 0.05), VIDRO, 0, 1.6, -0.87); p.cx((0.045, 0.42, 0.06), cor, 0, 1.6, -0.88)
    p.cx((0.9, 0.3, 0.05), VIDRO, 0, 1.62, 0.115)
    p.cx((1.445, 0.36, 0.6), VIDRO, 0, 1.6, -0.38)
    p.cx((1.0, 0.56, 1.2), CREME, 0, 1.03, -1.55, q=0.13)      # capô de outra cor: veio de outro carro
    p.cx((0.05, 0.03, 1.05), CAL, 0, 1.315, -1.55)
    p.cx((0.34, 0.015, 0.3), FERR, 0.24, 1.31, -1.4, (0, 12, 0))
    p.cx((0.74, 0.5, 0.07), ZINCO, 0, 0.96, -2.14, q=0.025)
    for i in range(5):
        p.cx((0.055, 0.4, 0.03), COURO, -0.24 + i * 0.12, 0.96, -2.18)
    p.cl(0.05, 0.03, OXI, 0, 1.26, -2.15, (90, 0, 0), n=8)
    for s in (1, -1):
        paralama(p, s * 0.77, -1.42, cor)
        p.cx((0.3, 0.3, 0.7), cor2, s * 0.6, 0.75, -1.5)      # fecha o vão até o capô
        p.cl(0.135, 0.17, cor, s * 0.68, 0.98, -1.93, (90, 0, 0), rt=0.09, n=10)
        p.cl(0.14, 0.03, ZINCO, s * 0.68, 0.98, -2.02, (90, 0, 0), n=10); p.cl(0.112, 0.04, FAROL, s * 0.68, 0.98, -2.025, (90, 0, 0), n=10)
        p.cx((0.26, 0.05, 1.0), MAD2, s * 0.8, 0.42, -0.42)      # estribo
        paralama(p, s * 0.8, 1.4, OXI if s > 0 else cor, w=0.28)
        p.cx((0.03, 0.035, 0.14), ZINCO, s * 0.785, 1.12, 0.0)      # maçaneta
        p.cano((s * 0.7, 1.45, -0.86), (s * 0.87, 1.52, -0.92), 0.012, ACO, n=4); p.cx((0.13, 0.17, 0.03), ACO, s * 0.89, 1.58, -0.92)
        p.cx((0.012, 0.55, 0.02), cor2, s * 0.782, 1.0, 0.07); p.cx((0.012, 0.55, 0.02), cor2, s * 0.782, 1.0, -0.86)
    p.cx((0.014, 0.1, 0.26), FERR, 0.782, 0.72, -0.7); p.cx((0.014, 0.08, 0.2), FERR, -0.782, 0.71, -0.1)
    p.cx((1.75, 0.13, 0.08), ZINCO, 0, 0.5, -2.24, (0, 0, 1.4), q=0.02)
    for x in (0.4, -0.4):
        p.cx((0.08, 0.1, 0.2), ACO, x, 0.5, -2.12)
    # caçamba de ripas
    for i in range(7):
        p.cx((0.232, 0.05, 2.12), MAD, -0.705 + i * 0.235, 0.83, 1.2, v=0.09)
    for z in (0.35, 1.2, 2.05):
        p.cx((1.62, 0.09, 0.09), MAD2, 0, 0.765, z)
    p.cx((1.3, 0.14, 2.0), "4b3a30", 0, 0.66, 1.2)
    for s in (1, -1):
        for y, c in ((0.94, MAD), (1.1, "9b7046"), (1.26, MAD)):
            p.cx((0.045, 0.125, 2.12), c, s * 0.83, y, 1.2, (rr(-0.35, 0.35), 0, 0), v=0.05)
        for z in (0.18, 0.86, 1.54, 2.22):
            p.cx((0.06, 0.58, 0.07), MAD2, s * 0.872, 1.07, z)
        p.cx((0.18, 0.1, 0.04), OXI, s * 0.6, 0.62, 2.27)
        p.cano((s * 0.7, 0.9, 2.3), (s * 0.7, 1.22, 2.3), 0.012, ACO, n=4)
    for y, c in ((0.94, "9b7046"), (1.1, MAD), (1.26, "9b7046")):
        p.cx((1.6, 0.125, 0.045), c, 0, y, 2.24, (0, 0, rr(-0.4, 0.4)), v=0.05)
    for i in range(5):      # grade atrás da cabine
        p.cx((1.62, 0.1, 0.05), MAD, 0, 0.95 + i * 0.165, 0.16, (0, 0, rr(-0.5, 0.5)), v=0.06)
    for x in (-0.76, 0, 0.76):
        p.cx((0.07, 0.82, 0.05), MAD2, x, 1.27, 0.205)
    # saco amarrado no teto
    p.cx((0.5, 0.11, 0.62), "cdb98a", 0.22, 1.965, -0.36, (0, 9, 0), q=0.04)
    p.cano((-0.6, 1.945, -0.36), (0.6, 1.965, -0.36), 0.014, COURO, n=4)
    rodas = {}
    for nome, x, z in (("roda_fe", -0.78, -1.42), ("roda_fd", 0.78, -1.42), ("roda_te", -0.78, 1.4), ("roda_td", 0.78, 1.4)):
        r, s = Peca(), 1 if x > 0 else -1
        r.torno([(0.3, -0.1, PRETO), (0.35, -0.075, PRETO), (0.35, 0.075, PRETO), (0.3, 0.1, PRETO), (0.2, 0.1, PRETO), (0.19, 0.07, CAL), (0.13, 0.075, OXI), (0.06, 0.11, ZINCO), (0.04, 0.125, ZINCO)], r=(0, 0, -90 * s), n=12)
        rodas[nome] = (r, (x, 0.35, z))
    q = Peca()
    for g in (90, -90):
        q.letras("WHEY", 0, 1.02, 0.785, 0.84, 0.8, CAL2, None, m0=Matrix.Translation((0, 0, -0.42)) @ Matrix.Rotation(math.radians(g), 4, "Y"))
    return {"corpo": p, **rodas, "letreiro": q}


ITENS = {f.__name__: f for f in (galinheiro, galinha, cesta, pote_ovo, mexedor, caminhonete)}
if __name__ == "__main__":
    pedidos = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    for i, (nome, f) in enumerate(ITENS.items()):
        if not pedidos or nome in pedidos:
            rnd.seed(7 + i)
            grava(nome, f())
