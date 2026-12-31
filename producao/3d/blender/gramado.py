"""Moitas, flores e pedras do gramado. Folha em branco puro: o jogo pinta com a cor do chão (scripts/planta.gdshader).
Uso: blender -b --factory-startup -t 4 -P producao/3d/blender/gramado.py"""
import sys, os
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import base
from base import *
base.SAIDA = os.path.normpath(os.path.join(AQUI, "../../../modelos/fazenda/gramado"))
F = "ffffff"


def folha(p, x, z, a, h, larg, cai, cor=F):
    """Lâmina de capim dobrada, 3 triângulos."""
    dx, dz = math.cos(a), math.sin(a)
    lx, lz = -dz * larg / 2, dx * larg / 2
    m, t = h * 0.55, h
    b1, b2 = (x - lx, 0, z - lz), (x + lx, 0, z + lz)
    k = cai * 0.35
    c1, c2 = (x + dx * k - lx * 0.8, m, z + dz * k - lz * 0.8), (x + dx * k + lx * 0.8, m, z + dz * k + lz * 0.8)
    v = [p.b.verts.new(q) for q in (b1, b2, c2, c1, (x + dx * cai, t, z + dz * cai))]
    p.face((v[0], v[1], v[2], v[3]), cor); p.face((v[3], v[2], v[4]), cor)


def moita(n, h, larg, cai, raio):
    p = Peca()
    for i in range(n):
        a = i / n * math.tau + rr(-0.4, 0.4)
        r = raio * rr(0.2, 1)
        folha(p, math.cos(a) * r, math.sin(a) * r, a + rr(-0.5, 0.5), h * rr(0.65, 1.1), larg * rr(0.8, 1.2), cai * rr(0.6, 1.2))
    return p


def vira(x, y, z, dx, dy, dz, a, g=0.75):
    """Inclina a flor para fora da moita, para ela aparecer de lado."""
    v = Matrix.Rotation(-a, 3, "Y") @ Matrix.Rotation(-g, 3, "Z") @ Matrix.Rotation(a, 3, "Y") @ Vector((dx, dy, dz))
    return (x + v.x, y + v.y, z + v.z)


def flores(cor, miolo, n=3, h=0.24, r=0.05, petalas=6):
    p = Peca()
    for i in range(n):
        a = i / n * math.tau + rr(-0.4, 0.4); x, z = math.cos(a) * 0.12, math.sin(a) * 0.12; y = h * rr(0.7, 1.15)
        p.cano((x * 0.5, 0, z * 0.5), (x, y, z), 0.006, "5f8c3e", n=3)
        for k in range(petalas):
            b = k / petalas * math.tau
            q = lambda d, s, yy: vira(x, y, z, math.cos(b + s) * d, yy, math.sin(b + s) * d, a)
            p.face((q(0.008, 0, 0.004), q(r * 0.75, -0.42, 0.012), q(r, 0, 0.004), q(r * 0.75, 0.42, 0.012)), cor)
        p.bola(r * 0.36, miolo, *vira(x, y, z, 0, 0.01, 0, a), sub=1)
    for i in range(4):
        folha(p, 0, 0, i * 1.57 + 0.4, 0.13, 0.04, 0.09)
    return p


def trevo():
    p = Peca()
    for i in range(9):
        a = i * 2.4; d = 0.055 * math.sqrt(i + 0.3); x, z, y = math.cos(a) * d, math.sin(a) * d, rr(0.045, 0.085)
        for k in range(3):
            b = k * 2.094 + a; q = lambda e, s: (x + math.cos(b + s) * e, y + e * 0.2, z + math.sin(b + s) * e)
            p.face((q(0, 0), q(0.036, -0.6), q(0.043, 0), q(0.036, 0.6)), ("6fa052", "7fb05c")[k % 2])
    return p


def pedra(c, sx, sy, sz):
    p = Peca(); p.bola((sx, sy, sz), c, 0, sy * 0.35, 0, v=0.05)
    for v in p.b.verts:
        v.co *= rr(0.88, 1.1)
    return p


def torrao():
    p = Peca()
    for i in range(4):
        a = i * 1.7; p.bola((0.035 * rr(0.6, 1.2), 0.022, 0.03), ("8a5c3c", "a5744b")[i % 2], math.cos(a) * 0.09, 0.008, math.sin(a) * 0.09, (0, i * 50, 0), sub=1)
    return p


for nome, f in {
    "curta": lambda: moita(6, 0.13, 0.035, 0.07, 0.07), "media": lambda: moita(8, 0.24, 0.042, 0.13, 0.08), "larga": lambda: moita(7, 0.2, 0.075, 0.14, 0.05),
    "margarida": lambda: flores("f7f3ea", "e8b53a"), "amarela": lambda: flores("f2c33c", "b8742a", 3, 0.2, 0.042, 5), "lilas": lambda: flores("b79ad6", "f2dc8a", 3, 0.26, 0.045, 5),
    "trevo": trevo, "pedra": lambda: pedra("a39d92", 0.09, 0.07, 0.11), "torrao": torrao,
}.items():
    rnd.seed(len(nome) * 7 + ord(nome[-1])); grava(nome, {"corpo": f()})
