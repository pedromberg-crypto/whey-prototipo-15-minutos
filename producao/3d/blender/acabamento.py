"""Teste de acabamento (Q5): pega uma peça pronta do jogo e devolve com cantos macios, sombra nos encaixes e material.
Serve para qualquer .glb do jogo. A forma e as cores não mudam.
O que vai em cada vértice: UV1 = onde a textura de detalhe cai, no sentido do comprimento da peça. UV2.x = sombra (1 = aberto).
UV2.y = tipo (0 pintado, 1 madeira, 2 metal) + 0,9 x o quanto é canto, onde o uso gasta.
Uso: blender -b --factory-startup -P acabamento.py -- [detalhe] [maquina_a maquina_b ...]"""
import colorsys, os, sys, math, random
import numpy as np
AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import base
from base import *
import maq
from mathutils.bvhtree import BVHTree

MODELOS = os.path.normpath(os.path.join(AQUI, "../../../modelos/fazenda"))
FONTE_ = os.path.join(AQUI, "fonte", "acabamento")
SAI = os.path.join(MODELOS, "acabamento")
R = random.Random(5)


# ------------------------------------------------------------------ textura: R = veio, G = riscos, B = manchas
def detalhe():
    n = 512
    g = np.random.default_rng(4)
    fy, fx = np.meshgrid(np.fft.fftfreq(n), np.fft.fftfreq(n), indexing="ij")

    def filtra(sx, sy):      # em círculo: a textura emenda com ela mesma
        a = np.fft.ifft2(np.fft.fft2(g.standard_normal((n, n))) * np.exp(-2 * (np.pi ** 2) * ((fx * sx) ** 2 + (fy * sy) ** 2))).real
        return (a - a.mean()) / a.std()

    def nivela(a):
        o = np.argsort(np.argsort(a.ravel())).reshape(a.shape) / a.size
        return o
    torto = filtra(60, 30) * 7
    linhas = filtra(90, 2.2) * 0.75 + filtra(60, 1.0) * 0.45 + filtra(120, 7) * 0.6
    yy, xx = np.mgrid[0:n, 0:n]
    linhas = linhas[(yy + torto.astype(int)) % n, xx]
    veio = nivela(linhas)
    veio = np.where(veio < 0.16, veio * 1.4, 0.35 + veio * 0.65)      # poucos riscos escuros e o resto claro
    risco = np.zeros((n, n))
    for _ in range(170):
        x, y, a, c, f = g.uniform(0, n), g.uniform(0, n), g.normal(0, 0.5), g.uniform(15, 110), g.uniform(0.35, 1)
        for t in np.arange(0, c, 0.5):
            risco[int(y + math.sin(a) * t) % n, int(x + math.cos(a) * t) % n] = max(risco[int(y + math.sin(a) * t) % n, int(x + math.cos(a) * t) % n], f * math.sin(math.pi * t / c))
    risco = np.clip(risco + np.clip(filtra(30, 0.7), 0, 3) * 0.10, 0, 1)
    mancha = nivela(filtra(40, 40) * 1.0 + filtra(14, 14) * 0.6 + filtra(5, 5) * 0.34)
    px = np.ones((n, n, 4), np.float32)
    px[..., 0], px[..., 1], px[..., 2] = veio, risco, mancha
    im = bpy.data.images.new("detalhe", n, n)
    im.colorspace_settings.name = "Non-Color"
    im.pixels.foreach_set(px.ravel())
    im.filepath_raw = os.path.join(SAI, "detalhe.png")
    im.file_format = "PNG"
    im.save()


# ------------------------------------------------------------------ uma peça
def ilhas(b):
    b.faces.ensure_lookup_table()
    visto, l = set(), []
    for f in b.faces:
        if f.index in visto:
            continue
        visto.add(f.index)
        fila, g = [f], []
        while fila:
            x = fila.pop()
            g.append(x)
            for e in x.edges:
                for y in e.link_faces:
                    if y.index not in visto:
                        visto.add(y.index); fila.append(y)
        l.append(g)
    return l


def medida(g):
    """O comprimento, o meio e as três direções de um pedaço, pelas arestas retas dele."""
    vs = {v for f in g for v in f.verts}
    es = {e for f in g for e in f.edges}
    m = sum((v.co for v in vs), Vector()) / len(vs)
    d = max(es, key=lambda e: e.calc_length())
    d = (d.verts[1].co - d.verts[0].co).normalized()
    if len(vs) > 60 and max(abs(d.x), abs(d.y), abs(d.z)) < 0.98:
        d = Vector((0, 0, 1))
    u = max((e for e in es), key=lambda e: abs(1 - abs((e.verts[1].co - e.verts[0].co).normalized().dot(d))) * e.calc_length(), default=None)
    u = (u.verts[1].co - u.verts[0].co)
    u = (u - d * u.dot(d))
    u = u.normalized() if u.length > 1e-5 else d.orthogonal().normalized()
    w = d.cross(u)
    t = [max((v.co - m).dot(k) for v in vs) - min((v.co - m).dot(k) for v in vs) for k in (d, u, w)]
    return m, (d, u, w), t


def tipo(g, c, metal):
    if metal[g[0].material_index]:
        return 2
    h, s, v = colorsys.rgb_to_hsv(*g[0].loops[0][c][:3])
    if 0.42 < h < 0.62 and 0.02 < s < 0.19 and v > 0.4:      # cinza frio: aço
        return 2
    return 1 if 0.045 < h < 0.115 and 0.22 < s < 0.7 and v < 0.7 else 0      # marrom


def direcoes(n):
    l = []
    for i in range(n):
        z = 1 - (i + 0.5) / n
        a = i * 2.399963
        r = math.sqrt(1 - z * z)
        l.append(Vector((math.cos(a) * r, math.sin(a) * r, z)))
    return l


def acabar(ob, arvore, chao, artesanal, corta=(), canto=0.016, torto=0.0, pregos=False, some=True):
    me = ob.data
    metal = ["metal" in m.name for m in me.materials]
    b = bmesh.new()
    b.from_mesh(me)
    b.transform(ob.matrix_world)
    c = b.loops.layers.float_color.active or b.loops.layers.color.active
    bmesh.ops.remove_doubles(b, verts=b.verts, dist=0.0002)
    bmesh.ops.dissolve_limit(b, angle_limit=0.01, verts=b.verts, edges=b.edges, delimit={"MATERIAL"}) if some else None
    # o que ninguém vê: fechado por todos os lados
    if some:
        ds = direcoes(26)
        fora = []
        for f in b.faces:
            q = f.normal.to_track_quat("Z", "Y")
            p = f.calc_center_median()
            if p.z < 0.012 + chao and f.normal.z < -0.9:
                fora.append(f); continue
            pts = [p] + [p.lerp(v.co, 0.85) for v in f.verts]
            if all(all(arvore.ray_cast(x + f.normal * 0.0012, q @ d)[0] for d in ds) for x in pts):
                fora.append(f)
        bmesh.ops.delete(b, geom=fora, context="FACES")
    if torto:
        for g in ilhas(b):
            m, (d, u, w), t = medida(g)
            if t[0] > 0.7:
                vs = list({v for f in g for v in f.verts})
                k = torto * (1.0 if t[0] < 2.6 else 0.35)
                bmesh.ops.rotate(b, cent=m, matrix=Matrix.Rotation(math.radians(R.gauss(0, k)), 3, w) @ Matrix.Rotation(math.radians(R.gauss(0, k)), 3, u), verts=vs)
    # cantos macios, no tamanho de cada pedaço
    quina = b.faces.layers.int.new("quina")
    baldes = {}
    for g in ilhas(b):
        t = sorted(medida(g)[2])
        k = min(canto, t[0] * 0.24)
        if k < 0.0035:
            continue
        for e in {e for f in g for e in f.edges}:
            if len(e.link_faces) == 2 and e.calc_face_angle(0) > 0.62 and e.calc_length() > max(0.05, k * 3):
                baldes.setdefault(round(k, 3), set()).add(e)
    for k, es in baldes.items():
        es = [e for e in es if e.is_valid]
        r = bmesh.ops.bevel(b, geom=es, offset=k, segments=1, affect="EDGES", clamp_overlap=True, loop_slide=True)
        for f in r["faces"]:
            f[quina] = 1
    for z in corta:
        bmesh.ops.bisect_plane(b, geom=list(b.verts) + list(b.edges) + list(b.faces), plane_co=(0, 0, z), plane_no=(0, 0, 1))
    b.normal_update()
    uv = b.loops.layers.uv.new("detalhe")
    u2 = b.loops.layers.uv.new("sombra")
    novos = []
    for g in ilhas(b):
        m, (d, u, w), t = medida(g)
        k = tipo(g, c, metal)
        so = (R.random(), R.random())
        if pregos and k == 1 and t[0] > 0.8:
            chata, larga = (w, u) if t[2] < t[1] else (u, w)
            e = min(t[1], t[2]) / 2
            for s in (1, -1):
                for lado in (1, -1):
                    for v in ((0.25, -0.25) if max(t[1], t[2]) > 0.11 else (0,)):
                        novos.append((m + d * s * (t[0] / 2 - 0.07) + larga * v * max(t[1], t[2]) + chata * lado * (e + 0.001), chata * lado))
        redondo = len(g) > 24
        for f in g:
            n = f.normal
            for l in f.loops:
                p = l.vert.co - m
                x = p.dot(d)
                if redondo:
                    y = math.atan2(p.dot(w), p.dot(u)) * 0.3
                else:
                    y = p.dot(u) if abs(n.dot(w)) >= abs(n.dot(u)) else p.dot(w)
                    if abs(n.dot(d)) > 0.8:
                        x, y = p.dot(u) * 0.25, p.dot(w)
                l[uv].uv = (x / 1.1 + so[0], y / 0.62 + so[1])
                l[u2].uv = (1.0, k + 0.9 * f[quina])
    for p, n in novos:
        q = n.to_track_quat("Z", "Y").to_matrix().to_4x4()
        k = bmesh.ops.create_cone(b, cap_ends=True, segments=6, radius1=0.013, radius2=0.008, depth=0.007)["verts"]
        for v in k:
            v.co = Matrix.Translation(p + n * 0.003) @ q @ v.co
        for f in {f for v in k for f in v.link_faces}:
            f.material_index = 0
            for l in f.loops:
                l[c] = (0.36, 0.35, 0.34, 1); l[u2].uv = (1, 2.0); l[uv].uv = (p.x, p.z)
    # sombra nos encaixes: quanto do céu cada canto vê, até 0,7 m
    b.normal_update()
    ds = direcoes(36)
    for v in b.verts:
        for f in v.link_faces:
            n = (f.normal * 0.6 + v.normal * 0.4).normalized()
            q = n.to_track_quat("Z", "Y")
            m = f.calc_center_median()      # um pouco para dentro da face: a ponta do cano fica escondida no anel e não vale pela peça toda
            o = v.co.lerp(m, min(0.45, 0.11 / max((m - v.co).length, 0.001))) + n * 0.006
            s = peso = 0.0
            for d in ds:
                x = q @ d
                peso += d.z
                h = arvore.ray_cast(o, x, 0.7)
                dist = h[3] if h[0] else None
                if x.z < -0.02:
                    a = (chao - o.z) / x.z
                    if 0 <= a < 0.7 and (dist is None or a < dist):
                        dist = a
                if dist is not None:
                    s += d.z * (1 - dist / 0.7)
            for l in f.loops:
                if l.vert is v:
                    l[u2].uv = (1 - s / peso, l[u2].uv.y)
    perto = {}      # onde duas peças se encostam no mesmo plano, a sombra é uma só
    for f in b.faces:
        for l in f.loops:
            n = f.normal
            perto.setdefault((round(l.vert.co.x / 0.03), round(l.vert.co.y / 0.03), round(l.vert.co.z / 0.03), round(n.x * 2), round(n.y * 2), round(n.z * 2)), []).append(l)
    for ls in perto.values():
        s = sum(l[u2].uv.x for l in ls) / len(ls)
        for l in ls:
            l[u2].uv.x = s
    for f in b.faces:
        f.smooth = True
    for e in b.edges:
        e.smooth = not (len(e.link_faces) == 2 and e.calc_face_angle(0) > 0.95)
    b.transform(ob.matrix_world.inverted())
    b.to_mesh(me)
    b.free()
    m = ob.modifiers.new("n", "WEIGHTED_NORMAL")
    m.keep_sharp = True
    m.weight = 60
    me.calc_loop_triangles()
    return len(me.loop_triangles)


def limpa():
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o)


def grava_cena(nome):
    for o in bpy.data.objects:
        o.select_set(o.type == "MESH")
        if o.type == "MESH":
            a = o.data.color_attributes
            a.active_color_index = 0
            a.render_color_index = 0
    bpy.ops.export_scene.gltf(filepath=os.path.join(SAI, nome + ".glb"), export_format="GLB", use_selection=True, export_yup=True, export_apply=True,
                              export_vertex_color="ACTIVE", export_animations=False, export_cameras=False, export_lights=False, export_texcoords=True, export_materials="EXPORT")


def peca(nome, de, l, **k):
    limpa()
    bpy.ops.import_scene.gltf(filepath=de)
    obs = [o for o in bpy.data.objects if o.type == "MESH"]
    for o in [o for o in bpy.data.objects if o.type != "MESH"]:
        for f in o.children:
            m = f.matrix_world.copy(); f.parent = None; f.matrix_world = m
        bpy.data.objects.remove(o)
    bpy.context.view_layer.update()
    vs, fs = [], []
    for o in obs:
        i = len(vs)
        vs += [o.matrix_world @ v.co for v in o.data.vertices]
        fs += [[i + x for x in p.vertices] for p in o.data.polygons]
    arvore = BVHTree.FromPolygons(vs, fs)
    total = 0
    for o in obs:
        if o.name.startswith("luz"):
            bpy.data.objects.remove(o); continue
        o.data = o.data.copy()
        letra = o.name.startswith("letreiro")
        kk = dict(k)
        if o.name.startswith("roda"):
            kk.update(some=False)
        if letra:
            kk.update(canto=0.0, corta=(), some=False, pregos=False)
        total += acabar(o, arvore, 0.0, l == "b", **kk)
    grava_cena("%s_%s" % (nome, l))
    print("FEITO", nome, l, total)


# ------------------------------------------------------------------ o que só o C tem
def extras():
    limpa()
    p = Peca()      # relógio de pressão na frente da máquina, virado para +x
    x, y, z = 1.0, 1.02, -0.5
    p.cl(0.15, 0.05, ACO, x - 0.02, y + 0.02, z, (0, 0, 90), n=18); p.cl(0.125, 0.06, CAL, x - 0.015, y + 0.02, z, (0, 0, 90), n=18)
    for i in range(7):
        a = math.radians(-120 + i * 40)
        p.cx((0.006, 0.03, 0.009), OXI if i > 4 else COURO, x + 0.017, y + 0.02 + math.cos(a) * 0.098, z + math.sin(a) * 0.098, (math.degrees(a), 0, 0))
    q = Peca()
    q.cx((0.008, 0.1, 0.014), OXI, 0, 0.035, 0); q.cl(0.018, 0.012, COURO, 0, 0, 0, (0, 0, 90), n=8)
    folhas = Peca()      # mato que sobe na cerca: talos e folhas
    for k in range(9):
        a = [R.uniform(-1.2, 1.2), 0.0]
        pts = [(a[0], 0, 0.09)]
        while pts[-1][1] < R.uniform(0.75, 1.35):
            a[0] += R.uniform(-0.17, 0.17); a[1] += R.uniform(0.09, 0.16)
            pts.append((a[0], a[1], 0.075 + R.uniform(-0.02, 0.03)))
        folhas.tubo(pts, 0.009, "5f7a3a", n=4)
        for i, c in enumerate(pts[1:]):
            for _ in range(5):
                t, g = R.uniform(0.07, 0.12), R.uniform(0, 360)
                m = Matrix.Translation((c[0] + R.uniform(-0.07, 0.07), c[1] + R.uniform(-0.06, 0.06), c[2] + R.uniform(-0.01, 0.06))) @ Matrix.Rotation(math.radians(g), 4, "Z") @ Matrix.Rotation(math.radians(R.uniform(-45, 45)), 4, "X")
                vs = [m @ Vector(v) for v in ((0, 0, 0), (t * 0.42, t * 0.5, 0.012), (0, t * 1.15, 0), (-t * 0.42, t * 0.5, 0.012))]
                folhas.face(vs, R.choice(("8fc255", "7ab04a", "a6d065", "6ca044")))
            if R.random() < 0.3:
                for g in range(0, 360, 72):
                    m = Matrix.Translation((c[0], c[1], c[2] + 0.07)) @ Matrix.Rotation(math.radians(g), 4, "Z")
                    folhas.face([m @ Vector(v) for v in ((0, 0, 0), (0.02, 0.028, 0.006), (0, 0.045, 0), (-0.02, 0.028, 0.006))], "d7a6ee")
    base.SAIDA = SAI
    grava("extras_c", {"relogio": p, "ponteiro": (q, (1.022, 1.04, -0.5)), "trepadeira": folhas})


if __name__ == "__main__":
    os.makedirs(SAI, exist_ok=True)
    F = lambda n: os.path.join(FONTE_, n + ".glb")
    J = lambda n: os.path.join(MODELOS, "lugar", n + ".glb")
    T = {"detalhe": detalhe, "extras": extras}
    for l in "ab":
        T["maquina_" + l] = lambda l=l: peca("maquina", F("maquina"), l, corta=(0.4,))
        T["linhas_" + l] = lambda l=l: peca("linhas", F("linhas"), l, canto=0.012)
        for v in ("cerca_1", "cerca_1_luz", "cerca_1_conserto"):
            T[v + "_" + l] = lambda l=l, v=v: peca(v, J(v), l, corta=(0.25,), canto=0.02, torto=2.2 if l == "b" else 0.0, pregos=l == "b", some=False)
    for q in (sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else T):
        R.seed(5)
        T[q]()
