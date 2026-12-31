"""Pente fino 1, item V3: três estilos de imagem para as melhorias (mão firme, motor novo e cliente fixo).
A = a peça com a seta atrás. B = placa esmaltada. C = a parte nova colorida; o que for "gesso" o jogo pinta de claro.
Aqui a frente é +z, porque são peças só de vitrine. Uso: blender -b --factory-startup -t 4 -P melhorias.py"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.dont_write_bytecode = True
import base
from base import *
from lote2 import caminhonete

base.SAIDA = os.path.normpath(os.path.join(AQUI, "../../../modelos/fazenda/opcoes"))
PELE, PELE2, PELE3 = "c98d62", "b57a50", "8a5636"
ROSCA = "f4ead2"
T = Matrix.Translation
R = lambda a, e: Matrix.Rotation(math.radians(a), 4, e)
E = lambda x, y, z: Matrix.Diagonal((x, y, z, 1))


def junta(p, q, m=Matrix()):
    me = bpy.data.meshes.new("t")
    q.b.to_mesh(me)
    me.transform(m)
    p.b.from_mesh(me)


def punho(c=PELE, c2=PELE2, dedao=True):
    """Mão fechada vista de frente: nós dos dedos em cima, dedão por cima dos dedos. Pulso em y = 0."""
    p = Peca()
    p.cx((0.37, 0.3, 0.2), c2, 0, 0.17, -0.03, q=0.05)
    for i, (h, y) in enumerate(((0.24, 0.215), (0.265, 0.22), (0.255, 0.215), (0.22, 0.2))):
        x = -0.147 + i * 0.098
        p.cx((0.091, h, 0.13), c, x, y, 0.1, (-4, 0, 0), q=0.028, v=0.05)
        p.cx((0.091, 0.1, 0.2), c, x, y + h / 2 - 0.045, 0.02, (8, 0, 0), q=0.028, v=0.05)
    if dedao:
        p.cx((0.12, 0.17, 0.13), c2, -0.17, 0.085, 0.09, (0, 0, 28), q=0.035)
        p.cx((0.25, 0.092, 0.095), c, -0.03, 0.13, 0.185, (0, 0, 8), q=0.032)
        p.cx((0.07, 0.055, 0.02), "e6b48e", 0.055, 0.146, 0.232, (0, 0, 8), q=0.008)
    return p


def manga(p, y, r, cor, cor2):
    p.torno([(r, y - 0.17, cor), (r * 1.06, y - 0.06, cor2), (r * 1.17, y - 0.05, cor2), (r * 1.17, y + 0.05, cor2), (r * 0.8, y + 0.06, cor2)], n=10)


def braco():
    """Braço dobrado mostrando o muque."""
    p = Peca()
    a = Peca()      # antebraço, em pé
    a.torno([(0.13, 0.0, PELE2), (0.185, 0.14, PELE), (0.19, 0.28, PELE), (0.15, 0.46, PELE), (0.115, 0.58, PELE)], n=10, sz=0.92)
    junta(p, a, T((-0.36, 0.1, 0)) @ R(-7, "Z"))
    junta(p, punho(), T((-0.285, 0.63, 0)) @ R(-7, "Z") @ E(1.18, 1.18, 1.18))
    b = Peca()      # braço, deitado
    b.torno([(0.12, 0.0, PELE2), (0.17, 0.1, PELE2), (0.19, 0.34, PELE2), (0.19, 0.6, PELE2)], n=10)
    junta(p, b, T((-0.36, 0.17, 0)) @ R(-92, "Z"))
    p.bola((0.27, 0.215, 0.2), PELE, 0.03, 0.3, 0.01, (0, 0, -6), sub=2, v=0.04)
    p.bola((0.16, 0.16, 0.16), PELE2, -0.36, 0.15, 0, sub=1)
    m = Peca()
    manga(m, 0.0, 0.235, OXI, "a8472f")
    m.cl(0.245, 0.16, OXI, 0, -0.22, 0, n=10)
    junta(p, m, T((0.3, 0.17, 0)) @ R(90, "Z"))
    return p


def motor():
    """Motor de caminhão antigo, de frente para a ventoinha."""
    p = Peca()
    p.cx((0.56, 0.42, 0.72), FERR, 0, 0.36, -0.06, q=0.03)
    p.cx((0.44, 0.16, 0.6), ACO, 0, 0.09, -0.06, q=0.03)
    p.cx((0.46, 0.1, 0.7), CINZA, 0, 0.61, -0.06, q=0.02, mat=METAL)
    p.cx((0.26, 0.13, 0.64), OXI, -0.05, 0.71, -0.06, q=0.035)
    for z in (-0.26, -0.06, 0.14):
        p.cl(0.03, 0.05, OURO, -0.05, 0.79, z, n=6, mat=METAL)
        p.tubo([(0.27, 0.56, z), (0.38, 0.55, z), (0.42, 0.44, z), (0.42, 0.34, z)], 0.045, CLARO, METAL, n=6)
        p.cx((0.03, 0.2, 0.09), OXI, -0.29, 0.34, z, v=0.05)
    p.cano((0.42, 0.33, 0.24), (0.42, 0.33, -0.5), 0.062, CLARO, METAL, n=8)
    p.cl(0.17, 0.12, CLARO, 0.17, 0.83, -0.12, n=12, mat=METAL)      # filtro de ar
    p.cl(0.18, 0.03, OURO, 0.17, 0.9, -0.12, n=12)
    p.cl(0.07, 0.12, CINZA, 0.17, 0.72, -0.12, n=8, mat=METAL)
    p.cl(0.11, 0.06, PRETO, 0, 0.2, 0.34, (90, 0, 0), n=12)      # polias e correia
    p.cl(0.07, 0.06, PRETO, 0.2, 0.44, 0.34, (90, 0, 0), n=10)
    p.tubo([(-0.1, 0.23, 0.35), (-0.05, 0.48, 0.35), (0.22, 0.52, 0.35), (0.27, 0.42, 0.35), (0.1, 0.13, 0.35), (-0.06, 0.11, 0.35)], 0.018, PRETO, n=4, fecha=True)
    p.cl(0.07, 0.1, CINZA, 0, 0.42, 0.36, (90, 0, 0), n=8, mat=METAL)
    for i in range(5):
        a = i * 72 + 18
        k = Peca()
        k.cx((0.13, 0.26, 0.022), OURO, 0, 0.17, 0, (0, 24, 0), q=0.008)
        junta(p, k, T((0, 0.42, 0.43)) @ R(a, "Z"))
    p.cl(0.06, 0.05, OXI, 0, 0.42, 0.45, (90, 0, 0), n=8)
    return p


def aperto():
    """Duas mãos se apertando: a da esquerda na frente."""
    p = Peca()
    for lado, c, c2, man, z in ((1, PELE3, "754628", AZUL, -0.05), (-1, PELE, PELE2, OXI, 0.05)):
        q = Peca()
        q.torno([(0.085, 0.0, c), (0.12, 0.22, c), (0.125, 0.3, c)], n=8, sz=0.8)
        q.torno([(0.17, 0.24, ROSCA), (0.18, 0.32, ROSCA), (0.165, 0.33, man), (0.195, 0.47, man)], n=8, sz=0.85)
        junta(p, q, T((lado * 0.14, 0.42, z)) @ R(-lado * 106, "Z"))
        p.cx((0.29, 0.25, 0.12), c2, lado * 0.07, 0.42, z, (0, 0, lado * 8), q=0.04)
    for i in range(4):      # os dedos da mão da frente, por cima da outra
        p.cx((0.23, 0.066, 0.075), PELE, 0.12 - i * 0.012, 0.505 - i * 0.069, 0.115, (0, 0, -14), q=0.022, v=0.05)
        p.cx((0.1, 0.06, 0.07), PELE3, -0.17 + i * 0.01, 0.3 + i * 0.012 - 0.02 * (i % 2), 0.09 - i * 0.03, (0, 0, 20), q=0.02) if i < 2 else None
    p.cx((0.25, 0.085, 0.1), PELE2, 0.0, 0.565, 0.09, (0, 0, -20), q=0.032)
    p.cx((0.22, 0.08, 0.09), PELE3, 0.03, 0.6, -0.02, (0, 0, 24), q=0.03)
    return p


def pote(p, x, y, z, e=1.0):
    p.torno([(0.13, 0, VERDE), (0.14, 0.03, VERDE), (0.14, 0.17, ROSCA), (0.14, 0.24, ROSCA), (0.11, 0.27, PRETO), (0.135, 0.275, PRETO), (0.135, 0.35, PRETO)], x, y, z, n=10, e=e)


def cliente(corpo=True):
    """Freguês de chapéu e bigode, com o pote na mão."""
    p = Peca()
    if corpo:
        p.torno([(0.2, 0.0, AZUL), (0.25, 0.1, AZUL), (0.29, 0.34, AZUL), (0.25, 0.46, AZUL), (0.1, 0.53, PELE2), (0.09, 0.6, PELE2)], n=10, sz=0.72)
        for s in (1, -1):
            p.cx((0.05, 0.42, 0.02), OXI, s * 0.12, 0.27, 0.185, (-6, 0, 0))
    p.bola((0.19, 0.215, 0.18), PELE, 0, 0.76, 0.01, sub=2, v=0.03)
    p.bola((0.05, 0.045, 0.06), PELE2, 0, 0.745, 0.19, sub=1)
    for s in (1, -1):
        p.cx((0.036, 0.05, 0.02), PRETO, s * 0.075, 0.8, 0.178, q=0.01)
        p.cx((0.135, 0.05, 0.05), COURO, s * 0.06, 0.685, 0.175, (0, 0, -s * 16), q=0.016)
        p.bola((0.04, 0.06, 0.03), PELE2, s * 0.19, 0.76, 0.0, sub=1)
    p.torno([(0.33, 0.89, PALHA2), (0.35, 0.91, OURO2), (0.19, 0.93, OXI), (0.19, 0.98, OURO2), (0.17, 1.08, OURO2), (0.12, 1.1, OURO2)], n=12)
    if corpo:
        for s, m in ((-1, (-0.36, 0.2, 0.12)), (1, (0.36, 0.5, 0.16))):
            p.cano((s * 0.25, 0.4, 0), (s * 0.39, 0.22, 0.05), 0.075, AZUL, n=7)
            if s == 1:
                p.cano((0.39, 0.22, 0.05), (0.42, 0.44, 0.12), 0.055, PELE, n=7)
                p.cx((0.13, 0.12, 0.13), PELE, 0.42, 0.48, 0.13, q=0.03)
                pote(p, 0.42, 0.53, 0.13, 0.9)
            else:
                p.cano((-0.39, 0.22, 0.05), (-0.3, 0.06, 0.16), 0.055, PELE, n=7)
                p.cx((0.12, 0.12, 0.12), PELE, -0.28, 0.03, 0.17, q=0.03)
    return p


def seta(w=1.0, h=1.35):
    """Seta grossa para cima, creme com beira vinho. Fica atrás da peça."""
    d = [(-0.3, 0), (0.3, 0), (0.3, 0.52), (0.6, 0.52), (0, 1.0), (-0.6, 0.52), (-0.3, 0.52)]
    p = Peca()
    p.prisma([(x * w, y * h) for x, y in d], 0.1, ROSCA)
    g = [(-0.35, -0.045), (0.35, -0.045), (0.35, 0.475), (0.735, 0.475), (0, 1.06), (-0.735, 0.475), (-0.35, 0.475)]
    p.prisma([(x * w, y * h) for x, y in g], 0.07, OXI, 0, 0, -0.03)
    return p


def estilo_a(q, x, y, e, w, h, z=-0.42):
    p = Peca()
    junta(p, q, T((x, y, 0)) @ E(e, e, e))
    junta(p, seta(w, h), T((0, 0, z)))
    return {"corpo": p}


def placa(q, m, fundo):
    """Placa de lata esmaltada, com a figura em relevo e as divisas de patente embaixo.
    Cada divisa é uma parte: o jogo apaga as que ainda faltam."""
    p = Peca()
    def chanfro(w, h, c):
        return [(-w + c, -h), (w - c, -h), (w, -h + c), (w, h - c), (w - c, h), (-w + c, h), (-w, h - c), (-w, -h + c)]
    p.prisma(chanfro(0.72, 0.84, 0.16), 0.05, OXI, 0, 0.84, 0)
    p.prisma(chanfro(0.655, 0.775, 0.14), 0.05, ROSCA, 0, 0.84, 0.02)
    p.prisma(chanfro(0.6, 0.56, 0.11), 0.05, fundo, 0, 1.0, 0.03)
    for s in (1, -1):
        for y in (0.13, 1.55):
            p.cl(0.03, 0.04, OURO, s * 0.55, y, 0.05, (90, 0, 0), n=6, mat=METAL)
    d = {}
    for i in range(3):
        k = Peca()
        k.prisma([(-0.13, 0), (0, 0.1), (0.13, 0), (0.13, 0.085), (0, 0.185), (-0.13, 0.085)], 0.05, OXI)
        d["divisa_%d" % i] = (k, ((i - 1) * 0.31, 0.17, 0.045))
    if q:
        junta(p, q, T((0, 0, 0.05)) @ m)
    return {"corpo": p, **d}


def a_mao(): return estilo_a(braco(), 0.05, 0.05, 1.12, 1.15, 1.7)
def a_motor(): return estilo_a(motor(), 0, 0.02, 1.15, 1.15, 1.72, -0.62)
def a_cliente(): return estilo_a(aperto(), 0, -0.05, 1.75, 1.35, 1.95)


def b_mao():
    q = punho()
    a = Peca()
    a.torno([(0.17, -0.34, OXI), (0.175, -0.2, "a8472f"), (0.2, -0.19, "a8472f"), (0.2, -0.1, "a8472f"), (0.13, -0.09, PELE2), (0.13, 0.05, PELE2)], n=10, sz=0.8)
    junta(q, a)
    for i in range(5):      # raios de força
        t = (i - 2) * 33
        k = Peca()
        k.prisma([(-0.02, 0.33), (0.02, 0.33), (0.034, 0.42), (-0.034, 0.42)], 0.06, OURO)
        junta(q, k, T((0, 0.14, 0.03)) @ R(-t, "Z"))
    return placa(q, T((0, 0.86, 0)) @ E(1.32, 1.32, 0.5), "2f6b67")


def b_motor(): return placa(motor(), T((-0.06, 0.47, 0.08)) @ E(1, 1, 0.38) @ R(-24, "Y") @ E(1.2, 1.12, 1.0), "35607a")
def b_cliente():
    q = cliente()
    return placa(q, T((-0.05, 0.5, 0.05)) @ E(0.92, 0.92, 0.5), "8d4a35")


def c_mao():
    """O braço forte levanta o balde cheio pela alça. O balde é gesso; o leite e a mão têm cor."""
    p, g = Peca(), Peca()
    a = punho()
    k = Peca()
    k.torno([(0.13, 0.0, PELE2), (0.2, -0.18, PELE), (0.205, -0.34, PELE), (0.17, -0.5, PELE)], n=10)
    manga(k, -0.56, 0.2, OXI, "a8472f")
    junta(a, k, R(0, "Z"))
    junta(p, a, T((0, 1.3, 0)) @ R(180, "Z") @ E(1.25, 1.25, 1.25))
    p.cl(0.385, 0.03, LEITE, 0, 0.6, 0, n=14)
    g.torno([(0.29, 0.0, ROSCA), (0.41, 0.62, ROSCA), (0.44, 0.63, ROSCA), (0.44, 0.67, ROSCA), (0.39, 0.67, ROSCA), (0.3, 0.05, ROSCA)], n=14)
    g.tubo([(0.42, 0.62, 0), (0.41, 0.82, 0), (0.3, 1.0, 0), (0.16, 1.04, 0), (-0.16, 1.04, 0), (-0.3, 1.0, 0), (-0.41, 0.82, 0), (-0.42, 0.62, 0)], 0.024, ROSCA, n=6)
    return {"corpo": p, "gesso": g}


def c_motor(): return {"corpo": motor()}
def c_cliente(): return {"corpo": cliente()}


# ================================================================== o estilo escolhido (B), nas outras melhorias
def p_mao(): return b_mao()
def p_motor(): return b_motor()
def p_cliente(): return b_cliente()
def p_vazia_verde(): return placa(None, None, "2f6b67")
def p_vazia_azul(): return placa(None, None, "35607a")
def p_vazia_vinho(): return placa(None, None, "8d4a35")
def p_vazia_mostarda(): return placa(None, None, "b08a3a")
def p_vazia_mato(): return placa(None, None, "55703a")


def p_caminhonete2():
    """Caminhonete reforçada: o feixe de molas em cima do pneu novo."""
    q = Peca()
    q.cl(0.4, 0.2, PRETO, 0, 0.42, 0, (90, 0, 0), n=16)
    for i in range(16):
        k = Peca()
        k.cx((0.08, 0.07, 0.22), COURO, 0, 0.4, 0)
        junta(q, k, T((0, 0.42, 0)) @ R(i * 22.5, "Z"))
    q.cl(0.25, 0.24, ROSCA, 0, 0.42, 0, (90, 0, 0), n=12)
    q.cl(0.17, 0.27, OXI, 0, 0.42, 0, (90, 0, 0), n=12)
    q.cl(0.07, 0.31, CLARO, 0, 0.42, 0, (90, 0, 0), n=8, mat=METAL)
    for i in range(4):      # as folhas da mola, a de cima mais comprida
        w = 0.56 - i * 0.12
        y = 1.0 - i * 0.055
        q.tubo([(-w, y + 0.13 * (w / 0.56) ** 2, 0.02), (-w * 0.5, y + 0.03 * (w / 0.56) ** 2, 0.02), (0, y, 0.02), (w * 0.5, y + 0.03 * (w / 0.56) ** 2, 0.02), (w, y + 0.13 * (w / 0.56) ** 2, 0.02)], 0.03, CLARO if i % 2 == 0 else CINZA, METAL, n=4)
    q.cx((0.13, 0.3, 0.12), OURO, 0, 0.9, 0.03, q=0.02)
    return placa(q, T((0, 0.46, 0.05)) @ E(0.92, 0.92, 0.4), "35607a")


def p_caminhonete3():
    """Carroceria alta: a caminhonete de lado, com as grades altas e os potes em cima."""
    q = Peca()
    for x in caminhonete().values():
        x, o = x if isinstance(x, tuple) else (x, (0, 0, 0))
        junta(q, x, T(o))
    z0, z1 = 0.42, 2.12      # a caçamba fica atrás, em +z
    for s in (1, -1):
        for i in range(5):
            q.cx((0.09, 1.55, 0.1), MAD2, s * 0.86, 1.75, z0 + (z1 - z0) * i / 4)
        for i in range(4):
            q.cx((0.07, 0.2, z1 - z0 + 0.14), "c08850", s * 0.89, 1.35 + i * 0.34, (z0 + z1) / 2, v=0.06)
    for i in range(4):
        pote(q, 0.3, 2.3, z0 + 0.25 + i * 0.4, 1.35)
    return placa(q, T((0.02, 0.5, 0.05)) @ E(0.262, 0.31, 0.09) @ R(78, "Y"), "35607a")


def p_turbo():
    """Motor forte do misturador: motor elétrico deitado, com o raio."""
    q = Peca()
    q.cl(0.3, 0.62, VERDE, -0.02, 0.42, 0, (0, 0, 90), n=12)
    for i in range(7):
        q.cl(0.335, 0.03, VAGUA, -0.26 + i * 0.08, 0.42, 0, (0, 0, 90), n=12)
    q.cl(0.25, 0.1, CINZA, 0.34, 0.42, 0, (0, 0, 90), n=12, mat=METAL)
    q.cl(0.25, 0.1, CINZA, -0.38, 0.42, 0, (0, 0, 90), n=12, mat=METAL)
    q.cl(0.05, 0.22, CLARO, 0.48, 0.42, 0, (0, 0, 90), n=8, mat=METAL)
    q.cx((0.3, 0.16, 0.26), ACO, -0.04, 0.79, 0, q=0.03)
    for s in (1, -1):
        q.cx((0.14, 0.12, 0.5), ACO, s * 0.22, 0.09, 0)
    q.prisma([(0.05, 0.42), (-0.17, 0.0), (-0.02, 0.03), (-0.08, -0.36), (0.17, 0.09), (0.02, 0.06)], 0.1, OURO, -0.02, 0.42, 0.42)
    q.prisma([(0.09, 0.5), (-0.25, -0.05), (-0.07, -0.03), (-0.13, -0.5), (0.26, 0.15), (0.08, 0.11)], 0.06, COURO, -0.02, 0.42, 0.38)
    return placa(q, T((-0.03, 0.55, 0.05)) @ E(1.05, 1.05, 0.4), "8d4a35")


def p_irrigacao():
    """Irrigação: a espiga no meio e a água caindo dos dois lados."""
    q = Peca()
    q.torno([(0.1, 0.12, OURO), (0.17, 0.24, OURO), (0.18, 0.5, OURO), (0.13, 0.78, OURO), (0.04, 0.95, OURO)], n=10, trama="f0c552")
    for s in (1, -1):
        k = Peca()
        k.prisma([(0, 0), (0.17, 0.2), (0.21, 0.5), (0.13, 0.78), (0.1, 0.45), (0, 0.2)], 0.07, "6f9a45")
        k.prisma([(0, 0), (0.24, 0.1), (0.36, 0.34), (0.2, 0.26), (0, 0.12)], 0.06, "8db65a", 0, 0, 0.09)
        junta(q, k, T((0, 0.04, 0.12)) @ (E(1, 1, 1) if s == 1 else R(180, "Y") @ E(1, 1, -1)))
        for x, y, e in ((0.36, 0.86, 1.0), (0.5, 0.62, 0.8), (0.24, 1.03, 0.72)):
            q.torno([(0.012, 0.15, "bfe3ee"), (0.05, 0.03, "9fd0e2"), (0.06, -0.03, "7fbcd4"), (0.03, -0.075, "7fbcd4")], s * x, y, 0.05, n=8, e=e * 1.15)
    q.cl(0.045, 0.14, MAD, 0, 0.05, 0, n=6)
    return placa(q, T((0, 0.5, 0.05)) @ E(1, 0.95, 0.4), "35607a")


if __name__ == "__main__":
    for n, f in list(globals().items()):
        if n[:2] in ("a_", "b_", "c_"):
            grava("mel_" + n, f())
    base.SAIDA = os.path.normpath(os.path.join(AQUI, "../../../modelos/fazenda/melhorias"))
    os.makedirs(base.SAIDA, exist_ok=True)
    for n, f in list(globals().items()):
        if n[:2] == "p_":
            grava(n[2:], f())
