"""Serra, mata, araucárias e arbustos de fora da cerca. Tudo visto de longe: poucas faces, e a cor em cada face.
Uso: blender -b --factory-startup -t 4 -P producao/3d/blender/paisagem.py"""
import sys, os
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from mathutils import noise
import base
from base import *
base.SAIDA = os.path.normpath(os.path.join(AQUI, "../../../modelos/fazenda/horizonte"))

# ---------------------------------------------------------------- serra

DE, ATE = 300.0, 1240.0       # metros do meio da fazenda. A mata do jogo começa um pouco antes
VOLTA, FAIXAS = 232, 34       # pontos em cada anel e anéis
# os picos que dão rosto à serra: graus em volta da fazenda, distância, altura e largura
PICOS = [(-101, 950, 175, 230), (-80, 1030, 120, 170), (-38, 960, 150, 260), (12, 980, 190, 210), (30, 940, 105, 150),
         (78, 990, 150, 270), (128, 950, 180, 200), (146, 1010, 115, 160), (196, 970, 165, 250), (225, 1010, 125, 180)]
CELULA = 7.0                  # da grade em que o relevo é gasto antes de virar anel


def suave(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def relevo():
    """Altura em uma grade quadrada: morros redondos perto e serra de crista atrás, gasta pela chuva."""
    n = int(ATE * 2.1 / CELULA)
    xs = (np.arange(n) - n / 2) * CELULA
    X, Z = np.meshgrid(xs, xs)
    R = np.hypot(X, Z)
    morro, crista, larga = np.zeros((n, n)), np.zeros((n, n)), np.zeros((n, n))
    for j in range(n):
        for i in range(n):
            if DE - 40 < R[j, i] < ATE + 40:
                x, z = xs[i], xs[j]
                morro[j, i] = noise.fractal(Vector((x / 170, z / 170, 3.1)), 1.0, 2.0, 3)
                crista[j, i] = noise.ridged_multi_fractal(Vector((x / 330 + 7.7, z / 330, 1.9)), 0.95, 2.1, 5, 1.0, 2.0)
                larga[j, i] = noise.noise(Vector((x / 620, z / 620, 9.4)))      # onde a serra é alta e onde ela abre
    crista = np.clip(crista / 2.4, 0, 1.15)
    h = (15 + morro * 26) * suave(DE, 430, R) * (1 - 0.35 * suave(560, 700, R))
    h = h + (34 + 175 * crista) * suave(600, 980, R) * np.clip(0.62 + 0.9 * larga, 0.35, 1.2)
    sobe = np.zeros((n, n))
    for graus, dist, alto, largo in PICOS:
        a = math.radians(graus)
        d = np.hypot(X - math.cos(a) * dist, Z - math.sin(a) * dist) / largo
        sobe = np.maximum(sobe, alto * np.exp(-d ** 1.5))
    h = h + sobe * np.clip(0.12 + 1.25 * crista, 0, 1.45)      # o pico cresce pelas cristas, e não como um cone
    talude = math.tan(math.radians(50)) * CELULA
    for _ in range(14):      # o que passa do ângulo escorrega para o vizinho mais baixo
        anda = np.zeros_like(h)
        for eixo, s in ((0, 1), (0, -1), (1, 1), (1, -1)):
            d = np.clip(h - np.roll(h, s, eixo) - talude, 0, None) * 0.07
            anda += np.roll(d, -s, eixo) - d
        h = h + anda
    return h, n


def serra():
    h, n = relevo()

    def altura(x, z):
        u, v = x / CELULA + n / 2, z / CELULA + n / 2
        i, j = int(u), int(v)
        a, b = u - i, v - j
        return (h[j, i] * (1 - a) + h[j, i + 1] * a) * (1 - b) + (h[j + 1, i] * (1 - a) + h[j + 1, i + 1] * a) * b
    p = Peca()
    aneis = []
    for f in range(FAIXAS):
        r = DE + (ATE - DE) * (f / (FAIXAS - 1)) ** 1.15
        anel = []
        for k in range(VOLTA):
            a = (k + 0.5 * (f % 2) + rr(-0.22, 0.22)) / VOLTA * math.tau
            q = r + (rr(-7, 7) if 0 < f < FAIXAS - 1 else 0)
            x, z = math.cos(a) * q, math.sin(a) * q
            anel.append(p.b.verts.new((x, -3.0 if f == 0 else altura(x, z), z)))
        aneis.append(anel)
    for f in range(FAIXAS - 1):
        for k in range(VOLTA):
            m, o = (k + 1) % VOLTA, aneis[f]
            c = aneis[f + 1]
            tri = ((o[k], c[k], o[m]), (o[m], c[k], c[m])) if f % 2 == 0 else ((o[k], c[k], c[m]), (o[k], c[m], o[m]))
            for t in tri:
                p.face(t, chao_da_serra(t))
    return p


def mistura(a, b, t):
    A, B = cor_de(a), cor_de(b)
    return tuple(A[i] * (1 - t) + B[i] * t for i in range(3)) + (1.0,)


def chao_da_serra(t):
    a, b, c = (v.co for v in t)
    m = (a + b + c) / 3
    nn = (b - a).cross(c - a).normalized()
    ingreme = math.degrees(math.acos(min(1, abs(nn.y))))
    r = math.hypot(m.x, m.z)
    mancha = noise.noise(Vector((m.x / 90, m.z / 90, 5.0)))
    pasto = mistura("86a457", "6f9450", min(1, max(0, 0.5 + mancha)))
    mato = mistura("4f7a48", "5e8550", min(1, max(0, 0.5 + mancha * 1.5)))
    pedra = mistura("8f8a90", "9f9896", min(1, max(0, 0.45 + mancha * 1.4)))
    campo = mistura("9aa873", "8a9f6c", min(1, max(0, 0.5 + mancha)))      # o capim de altitude
    k = max(0, min(1, (r - 330) / 160 + mancha * 0.9))
    cor = [pasto[i] * (1 - k) + mato[i] * k for i in range(3)]
    k = max(0, min(1, (m.y - 150 + mancha * 60) / 60))
    cor = [cor[i] * (1 - k) + campo[i] * k for i in range(3)]
    k = max(0, min(1, (ingreme - 39 + max(0, m.y - 130) * 0.07 + mancha * 8) / 9)) * max(0, min(1, (m.y - 70) / 60))
    cor = [cor[i] * (1 - k) + pedra[i] * k for i in range(3)]
    # a neblina do jogo clareia o que está longe: aqui a serra escurece e azula, para continuar com corpo
    k = max(0, min(1, (r - 520) / 420))
    v = rr(0.97, 1.03)
    return tuple(min(1, x * v * (1 - k * q)) for x, q in zip(cor, (0.50, 0.30, 0.22))) + (1.0,)


# ---------------------------------------------------------------- mata

def copa(p, x, y, z, raio, alto, escura, clara, sub=2, torto=0.16):
    """Uma copa: redonda, amassada, clara em cima e escura embaixo."""
    k = bmesh.ops.create_icosphere(p.b, subdivisions=sub, radius=1)["verts"]
    s = rr(0, 90)
    for v in k:
        q = v.co.copy()
        g = 1 + noise.noise(q * 1.7 + Vector((s, s, 0))) * torto * 2.2
        v.co = Vector((x + q.x * raio * g, y + (q.y if q.y > 0 else q.y * 0.55) * alto * g, z + q.z * raio * g))
    for f in {f for v in k for f in v.link_faces}:
        m = f.calc_center_median()
        t = max(0, min(1, 0.5 + (m.y - y) / alto * 0.62 + rr(-0.09, 0.09)))
        c = mistura(escura, clara, t)
        f.material_index = FOSCO
        for l in f.loops:
            l[p.cor] = c


def tronco(p, h, raio, cor="6b4a33"):
    p.cano((0, -1.2, 0), (0, h, 0), raio, cor, n=5, fim=raio * 0.6)


def arvore(tipo):
    p = Peca()
    if tipo == 1:      # redonda e cheia
        tronco(p, 5, 0.45)
        copa(p, 0, 8, 0, 4.3, 3.9, "3d6438", "7fa651")
        copa(p, 2.6, 6.6, 1.0, 2.6, 2.3, "3a6036", "719a4c", sub=1)
    elif tipo == 2:      # alta, de duas copas
        tronco(p, 8, 0.4)
        copa(p, 0, 9, 0, 3.0, 3.4, "35593a", "648c4b")
        copa(p, 0.5, 13, 0.3, 2.1, 2.5, "3d6440", "7ba050", sub=1)
    elif tipo == 3:      # larga e baixa
        tronco(p, 4, 0.5)
        for a, r in ((0, 3.2), (2.2, 2.8), (4.1, 3.0)):
            copa(p, math.cos(a) * 2.5, 6 + rr(-0.6, 0.6), math.sin(a) * 2.5, r, r * 0.72, "44693a", "8fae55", sub=1 if a else 2)
    return p


def bosque(n, raio, escura="35593a", clara="6f974e"):
    """Muitas copas em uma peça só, para a mata que cobre os morros."""
    p = Peca()
    for i in range(n):
        a, d = i * 2.4, raio * math.sqrt((i + 0.4) / n)
        q = rr(2.6, 4.2)
        copa(p, math.cos(a) * d, q * 0.95 + rr(0, 2.2), math.sin(a) * d, q, q * rr(0.85, 1.25), escura, clara, sub=1, torto=0.1)
    return p


def araucaria(h, andares, seco=0):
    """O pinheiro do Paraná: tronco reto e limpo, e a copa em taça, com os galhos subindo como um candelabro."""
    p = Peca()
    p.cano((0, -1.5, 0), (0, h, 0), 0.55, "5e4634", n=7, fim=0.24)
    for i, (y, raio, n) in enumerate(andares):
        for k in range(n):
            a = (k + 0.5 * (i % 2) + rr(-0.12, 0.12)) / n * math.tau
            q = raio * rr(0.88, 1.08)
            dx, dz = math.cos(a), math.sin(a)
            y0, y1 = y * h - 1.0, y * h + raio * 0.30 + rr(-0.2, 0.3)
            meio = (dx * q * 0.55, y0 + 0.1, dz * q * 0.55)
            p.cano((0, y0, 0), meio, 0.13, "57402f", n=3)
            p.cano(meio, (dx * q, y1, dz * q), 0.11, "57402f", n=3, fim=0.07)
            copa(p, dx * q, y1 + 0.25, dz * q, raio * 0.33, 0.95, "2c4f38", "55804c", sub=1, torto=0.08)
            if raio > 4.0:
                copa(p, dx * q * 0.62, y0 + 0.75, dz * q * 0.62, raio * 0.24, 0.7, "2a4a36", "4a7446", sub=1, torto=0.08)
    copa(p, 0, h + 0.4, 0, 1.7, 1.0, "315640", "5f8a50", sub=1, torto=0.08)
    return p


def palmeira(h):
    """Jerivá: tronco fino e uma coroa de folhas caídas."""
    p = Peca()
    p.tubo([(0, -1, 0), (0.15, h * 0.5, 0.05), (0.1, h, 0.1)], 0.2, "8b7a63", n=5)
    for k in range(11):
        a = k / 11 * math.tau + rr(-0.15, 0.15)
        dx, dz, l, sobe = math.cos(a), math.sin(a), rr(2.7, 3.4), rr(0.5, 1.4)
        v = []
        for t, y, w in ((0.03, 0.0, 0.12), (0.45, sobe, 0.62), (0.8, sobe * 0.55, 0.5), (1.0, -0.5, 0.06)):
            for s in (-1, 1):
                v.append(p.b.verts.new((0.1 + dx * l * t - dz * w * s, h + y - abs(w) * 0.25, 0.1 + dz * l * t + dx * w * s)))
        for i in range(3):
            p.face((v[i * 2], v[i * 2 + 1], v[i * 2 + 3], v[i * 2 + 2]), mistura("4a7540", "86a850", 0.25 + 0.3 * i + rr(-0.1, 0.1)))
    copa(p, 0.1, h - 0.25, 0.1, 0.42, 0.5, "b0702c", "d8a03c", sub=1)
    return p


def arbusto(n, escura, clara, flor=None):
    p = Peca()
    for i in range(n):
        a, d = i * 2.4, 0.75 * math.sqrt(i)
        q = rr(0.62, 1.0)
        copa(p, math.cos(a) * d, q * 0.6, math.sin(a) * d, q, q * rr(0.8, 1.15), escura, clara, sub=1, torto=0.12)
    if flor:
        for i in range(16):
            a, d = i * 2.4, 0.42 * math.sqrt(i + 0.5)
            p.bola(0.11, flor, math.cos(a) * d, 1.15 - d * 0.24 + rr(-0.08, 0.1), math.sin(a) * d, sub=1, v=0.1)
    return p


for nome, f in {
    "serra": serra, "arvore_1": lambda: arvore(1), "arvore_2": lambda: arvore(2), "arvore_3": lambda: arvore(3),
    "bosque_1": lambda: bosque(9, 9.5), "bosque_2": lambda: bosque(7, 8.0, "3f6338", "82a552"),
    "araucaria_1": lambda: araucaria(23, ((0.99, 4.6, 9), (0.87, 5.6, 10), (0.75, 3.6, 7))),
    "araucaria_2": lambda: araucaria(19, ((0.98, 5.4, 10), (0.83, 3.9, 8))),
    "palmeira": lambda: palmeira(9.5),
    "arbusto_1": lambda: arbusto(4, "44693a", "8dac54"), "arbusto_2": lambda: arbusto(5, "3c6038", "759b4c", "c9579b"),
}.items():
    rnd.seed(len(nome) * 7 + ord(nome[-1])); grava(nome, {"corpo": f()})
