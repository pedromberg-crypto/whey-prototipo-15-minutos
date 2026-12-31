"""Lote 3: o que vem logo depois dos 15 minutos.
Uso: blender -b --factory-startup -t 4 -P producao/3d/blender/lote3.py -- [nome ...]"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.dont_write_bytecode = True
from maq import *


def envasadora_1():
    """Bancada com funil: o pó desce, a alavanca fecha, o pote sai pela frente."""
    p = Peca()
    y = paredes(p, 1, chao(p, 1, 2, 2), 1.05, CREME2, OXI)
    boca(p, 1, -1, lambda p, x, y, z: pote(p, x, y, z + 0.03)); encaixe(p, 1)
    for x in (0.5, -0.5):      # cavalete do funil
        p.cx((0.1, 1.3, 0.1), MAD2, x, y + 0.65, 0.3, (0, 0, -x * 5)); p.cano((x, y + 0.75, 0.3), (x, y, 0.78), 0.035, MAD2, n=5)
    p.cx((1.24, 0.12, 0.14), MAD2, 0, y + 1.02, 0.3)
    p.torno([(0.07, y + 0.5, ZINCO), (0.075, y + 0.66, ZINCO), (0.4, y + 1.16, CINZA2), (0.42, y + 1.16, CINZA2), (0.42, y + 1.23, CINZA2), (0.37, y + 1.23, LEITE), (0.1, y + 1.33, LEITE)], 0, 0, 0.3, n=12)
    pote(p, 0, y + 0.02, 0.3, 1.7)
    for i in range(3):
        pote(p, -0.62 + i * 0.27, y, -0.55 + i % 2 * 0.06, 1.25, (OXI, OXI, OURO)[i])
    for i in range(4):      # tampas empilhadas
        p.cl(0.13, 0.05, COURO, 0.55, y + 0.03 + i * 0.055, -0.5 + rr(-0.02, 0.02), n=9, v=0.1)
    curva(p, [(-0.5, 0.5, 0.95), (-0.5, y + 1.55, 0.95), (-0.15, y + 1.55, 0.4)], 0.07, ZINCO, FOSCO)
    p.cx((0.12, 0.05, 0.3), ACO, -0.5, 1.0, 0.95)
    a = Peca()      # alavanca do funil
    a.cano((0, 0, 0), (0, 0.1, -0.5), 0.022, ACO, n=5); a.bola(0.05, OXI, 0, 0.105, -0.52); a.cl(0.05, 0.22, ACO, 0, 0, 0, (0, 0, 90), n=8)
    return {"corpo": p, "alavanca": (a, (0, y + 0.58, 0.24)), "letreiro": letreiro(p, 1, "ENVASE", 0.93, 0.82, 0, 1.2, 0.3), "lampada": lampada(p, 1)}


def caixa_4():
    """Caixa de papelão com 4 potes. As abas são partes soltas, para fechar no jogo."""
    p = Peca()
    L, H = 0.74, 0.46
    for s in (1, -1):
        p.cx((L, H, 0.02), PAPEL, 0, H / 2, s * (L / 2 - 0.01), v=0.04); p.cx((0.02, H, L - 0.04), PAPEL, s * (L / 2 - 0.01), H / 2, 0, v=0.04)
    p.cx((L - 0.02, 0.02, L - 0.02), "96703f", 0, 0.012, 0)
    p.cx((0.012, 0.3, L - 0.06), "96703f", 0, 0.16, 0); p.cx((L - 0.06, 0.3, 0.012), "96703f", 0, 0.16, 0)      # divisória
    for s in (1, -1):      # carimbo da casa
        p.cx((0.3, 0.2, 0.006), CAL, 0, 0.23, s * (L / 2 + 0.002)); p.cx((0.24, 0.06, 0.008), OXI, 0, 0.27, s * (L / 2 + 0.003)); p.cx((0.16, 0.03, 0.008), COURO, 0, 0.19, s * (L / 2 + 0.003))
    r = {"corpo": p}
    for nome, x in (("aba_e", -1), ("aba_d", 1)):
        a = Peca()
        a.cx((L / 2, 0.014, L), PAPEL, -x * L / 4, 0.007, 0, v=0.05); a.cx((0.05, 0.016, L + 0.004), "d9c08c", -x * (L / 2 - 0.025), 0.009, 0)
        r[nome] = (a, (x * L / 2, H, 0))
    return r


def placa_lote():
    """Placa de terreno à venda, torta, com lugar para o preço."""
    p, q = Peca(), Peca()
    for x in (-0.62, 0.66):
        p.cx((0.11, 1.75, 0.1), MAD2, x, 0.86, 0.02, (0, 0, x * 3), v=0.05); p.cx((0.13, 0.05, 0.12), CAL, x * 1.02 - 0.02, 1.76, 0.02)
        for k in range(4):
            a = k * 1.7 + x
            p.cl(0.03, 0.22, "8a9448", x + math.cos(a) * 0.12, 0.1, math.sin(a) * 0.12, (math.sin(a) * 18, 0, -math.cos(a) * 18), rt=0.004, n=4)
    for i, c in enumerate((CAL, CAL2, CAL)):
        p.cx((1.62, 0.235, 0.05), c, 0, 0.98 + i * 0.245, -0.05, (0, 0, -1.6 + rr(-0.4, 0.4)), v=0.03)
    p.cx((1.3, 0.26, 0.05), VAGUA, 0.03, 0.68, -0.055, (0, 0, 1.2), v=0.03)      # o jogo escreve o preço aqui
    for x in (-0.66, 0.7):
        for y in (1.0, 1.24, 1.47):
            p.cl(0.02, 0.03, ACO, x, y, -0.08, (90, 0, 0), n=5)
    q.letras("LOTE", 0, 1.33, 0.082, 1.0, 1.2, m0=FRENTE); q.letras("VENDE-SE", 0, 1.0, 0.082, 1.2, 0.8, VAGUA, None, m0=FRENTE)
    return {"corpo": p, "letreiro": q}


def quadro_vagas():
    """Quadro de avisos com telhadinho. Quatro fichas soltas: uma por candidato."""
    p, q = Peca(), Peca()
    for x in (-1.08, 1.08):
        p.cx((0.13, 2.3, 0.13), MAD2, x, 1.15, 0.05, v=0.04); p.cx((0.3, 0.1, 0.3), CONC, x, 0.05, 0.05); p.cano((x, 0.75, 0.1), (x, 0.08, 0.5), 0.04, MAD2, n=5)
    for i in range(5):
        p.cx((2.06, 0.215, 0.05), (MAD, MAD3)[i % 2], 0, 0.87 + i * 0.22, 0.05, v=0.05)
    p.cx((1.96, 0.9, 0.03), "c49a62", 0, 1.26, 0.01)      # cortiça
    for y in (0.78, 1.74):
        p.cx((2.14, 0.07, 0.08), VAGUA, 0, y, 0.0)
    for x in (-1.0, 1.0):
        p.cx((0.07, 0.96, 0.08), VAGUA, x, 1.26, 0.0)
    p.cx((1.7, 0.28, 0.05), CAL, 0, 1.95, -0.02, (0, 0, 0.6))
    for s in (1, -1):      # telhadinho de zinco
        for i in range(6):
            p.cx((0.44, 0.035, 0.5), FERR if (i, s) == (4, 1) else ZINCO, -1.08 + i * 0.432, 2.3 + i % 2 * 0.025, 0.05 + s * 0.215, (s * 24, 0, 0), v=0.04)
    p.cx((2.7, 0.06, 0.1), CINZA2, 0, 2.42, 0.05); p.cx((2.3, 0.09, 0.09), MAD2, 0, 2.2, 0.05)
    p.cx((0.5, 0.05, 0.2), MAD2, 0.6, 0.72, -0.08); p.cl(0.05, 0.12, ZINCO, 0.75, 0.8, -0.1, n=8)      # prateleira com lápis
    for k in range(3):
        p.cano((0.74 + k * 0.015, 0.8, -0.1), (0.72 + k * 0.03, 0.96, -0.1), 0.01, (OURO, OXI, VERDE)[k], n=4)
    q.letras("VAGAS", 0, 1.95, 0.05, 1.05, 1.0, m0=FRENTE)
    r = {"corpo": p}
    for i in range(4):
        f = Peca()
        f.cx((0.38, 0.52, 0.012), (CAL2, "f1e3b8", CAL2, "e9ead8")[i], 0, -0.25, 0)
        f.cx((0.15, 0.15, 0.014), (VAGUA, OURO2, "c98a6a", AZUL)[i], -0.08, -0.15, -0.003)      # retrato
        f.bola((0.04, 0.045, 0.012), ("8d5a3c", "d9a27c", "5e3b29", "b97b55")[i], -0.08, -0.13, -0.01); f.cx((0.1, 0.045, 0.014), COURO, -0.08, -0.2, -0.006)
        for k in range(4):
            f.cx((0.28 - k % 2 * 0.07, 0.018, 0.014), CINZA2, 0.0 - k % 2 * 0.035, -0.29 - k * 0.05, -0.002)
        f.cl(0.022, 0.03, OXI, 0, -0.02, -0.02, (90, 0, 0), n=7)
        r["ficha_%d" % (i + 1)] = (f, (0.7 - i * 0.467, 1.54, -0.02))
    r["letreiro"] = q
    return r


def ordenhadeira_2():
    """A mesma máquina, reformada: dois latões, motor com capô, rodinhas e painel de vácuo."""
    p = Peca()
    for z in (-0.33, 0.33):      # carrinho de ferro
        p.cx((1.24, 0.06, 0.06), ACO, 0, 0.17, z)
    p.cx((1.2, 0.035, 0.7), GALV, 0, 0.215, 0, mat=METAL)
    for x in (-0.45, 0.45):
        for z in (-0.36, 0.36):
            p.cl(0.1, 0.05, PRETO, x, 0.1, z, (90, 0, 0), n=10); p.cl(0.05, 0.06, OURO, x, 0.1, z, (90, 0, 0), n=7)
    p.tubo([(-0.6, 0.23, -0.28), (-0.68, 0.7, -0.28), (-0.72, 0.86, -0.28), (-0.72, 0.86, 0.28), (-0.68, 0.7, 0.28), (-0.6, 0.23, 0.28)], 0.02, OXI, n=5)
    # motor com capô verde
    p.cx((0.46, 0.4, 0.52), VERDE, -0.32, 0.44, 0, q=0.04); p.cx((0.48, 0.05, 0.54), CREME2, -0.32, 0.5, 0, q=0.015)
    for i in range(4):
        p.cx((0.02, 0.17, 0.045), COURO, -0.555, 0.37, -0.14 + i * 0.09)
    p.torno([(0.06, -0.2, OXI), (0.1, -0.17, OXI), (0.1, 0.17, OXI), (0.06, 0.2, OXI)], -0.36, 0.73, 0, (90, 0, 0), n=10); p.cl(0.03, 0.04, CLARO, -0.36, 0.845, 0.08, n=6)
    p.tubo([(-0.17, 0.62, -0.16), (-0.17, 0.86, -0.16), (-0.17, 0.94, -0.22)], 0.025, FERR, n=6); p.cl(0.045, 0.13, FERR, -0.17, 0.75, -0.16, n=8)
    # dois latões, um painel e a linha de vácuo
    for z in (-0.18, 0.2):
        p.torno([(0.155, 0.23, CLARO), (0.16, 0.34, OXI), (0.16, 0.39, CLARO), (0.16, 0.6, CLARO), (0.09, 0.71, CLARO), (0.09, 0.77, CINZA2), (0.115, 0.77, CINZA2), (0.115, 0.8, CINZA2), (0.04, 0.83, ACO)], 0.3, 0, z, n=12, mat=METAL)
        p.tubo([(0.3, 0.82, z), (0.3, 0.9, z), (0.12, 0.95, z * 0.5), (0.05, 0.95, 0)], 0.016, COURO, n=5)
    p.cx((0.05, 0.75, 0.05), ACO, 0.02, 0.6, 0); p.cx((0.1, 0.2, 0.34), CREME2, 0.02, 0.92, 0, q=0.015)
    for z in (-0.085, 0.085):
        p.cl(0.065, 0.02, ACO, 0.075, 0.93, z, (0, 0, 90), n=10); p.cl(0.05, 0.026, CAL2, 0.077, 0.93, z, (0, 0, 90), n=10); p.cx((0.01, 0.05, 0.01), OXI, 0.092, 0.94, z, (30, 0, 0))
    r = Peca()
    r.torno([(0.19, -0.025, OXI), (0.19, 0.025, OXI), (0.145, 0.025, OXI), (0.145, -0.025, OXI)], r=(90, 0, 0), n=14, fecha=True)
    for i in range(3):
        r.cx((0.032, 0.35, 0.03), OXI, 0, 0, 0, (0, 0, i * 60))
    r.cl(0.045, 0.07, OURO, 0, 0, 0, (90, 0, 0), n=8)
    partes = {"corpo": p, "roda": (r, (-0.32, 0.45, 0.31))}
    for k, (nome, tz) in enumerate((("mangueira_1", -0.48), ("mangueira_2", 0.6))):      # duas vacas ao mesmo tempo
        m, z0, tx, ty = Peca(), (-0.18, 0.2)[k], -1.7, 0.35
        m.tubo([(0.3, 0.8, z0), (0.26, 0.98, z0), (0.05, 1.05, z0 * 1.2), (-0.35, 1.0, z0 + (tz - z0) * 0.3), (-0.8, 0.62, z0 + (tz - z0) * 0.6), (-1.2, 0.33, tz), (-1.55, 0.27, tz), (tx, 0.32, tz)], 0.02, COURO, n=5)
        m.torno([(0.02, -0.035, CLARO), (0.05, -0.015, CLARO), (0.05, 0.015, OXI), (0.03, 0.04, OXI)], tx, ty, tz, n=8, mat=METAL)
        for a in (-1, 1):
            for b in (-1, 1):
                c = (tx + a * 0.05, tz + b * 0.05)
                m.tubo([(tx + a * 0.03, 0.35, tz + b * 0.03), (c[0], 0.43, c[1])], 0.009, COURO, n=4)
                m.torno([(0.016, 0.42, CLARO), (0.026, 0.435, CLARO), (0.026, 0.53, COURO), (0.028, 0.555, COURO)], c[0], 0, c[1], n=6, mat=METAL)
        partes[nome] = m
    return partes


def encaixotadora(n):
    """Junta 4 potes, fecha a caixa e, do nível 3 em diante, monta o palete."""
    p, partes = Peca(), {}
    cor, cor2 = "c98f4e", VERDE
    y = paredes(p, n, chao(p, n, 2, 2), (1.05, 1.02, 1.05, 1.0, 0.95)[n - 1], cor, cor2)
    boca(p, n, 1, lambda p, x, y, z: [pote(p, x + d, y, z - 0.03) for d in (-0.13, 0.13)])
    boca(p, n, -1, lambda p, x, y, z: caixa(p, x, y, z + 0.06, 0.46, 0.32, 0.22))
    if n == 1:      # caixa aberta, rolo de barbante e papelão dobrado
        for s in (1, -1):
            p.cx((0.74, 0.44, 0.025), PAPEL, -0.2, y + 0.22, -0.1 + s * 0.36, v=0.05); p.cx((0.025, 0.44, 0.74), PAPEL, -0.2 + s * 0.36, y + 0.22, -0.1, v=0.05)
            p.cx((0.34, 0.02, 0.72), PAPEL, -0.2 + s * 0.51, y + 0.4, -0.1, (0, 0, -s * 24), v=0.05)
            for t in (1, -1):
                pote(p, -0.2 + s * 0.17, y, -0.1 + t * 0.17, 1.65)
        for i in range(5):
            p.cx((0.6, 0.03, 0.42), PAPEL, 0.5 + rr(-0.02, 0.02), y + 0.02 + i * 0.032, 0.62, (0, rr(-5, 5), 0), v=0.1)
        p.cl(0.1, 0.18, PALHA2, 0.62, y + 0.09, -0.62, n=9)
        for x in (-0.86, 0.86):
            p.cx((0.09, 1.25, 0.09), MAD2, x, y + 0.62, 0.8)
        p.cx((1.84, 0.1, 0.1), MAD2, 0, y + 1.22, 0.8)
        a = Peca()      # martelo de fechar, pendurado
        a.cl(0.012, 0.35, PALHA2, 0, -0.17, 0, n=4); a.cx((0.24, 0.14, 0.14), MAD, 0, -0.42, 0, v=0.05); a.cx((0.05, 0.3, 0.05), MAD2, 0, -0.6, 0)
        partes["batente"] = (a, (0.35, y + 1.17, 0.8))
    elif n == 2:      # guia de tábua e prensa de pedal
        for x in (-0.62, 0.22):
            p.cx((0.05, 0.3, 1.5), MAD, x, y + 0.15, 0, v=0.04)
        caixa(p, -0.2, y, -0.3); caixa(p, -0.2, y, 0.5, 0.7, 0.4, 0.6)
        for x in (-0.75, 0.35):
            p.cx((0.1, 1.15, 0.1), CAL, x, y + 0.57, -0.3)
        p.cx((1.28, 0.13, 0.15), OXI, -0.2, y + 1.18, -0.3)
        a = Peca()
        a.cl(0.045, 0.6, GALV, 0, 0.3, 0, n=8); a.cx((0.62, 0.07, 0.6), cor2, 0, 0, 0, q=0.02)
        partes["prensa"] = (a, (-0.2, y + 0.62, -0.3))
        for i in range(6):
            p.cx((0.5, 0.03, 0.6), PAPEL, 0.6, y + 0.02 + i * 0.032, 0.3 + rr(-0.02, 0.02), v=0.1)
        partes["roda"] = (volante(0.24), (0.55, y + 0.62, -0.45)); p.cx((0.08, 0.7, 0.12), MAD2, 0.47, y + 0.35, -0.45)
    elif n == 3:      # pórtico que empilha no palete
        p.cx((1.0, 0.1, 1.0), MAD, -0.3, y + 0.05, 0, v=0.04)
        for i in range(4):
            caixa(p, -0.55 + i % 2 * 0.5, y + 0.1, -0.25 + i // 2 * 0.5, 0.48, 0.32, 0.48)
        for z in (-0.72, 0.72):
            for x in (-0.86, 0.8):
                p.cx((0.09, 1.5, 0.09), ACO, x, y + 0.75, z)
            p.cx((1.75, 0.1, 0.09), ACO, -0.03, y + 1.5, z)
        p.cx((0.12, 0.12, 1.5), OXI, -0.05, y + 1.6, 0); motor(p, 0.4, y + 1.68, 0.72, 0.12, 0.26)
        a = Peca()
        a.cl(0.05, 0.75, GALV, 0, 0, 0, n=8); a.cx((0.2, 0.16, 0.24), cor2, 0, 0.32, 0); a.cx((0.5, 0.05, 0.3), ACO, 0, -0.38, 0)
        caixa(a, 0, -0.72, 0, 0.48, 0.32, 0.48)
        partes["garra"] = (a, (-0.05, y + 1.3, 0))
    elif n == 4:      # mesa giratória e mastro do filme
        m = Peca()
        m.cl(0.62, 0.08, INOX, 0, 0.04, 0, n=20, mat=METAL); m.cx((0.9, 0.08, 0.9), MAD, 0, 0.12, 0, v=0.04)
        for k in range(8):
            caixa(m, -0.22 + k % 2 * 0.44, 0.16 + k // 4 * 0.34, -0.22 + k // 2 % 2 * 0.44, 0.43, 0.33, 0.43)
        for k in range(3):
            m.cx((0.89, 0.13, 0.89), "dfe9ea", 0, 0.27 + k * 0.19, 0, mat=METAL)
        partes["mesa"] = (m, (-0.25, y, 0))
        p.cx((0.2, 1.75, 0.24), OXI, 0.68, y + 0.87, 0.2, q=0.03); p.cx((0.3, 0.12, 0.4), ACO, 0.68, y + 0.06, 0.2)
        for z in (0.12, 0.28):
            p.cx((0.02, 1.5, 0.03), INOX, 0.57, y + 0.9, z, mat=METAL)
        a = Peca()
        a.cx((0.12, 0.42, 0.28), ACO, 0.0, 0, 0); a.cl(0.09, 0.4, "dfe9ea", -0.1, 0, 0, n=12, mat=METAL); a.cl(0.04, 0.5, OURO, -0.1, 0, 0, n=8)
        partes["filme"] = (a, (0.5, y + 0.5, 0.2))
        p.cx((0.34, 0.42, 0.3), CREME2, 0.62, y + 0.21, -0.55, q=0.03); p.cl(0.05, 0.04, OXI, 0.62, y + 0.44, -0.55, n=8)
    else:      # ponte rolante com dois paletes prontos
        for z in (-0.44, 0.44):
            p.cx((0.8, 0.08, 0.78), MAD, -0.35, y + 0.04, z, v=0.04)
            for k in range(3):
                p.cx((0.74, 0.27, 0.74), "dfe9ea" if k % 2 else PAPEL, -0.35, y + 0.215 + k * 0.27, z, mat=METAL if k % 2 else FOSCO, v=0.03)
            for a, b in ((1, 1), (1, -1), (-1, 1), (-1, -1)):
                p.cx((0.05, 0.84, 0.05), OURO, -0.35 + a * 0.37, y + 0.5, z + b * 0.37)
        for x in (-0.88, 0.88):
            for z in (-0.88, 0.88):
                p.cx((0.09, 1.75, 0.09), INOX, x, y + 0.87, z, mat=METAL)
            p.cx((0.12, 0.14, 1.86), "e0a02e", x, y + 1.78, 0)
        a = Peca()
        a.cx((1.76, 0.16, 0.2), "e0a02e", 0, 0, 0, q=0.02); a.cx((0.4, 0.22, 0.36), ACO, -0.35, 0.06, 0, q=0.02); a.cl(0.03, 0.4, CLARO, -0.35, -0.25, 0, n=6)
        a.cx((0.6, 0.06, 0.1), OXI, -0.35, -0.46, 0); a.cx((0.06, 0.16, 0.1), OXI, -0.64, -0.4, 0); a.cx((0.06, 0.16, 0.1), OXI, -0.06, -0.4, 0)
        partes["ponte"] = (a, (0, y + 1.93, 0))
        p.cx((0.4, 0.8, 0.5), BRANCO, 0.58, y + 0.4, 0.5, q=0.03); p.cx((0.42, 0.1, 0.52), cor2, 0.58, y + 0.62, 0.5, q=0.02); mostrador(p, 0.79, y + 0.4, 0.5, 0.1, INOX)
    return {"corpo": p, **partes, "letreiro": letreiro(p, n, "CAIXAS", (0.93, 0.93, 0.95, 0.94, 0.94)[n - 1], 0.8, 0, 1.2, 0.3), "lampada": lampada(p, n, h=3.05 if n != 5 else 3.4)}


ITENS = {f.__name__: f for f in (envasadora_1, caixa_4, placa_lote, quadro_vagas, ordenhadeira_2)}
ITENS.update({"encaixotadora_%d" % n: (lambda n=n: encaixotadora(n)) for n in range(1, 6)})
if __name__ == "__main__":
    roda_tudo(ITENS)
