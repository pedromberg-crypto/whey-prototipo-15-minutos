"""Pente fino 1, item V4: as mãos vazias, em primeira pessoa, e os ícones da mão livre.
Mão direita, com o pulso na origem e os dedos para -z. A esquerda é a mesma, espelhada no jogo.
Uso: blender -b --factory-startup -t 4 -P mao_livre.py"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.dont_write_bytecode = True
import base
from base import *
from melhorias import junta, manga, PELE, PELE2, ROSCA, T, R, E, punho

base.SAIDA = os.path.normpath(os.path.join(AQUI, "../../../modelos/fazenda/opcoes"))
UNHA = "e6b48e"


def dedo(p, pts, r, unha=True):
    for i, (a, b) in enumerate(zip(pts, pts[1:])):
        k = r * (1 - 0.09 * i)
        p.cano(a, b, k, PELE if i % 2 == 0 else "c4875c", n=7, fim=k * 0.92)
        p.bola(k * 0.98, PELE, *b, sub=1)
    if unha:
        a, b = Vector(pts[-2]), Vector(pts[-1])
        d = (b - a).normalized()
        c = b + Vector((0, r * 0.72, 0)) + d * r * 0.1
        p.cx((r * 1.05, r * 0.3, r * 1.3), UNHA, *c, (math.degrees(math.asin(max(-1, min(1, -d.y * -1)))), 0, 0), q=r * 0.1)


def mao(pose):
    p = Peca()
    p.cx((0.108, 0.04, 0.115), PELE2, 0, 0, -0.052, q=0.014)
    p.cx((0.098, 0.018, 0.1), PELE, 0, 0.018, -0.052, q=0.008)
    for i in range(4):
        x = -0.04 + i * 0.027
        c = (0.95, 1.05, 1.0, 0.8)[i]
        ab = (x + 0.0) * (0.55 if pose == "pega" else 0.18)
        if pose == "solta":
            pts = [(x, 0.006, -0.1), (x + ab * 0.4, 0.004, -0.1 - 0.045 * c), (x + ab * 0.7, -0.018, -0.1 - 0.078 * c), (x + ab * 0.8, -0.042, -0.1 - 0.094 * c)]
        elif pose == "pega":
            pts = [(x, 0.006, -0.1), (x + ab * 0.5, 0.012, -0.1 - 0.048 * c), (x + ab * 0.9, 0.006, -0.1 - 0.088 * c), (x + ab, -0.012, -0.1 - 0.116 * c)]
        else:      # aponta: só o indicador esticado
            pts = [(x, 0.006, -0.1), (x, 0.008, -0.15), (x, 0.006, -0.19), (x, 0.0, -0.222)] if i == 0 else [(x, 0.006, -0.1), (x, 0.0, -0.135), (x, -0.032, -0.132), (x, -0.034, -0.1)]
        dedo(p, pts, 0.0142 if i < 3 else 0.0125, not (pose == "aponta" and i))
    t = {"solta": [(-0.045, -0.006, -0.03), (-0.074, -0.012, -0.066), (-0.078, -0.022, -0.106)], "pega": [(-0.045, -0.006, -0.03), (-0.088, -0.004, -0.058), (-0.112, -0.004, -0.092)],
         "aponta": [(-0.045, -0.006, -0.03), (-0.066, -0.022, -0.068), (-0.036, -0.036, -0.1)]}[pose]
    dedo(p, t, 0.0165)
    a = Peca()      # antebraço e manga dobrada
    a.torno([(0.036, 0.0, PELE), (0.043, 0.1, PELE), (0.05, 0.17, PELE)], n=9, sx=1.12, sz=0.86)
    a.torno([(0.066, 0.13, "a8472f"), (0.068, 0.175, "a8472f"), (0.06, 0.18, OXI), (0.072, 0.5, OXI)], n=9, sx=1.08, sz=0.9)
    junta(p, a, R(90, "X"))
    return {"corpo": p}


def palma(p, x=0, giro=0, espelho=1, aponta=False):
    """Mão aberta em pé, de frente, para o ícone."""
    q = Peca()
    q.cx((0.37, 0.34, 0.13), PELE, 0, 0.32, 0, q=0.045)
    for i, (h, g) in enumerate(((0.27, 13), (0.31, 4), (0.29, -5), (0.22, -15))):
        k = Peca()
        k.cx((0.086, h, 0.1), PELE, 0, h / 2, 0, q=0.03, v=0.04)
        k.cx((0.084, 0.012, 0.102), PELE2, 0, h * 0.48, 0)
        junta(q, k, T((-0.142 + i * 0.095, 0.45, 0)) @ R(g, "Z"))
    k = Peca()
    k.cx((0.1, 0.27, 0.11), PELE2, 0, 0.13, 0, q=0.034)
    junta(q, k, T((-0.13, 0.25, 0.02)) @ R(48, "Z"))
    q.cx((0.26, 0.03, 0.02), PELE2, 0.0, 0.36, 0.06, (0, 0, -8))
    a = Peca()
    a.torno([(0.17, -0.2, OXI), (0.175, -0.03, "a8472f"), (0.2, -0.02, "a8472f"), (0.2, 0.09, "a8472f"), (0.13, 0.1, PELE2), (0.125, 0.22, PELE2)], n=10, sz=0.75)
    junta(q, a)
    junta(p, q, T((x, 0, 0)) @ R(giro, "Z") @ E(espelho, 1, 1))


def l_solta(): return mao("solta")
def l_pega(): return mao("pega")
def l_aponta(): return mao("aponta")
def l_icone_a():
    p = Peca(); palma(p); return {"corpo": p}
def l_icone_b():
    p = Peca(); palma(p, -0.3, 10, -1); palma(p, 0.3, -10, 1); return {"corpo": p}

def l_icone_c():
    """Punho com o indicador para cima: a mão que vai apontar."""
    p = Peca()
    junta(p, punho(), T((0, 0.06, 0)))
    p.cx((0.098, 0.4, 0.12), PELE, -0.147, 0.56, 0.05, (0, 0, 4), q=0.034)
    p.torno([(0.18, -0.24, OXI), (0.185, -0.07, "a8472f"), (0.21, -0.06, "a8472f"), (0.21, 0.04, "a8472f"), (0.14, 0.05, PELE2), (0.14, 0.12, PELE2)], n=10, sz=0.75)
    return {"corpo": p}


for n, f in list(globals().items()):
    if n[:2] == "l_":
        grava("mao_" + n[2:], f())
