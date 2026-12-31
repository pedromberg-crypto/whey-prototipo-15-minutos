"""Peças repetidas das máquinas: chão, paredes, bocas, encaixes, letreiro e lâmpada.
A ENTRADA fica em +z e a SAÍDA em -z, como nas peças do jogo. Os 5 níveis seguem a mesma escada:
1 improviso, 2 reforma, 3 oficina, 4 laticínio, 5 indústria."""
import base
from base import *

base.SAIDA = os.path.normpath(os.path.join(AQUI, "../../../modelos/fazenda/fabrica"))
CREME2, GALV, INOX, CONC, BRANCO = "e3cf9c", "b4bcbb", "d3dadb", "bdb7a9", "eef0ec"
MAD3, CAPIM, MILHO, SOJA, AMEND, COBRE, PAPEL = "9b7046", "8f964f", "e0b040", "cdbb7a", "b9783f", "b8693c", "b98a56"
FRENTE = Matrix.Rotation(math.pi, 4, "Y")      # letreiro virado para -z
LADO = Matrix.Rotation(math.pi / 2, 4, "Y")      # letreiro virado para +x


def chao(p, n, lx, lz):
    """O chão da peça conta o nível. Devolve a altura de cima."""
    if n == 1:
        for x in (lx * 0.35, -lx * 0.35):
            p.cx((0.2, 0.16, lz - 0.1), MAD2, x, 0.08, 0, v=0.03)
        return 0.16
    if n == 2:
        for z in (lz / 2 - 0.3, 0.3 - lz / 2):
            for i in range(2):
                p.cx((lx - 0.12, 0.1, 0.36), TIJ, 0, 0.05 + i * 0.1, z, v=0.05)
        return 0.2
    p.cx((lx - 0.06, 0.15, lz - 0.06), CONC, 0, 0.075, 0, q=0.02)
    if n == 3:
        return 0.15
    p.cx((lx - 0.18, 0.08, lz - 0.18), ACO, 0, 0.19, 0)
    return 0.23


def tabuas(p, y, h, cor, trocadas, torto, X, Z, n=6, m=6):
    for f in (X, -X):
        for i in range(n):
            w, hh = 2 * Z / n, h + rr(-0.03, 0.03) * torto
            p.cx((0.07, hh, w * 0.95), MAD if i in trocadas else cor, f, y + hh / 2, -Z + w * (i + 0.5), (rr(-0.7, 0.7) * torto, 0, 0), v=0.05)
    for f in (Z, -Z):
        for i in range(m):
            w = 2 * X / m
            p.cx((w * 0.95, h, 0.07), cor, -X + w * (i + 0.5), y + h / 2, f, v=0.05)


def chapas(p, y, h, cor, X, Z, passo=0.19):
    n, m = round(2 * Z / passo), round(2 * X / passo)
    for f in (1, -1):
        for i in range(n):
            p.cx((0.05 + i % 2 * 0.03, h, 2 * Z / n), cor, f * X, y + h / 2, -Z + 2 * Z / n * (i + 0.5), v=0.012)
        for i in range(m):
            p.cx((2 * X / m, h, 0.05 + i % 2 * 0.03), cor, -X + 2 * X / m * (i + 0.5), y + h / 2, f * Z, v=0.012)


def cantos(p, y, h, cor, X, Z, e=0.11, torto=0):
    for x in (X, -X):
        for z in (Z, -Z):
            p.cx((e, h, e), cor, x, y + h / 2, z, (0, 0, rr(-1, 1) * torto), v=0.02)


def paredes(p, n, y, h, cor, cor2, X=0.86, Z=0.86):
    """Caixa da máquina, do jeito de cada nível. Devolve a altura de cima da tampa."""
    if n < 4:
        p.cx((2 * X - 0.12, h, 2 * Z - 0.12), MAD2, 0, y + h / 2, 0)
    if n == 1:
        tabuas(p, y, h, cor, (3,), 1, X, Z); cantos(p, y - 0.02, h + 0.06, MAD2, X, Z, 0.12, 1)
        p.cx((2 * X + 0.16, 0.09, 2 * Z + 0.16), MAD2, 0, y + h + 0.05, 0, (0, 0, 0.8))
        return y + h + 0.09
    if n == 2:
        tabuas(p, y, h, cor, (), 0.2, X, Z); cantos(p, y, h + 0.02, CAL, X, Z, 0.12)
        p.cx((2 * X + 0.18, 0.09, 2 * Z + 0.18), cor2, 0, y + h + 0.05, 0)
        return y + h + 0.095
    if n == 3:
        chapas(p, y, h, cor, X, Z); cantos(p, y, h + 0.03, ACO, X + 0.02, Z + 0.02)
        for f in (1, -1):
            p.cx((0.1, 0.08, 2 * Z + 0.08), ACO, f * (X + 0.02), y + h, 0); p.cx((2 * X + 0.08, 0.08, 0.1), ACO, 0, y + h, f * (Z + 0.02))
        p.cx((2 * X + 0.12, 0.07, 2 * Z + 0.12), GALV, 0, y + h + 0.06, 0, mat=METAL)
        return y + h + 0.095
    c = cor if n == 4 else BRANCO
    p.cx((2 * X + 0.1, h, 2 * Z + 0.1), c, 0, y + h / 2, 0, q=0.05)
    p.cx((2 * X + 0.13, 0.12, 2 * Z + 0.13), cor2, 0, y + 0.12, 0, q=0.03)
    if n == 5:
        p.cx((2 * X + 0.12, 0.05, 2 * Z + 0.12), cor, 0, y + 0.24, 0, q=0.02)
    p.cx((2 * X + 0.18, 0.08, 2 * Z + 0.18), GALV, 0, y + h + 0.03, 0, mat=METAL)
    return y + h + 0.07


ARO = (MAD2, CAL, ACO, INOX, INOX)


def boca(p, n, s, dentro=None, x=-0.5, Z=0.93):
    """Abertura para a esteira. s = 1 na entrada, -1 na saída."""
    z = s * (Z + (n > 2) * 0.01)
    p.cx((0.8, 0.72, 0.06), ARO[n - 1], x + 0.05, 0.86, z)
    p.cx((0.64, 0.56, 0.05), PRETO, x + 0.05, 0.86, z + s * 0.02)
    p.cx((0.6, 0.05, 0.14), ACO, x + 0.05, 0.6, z + s * 0.03)
    if dentro:
        dentro(p, x + 0.05, 0.625, z + s * 0.03)


def encaixe(p, s, x=-0.5, meio=1.0):
    """Ponta de cano: azul entra, amarela sai."""
    p.cl(0.14, 0.4, CLARO, x, 0.35, s * (meio - 0.21), (90, 0, 0), n=10)
    p.cl(0.2, 0.08, "4aa3cf" if s > 0 else "f1c84b", x, 0.35, s * (meio - 0.05), (90, 0, 0), n=12)
    p.cl(0.11, 0.02, "142b38", x, 0.35, s * (meio - 0.001), (90, 0, 0), n=10)


def pote(p, x, y, z, e=1.0, faixa=OXI):
    p.torno([(0.095, 0, LEITE), (0.095, 0.05, faixa), (0.095, 0.135, LEITE), (0.095, 0.19, COURO), (0.1, 0.195, COURO), (0.1, 0.245, COURO)], x, y, z, n=9, e=e)


def moega(p, x, y, z, l, h, cor, grao=None, aro=None, fundo=0.35, mat=FOSCO, solto=None):
    """Funil quadrado. grao = cor do que está dentro. solto = o grão vira a parte "grao", que o jogo troca de cor."""
    k = 1 / math.sqrt(2)
    p.cl(l * k * fundo, h, cor, x, y + h / 2, z, (0, 45, 0), rt=l * k, n=4, mat=mat)
    for s in (1, -1):
        p.cx((l + 0.05, 0.08, 0.045), aro or cor, x, y + h + 0.02, z + s * l / 2); p.cx((0.045, 0.08, l + 0.05), aro or cor, x + s * l / 2, y + h + 0.02, z)
    if grao and solto is not None:
        g = Peca(); g.cl(l * k * 0.97, 0.1, grao, 0, 0, 0, (0, 45, 0), rt=l * 0.12, n=4); solto["grao"] = (g, (x, y + h + 0.03, z))
    elif grao:
        p.cl(l * k * 0.97, 0.1, grao, x, y + h + 0.03, z, (0, 45, 0), rt=l * 0.12, n=4)


def tanque(p, r, y, h, x, z, cor, faixa=None, tampa=0.2, fundo=0.0, n=16, aros=None, mat=METAL):
    """Cilindro em pé com tampa em cone; fundo em cone se pedir. y é onde começa a parte reta."""
    per = ([(r * 0.22, -fundo, cor)] if fundo else []) + [(r, 0, cor), (r, h, cor), (r * 0.28, h + tampa, cor)]
    p.torno(per, x, y, z, n=n, mat=mat)
    p.cl(r * 0.24, 0.1, OXI, x, y + h + tampa + 0.03, z, n=8)
    if faixa:
        p.cl(r + 0.013, h * 0.14, faixa, x, y + h * 0.76, z, n=n)
    for k in ((0.05, 0.95) if aros else ()):
        p.cl(r + 0.02, 0.05, aros, x, y + h * k, z, n=n)


def pernas(p, r, y0, y1, x, z, cor, e=0.035):
    for a in (45, 135, 225, 315):
        c, s = math.cos(math.radians(a)) * r, math.sin(math.radians(a)) * r
        p.cano((x + c, y0, z + s), (x + c, y1, z + s), e, cor, METAL, 5)


def escada(p, x, z, y0, y1, l=0.26, cor=ACO):
    """Encostada no lado +x."""
    for s in (l / 2, -l / 2):
        p.cano((x, y0, z + s), (x, y1, z + s), 0.018, cor, n=4)
    n = int((y1 - y0) / 0.26)
    for i in range(n):
        y = y0 + (i + 0.6) * (y1 - y0) / n
        p.cx((0.024, 0.024, l), cor, x, y, z)


def curva(p, pts, r, cor, mat=METAL, n=7):
    """Cano com cotovelo: quebra cada canto em dois."""
    pts = [Vector(a) for a in pts]
    q = [pts[0]]
    for a, b, c in zip(pts, pts[1:], pts[2:]):
        d = min(r * 1.6, (a - b).length * 0.45, (c - b).length * 0.45)
        q += [b + (a - b).normalized() * d, b + (c - b).normalized() * d]
    p.tubo(q + [pts[-1]], r, cor, mat, n)


def motor(p, x, y, z, r=0.13, l=0.3, g=0, cor=ACO):
    """Deitado no eixo z; g = 90 deita no eixo x."""
    m = (90, 0, 0) if not g else (0, 0, 90)
    p.cl(r, l, cor, x, y, z, m, n=10); p.cl(r * 0.8, l + 0.08, COURO, x, y, z, m, n=10)
    p.cx((r * 1.4, 0.06, l) if not g else (l, 0.06, r * 1.4), COURO, x, y - r, z); p.cx((0.08, 0.08, 0.1), cor, x, y + r, z)


def volante(r, cor=OXI, raios=4, g=0.045):
    """Roda que gira no eixo x."""
    p = Peca()
    p.torno([(r, -g / 2, cor), (r, g / 2, cor), (r - g * 1.3, g / 2, cor), (r - g * 1.3, -g / 2, cor)], r=(0, 0, 90), n=14, fecha=True)
    for i in range(raios):
        p.cx((g * 0.7, r * 1.86, g), cor, 0, 0, 0, (i * 180 / raios + 15, 0, 0))
    p.cl(0.05, g + 0.05, ACO, 0, 0, 0, (0, 0, 90), n=8)
    return p


def correia(p, x, y1, z1, R, y2, z2, r):
    d = Vector((y2 - y1, z2 - z1)).normalized()
    for s in (1, -1):
        n = Vector((-d.y, d.x)) * s
        p.cano((x, y1 + n.x * R, z1 + n.y * R), (x, y2 + n.x * r, z2 + n.y * r), 0.018, COURO, n=4)


def mostrador(p, x, y, z, r, aro):
    """Relógio virado para +x."""
    p.cl(r, 0.05, aro, x, y, z, (0, 0, 90), n=12); p.cl(r * 0.8, 0.06, CAL, x + 0.005, y, z, (0, 0, 90), n=12)
    p.cx((0.02, r * 1.1, 0.025), OXI, x + 0.035, y + r * 0.15, z, (35, 0, 0))


def corrimao(p, y, X=0.86, Z=0.86, h=0.75, cor=ACO):
    for x in (X, -X):
        for z in (Z, -Z):
            p.cx((0.05, h, 0.05), cor, x, y + h / 2, z)
    for k in (0.55, 1):
        for f in (1, -1):
            p.cx((0.04, 0.04, 2 * Z), cor, f * X, y + h * k, 0); p.cx((2 * X, 0.04, 0.04), cor, 0, y + h * k, f * Z)


def letreiro(p, n, nome, x, y, z, l, h, m0=LADO, cor=MAD2):
    """Quadro caiado com o nome. Sem m0, virado para +x."""
    pq = Peca() if m0 is not LADO else p
    if m0 is LADO:
        p.cx((0.05, h + 0.09, l + 0.12), cor, x, y, z); p.cx((0.02, h, l), CAL, x + 0.022, y, z)
    q = Peca()
    q.letras(nome, 0, 0, 0.036, min(l * 0.86, len(nome) * h * 0.55), (1.0, 0.5, 0.4, 0.3, 0.3)[n - 1], m0=Matrix.Translation((x, y, z)) @ m0)
    return q


def lampada(p, n, x=0.9, z=-0.93, h=3.05):
    """Poste com o sinal. A lâmpada é parte solta: o jogo troca a cor."""
    cor = MAD2 if n < 3 else ACO
    p.cl(0.035, h - 0.2, cor, x, h / 2 + 0.1, z, n=6); p.cx((0.05, 0.05, 0.3), cor, x, h, z + 0.11)
    p.cl(0.2, 0.13, OXI, x, h - 0.05, z + 0.24, rt=0.07, n=8)
    q = Peca()
    q.bola(0.13, "2e9e63", 0, 0, 0)
    return q, (x, h - 0.17, z + 0.24)


def caixa(p, x, y, z, l=0.72, h=0.46, f=0.72, g=0, fita=True, cor=PAPEL):
    """Caixa de papelão fechada."""
    p.cx((l, h, f), cor, x, y + h / 2, z, (0, g, 0), v=0.05)
    if fita:
        p.cx((l * 0.12, h + 0.006, f + 0.006), "d9c08c", x, y + h / 2, z, (0, g, 0))


def roda_tudo(itens):
    pedidos = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    for i, (nome, f) in enumerate(itens.items()):
        if not pedidos or nome in pedidos or nome.rsplit("_", 1)[0] in pedidos:
            rnd.seed(7 + i)
            grava(nome, f())
