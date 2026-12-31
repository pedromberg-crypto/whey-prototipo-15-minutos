"""A mão com o martelo, do modo construção. O cabo passa pela origem, a batida é para a frente (-z)."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from base import *

PELE, PELE2, BRIM, BRIM2 = "c58a62", "b0764f", "3f6c86", "36596e"


def cabo_e_cabeca(p):
    # o cabo é torneado, mais grosso na pega
    p.torno([(0.013, -0.12, MAD2), (0.019, -0.105, MAD), (0.0185, -0.02, MAD), (0.014, 0.08, MAD), (0.0145, 0.225, MAD2), (0.0145, 0.262, MAD2)], n=8, sz=1.25)
    y = 0.228
    p.cx((0.042, 0.05, 0.06), ACO, 0, y, 0, mat=METAL, q=0.006)                       # olho
    p.cl(0.017, 0.045, ACO, 0, y, -0.048, (90, 0, 0), n=8, mat=METAL)              # pescoço
    p.cl(0.027, 0.036, CLARO, 0, y, -0.085, (90, 0, 0), n=8, mat=METAL)               # face da batida
    for s in (-1, 1):                                                                 # unha de tirar prego
        p.cano((s * 0.011, y + 0.006, 0.025), (s * 0.015, y + 0.002, 0.07), 0.012, ACO, mat=METAL, n=5, fim=0.009)
        p.cano((s * 0.015, y + 0.002, 0.068), (s * 0.019, y - 0.022, 0.108), 0.009, CLARO, mat=METAL, n=5, fim=0.004)


def martelo():
    p = Peca()
    cabo_e_cabeca(p)
    p.cx((0.042, 0.098, 0.066), PELE, 0.034, -0.012, 0.012, (0, 0, -4), q=0.014)      # palma
    for i in range(4):
        y = 0.026 - i * 0.0245
        g = 0.0125 - i * 0.0006
        p.cx((0.062, g * 1.85, 0.026), PELE, 0.012, y, -0.031, (0, 0, -3), q=0.007)      # dedo na frente do cabo
        p.cx((0.024, g * 1.8, 0.044), PELE2 if i % 2 else PELE, -0.026, y - 0.001, -0.014, (0, 0, -3), q=0.007)      # ponta, do outro lado
    p.cano((0.04, 0.012, 0.036), (0.004, 0.03, 0.036), 0.0145, PELE, n=6, fim=0.0125)      # polegar
    p.cano((0.006, 0.029, 0.036), (-0.024, 0.036, 0.02), 0.0125, PELE2, n=6, fim=0.01)
    p.cano((0.04, -0.045, 0.02), (0.066, -0.13, 0.085), 0.029, PELE, n=8, fim=0.034)      # pulso
    p.cano((0.062, -0.115, 0.075), (0.071, -0.142, 0.095), 0.045, BRIM2, n=8, fim=0.046)      # punho da camisa
    p.cano((0.069, -0.138, 0.092), (0.13, -0.34, 0.24), 0.043, BRIM, n=8, fim=0.056)
    return {"corpo": p}


def martelo_so():
    p = Peca()
    cabo_e_cabeca(p)
    return {"corpo": p}


if __name__ == "__main__":
    for f in (martelo, martelo_so):
        grava(f.__name__, f())
