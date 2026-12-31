"""Teste de acabamento (Q5): pega uma peça pronta do jogo e devolve com cantos macios, sombra nos encaixes e material.
Serve para qualquer .glb do jogo. A forma e as cores não mudam.
O que vai em cada vértice: UV1 = onde a textura de detalhe cai, no sentido do comprimento da peça. UV2.x = sombra (1 = aberto).
UV2.y = tipo (0 pintado, 1 madeira, 2 metal) + 0,9 x o quanto é canto, onde o uso gasta.
Uso: blender -b --factory-startup -P acabamento.py -- [detalhe] [maquina_a maquina_b ...]"""
import colorsys, json, os, re, sys, math, random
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


def tipo(g, c, metal, luz=()):
    if luz and luz[g[0].material_index]:
        return 3
    if metal[g[0].material_index]:
        return 2
    h, s, v = colorsys.rgb_to_hsv(*g[0].loops[0][c][:3])
    if 0.42 < h < 0.62 and 0.02 < s < 0.19 and v > 0.4:      # cinza frio: aço
        return 2
    return 1 if 0.045 < h < 0.115 and 0.22 < s < 0.7 and v < 0.7 else 0      # marrom


def no_chao(g, menor=(0.3, 1.2)):
    """Terra, canteiro ou laje: larga, baixa e rente ao chão."""
    vs = [v.co for f in g for v in f.verts]
    t = sorted(max(v[i] for v in vs) - min(v[i] for v in vs) for i in (0, 1))
    alto, meio = max(v.z for v in vs) - min(v.z for v in vs), (max(v.z for v in vs) + min(v.z for v in vs)) / 2
    return alto < 0.34 and meio < 0.36 and t[0] > menor[0] and t[1] > menor[1]


def direcoes(n):
    l = []
    for i in range(n):
        z = 1 - (i + 0.5) / n
        a = i * 2.399963
        r = math.sqrt(1 - z * z)
        l.append(Vector((math.cos(a) * r, math.sin(a) * r, z)))
    return l


def acabar(ob, arvore, chao, artesanal, corta=(), canto=0.016, torto=0.0, pregos=False, some=True, gasto=1.0, fixo=None, liso=None, solo=False, fino=0.0035, texto=None, linha=False, cortes=(), aberto=False, pinta=(), tabuas=False):
    me = ob.data
    metal = ["metal" in m.name for m in me.materials]
    luz = [cor_de(m.name.split("faz_luz_")[1][:6]) if "faz_luz_" in m.name else None for m in me.materials]
    fixo = fixo or arvore      # o que esconde faces: só o que não se mexe
    b = bmesh.new()
    b.from_mesh(me)
    b.transform(ob.matrix_world)
    c = b.loops.layers.float_color.active or b.loops.layers.color.active
    cores = {}      # cada cor é um pedaço: faixa pintada e rótulo não se juntam com o que está do lado
    for f in b.faces:
        cores.setdefault((f.material_index, *(round(x, 2) for x in f.loops[0][c][:3])), []).append(f)
    for fs in cores.values():
        bmesh.ops.split(b, geom=fs)
    cores = {}
    for f in b.faces:
        cores.setdefault((f.material_index, *(round(x, 2) for x in f.loops[0][c][:3])), set()).update(f.verts)
    for vs in cores.values():
        bmesh.ops.remove_doubles(b, verts=[v for v in vs if v.is_valid], dist=0.0002)
    if some:
        bmesh.ops.dissolve_limit(b, angle_limit=0.01, verts=b.verts, edges=b.edges, delimit={"MATERIAL"})
    ds = direcoes(26)

    def abre(f, s):      # quanto se vê deste lado da face
        n = f.normal * s
        q = n.to_track_quat("Z", "Y")
        m, vs = f.calc_center_median(), f.verts[:]
        ps = [m] + ([m.lerp(v.co, 0.7) for v in vs[::max(1, len(vs) // 4)]] if f.calc_area() > (0.0004 if aberto else 0.02) else [])
        return sum(not arvore.ray_cast(p + n * 0.0015, q @ d, 6.0)[0] for p in ps for d in ds) / len(ps)
    # pedaço do avesso: o jogo desenhava os dois lados e não se notava, mas a luz e a sombra precisam do lado certo
    for g in ilhas(b):
        am = g[::max(1, len(g) // 14)]
        if sum(abre(f, -1) for f in am) > sum(abre(f, 1) for f in am) * 1.25 + 2:
            bmesh.ops.reverse_faces(b, faces=g)
    b.normal_update()
    if solo:      # piso grande vira quadros: medido só nas pontas, um poste em cada canto escurecia o piso inteiro
        for eixo in (0, 1):
            for i in range(-6, 7):
                fs = [f for f in b.faces if f.calc_area() > 0.5 and abs(f.normal.z) > 0.9]
                n = Vector((1, 0, 0) if eixo == 0 else (0, 1, 0))
                bmesh.ops.bisect_plane(b, geom=fs + list({e for f in fs for e in f.edges}) + list({v for f in fs for v in f.verts}), plane_co=n * (i * 0.9 + 0.13), plane_no=n)
        b.normal_update()
    # o que ninguém vê: fechado pelos dois lados
    if some:
        fora = []
        for f in b.faces:
            q = f.normal.to_track_quat("Z", "Y")
            p = f.calc_center_median()
            if p.z < 0.012 + chao and f.normal.z < -0.9:
                fora.append(f); continue
            pts = [p] + [p.lerp(v.co, k) for v in f.verts for k in (0.85, 0.2, 0.42, 0.64)]      # vários: um anel no meio e outro na ponta não escondem o cano
            if all(all(fixo.ray_cast(x + f.normal * s * 0.0012, q @ (d * s))[0] for d in ds) for s in (1, -1) for x in pts):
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
        if k < fino:
            continue
        for e in {e for f in g for e in f.edges}:
            if linha and all(abs(v.co.y) > 0.498 for v in e.verts):      # a ponta da peça encosta na vizinha: arredondada, abriria uma fenda a cada metro
                continue
            if len(e.link_faces) == 2 and e.calc_face_angle(0) > 0.7 and e.calc_length() > max(0.05, k * 3):
                baldes.setdefault(round(k, 3), set()).add(e)
    for k, es in baldes.items():
        es = [e for e in es if e.is_valid]
        r = bmesh.ops.bevel(b, geom=es, offset=k, segments=1, affect="EDGES", clamp_overlap=True, loop_slide=True)
        for f in r["faces"]:
            f[quina] = 1
    for y in cortes:      # a peça que o jogo entorta nas curvas precisa dos anéis
        bmesh.ops.bisect_plane(b, geom=list(b.verts) + list(b.edges) + list(b.faces), plane_co=(0, y, 0), plane_no=(0, 1, 0))
    for z in corta:
        bmesh.ops.bisect_plane(b, geom=list(b.verts) + list(b.edges) + list(b.faces), plane_co=(0, 0, z), plane_no=(0, 0, 1))
    b.normal_update()
    uv = b.loops.layers.uv.new("detalhe")
    u2 = b.loops.layers.uv.new("sombra")
    novos = []
    if tabuas:      # assoalho feito de uma peça só vira tábuas: cada tira de 0,2 m ganha o seu veio
        for g in ilhas(b):
            m, (d, u, w), t = medida(g)
            if t[1] < 0.5 or t[2] > 0.3 or tipo(g, c, metal, luz) != 1:
                continue
            for i in range(-15, 16):
                fs = [f for f in g if f.is_valid]
                r = bmesh.ops.bisect_plane(b, geom=fs + list({e for f in fs for e in f.edges}) + list({v for f in fs for v in f.verts}), plane_co=m + u * i * 0.2, plane_no=u)
                g = list({f for f in g if f.is_valid} | {f for f in r["geom"] if isinstance(f, bmesh.types.BMFace)})
        b.normal_update()
    atras = set()      # as faces atrás de cada letra
    if texto and len(texto[0]) == 2:
        b.faces.ensure_lookup_table()
        b.faces.index_update()
        aqui = BVHTree.FromBMesh(b)
        for p, n in texto:
            for s in (1, -1):
                h = aqui.ray_cast(p + n * s * 0.002, n * s, 0.08)
                if h[0]:
                    atras.add(h[2])
    for g in ilhas(b):
        m, (d, u, w), t = medida(g)
        if linha and (d.y < -0.5 or abs(d.y) <= 0.5 and d.z < -0.5):      # o detalhe anda sempre no sentido da linha, e o jogo o emenda de um metro para o outro
            d = -d
        k = tipo(g, c, metal, luz)
        mole = liso == "mole" and (k == 0 or k == 1 and 0.02 < t[0] < 0.16 and min(t) > 0.4 * t[0])      # pote e ovo dentro de caixa de madeira
        if (mole if liso == "mole" else liso is not None and k != 3 and not (liso == 0.0 and metal[g[0].material_index])):      # água, planta, ovo, ração: sem veio, sem lasca, sem ferrugem
            k = 4
        elif solo and k != 3 and no_chao(g, *([(0.2, 0.4)] if solo == "leira" else [])):
            k = 5
        usa = gasto
        for cor, novo, u_ in pinta:      # vidro, farol, pele e pano: a cor diz o que é
            if k != 3 and max(abs(x - y) for x, y in zip(cor, g[0].loops[0][c])) < 0.025:
                k, usa = novo, u_
        if atras:
            usa = min(usa, 0.3) if any(f.index in atras for f in g) else usa
        elif texto and len(texto[0]) == 3:      # a tábua atrás das letras mora no corpo: não lasca, senão a lasca parece acento
            a = [min(v.co[i] for f in g for v in f.verts) for i in range(3)]
            z = [max(v.co[i] for f in g for v in f.verts) for i in range(3)]
            if all(a[i] - 0.06 < texto[0][i] and z[i] + 0.06 > texto[1][i] for i in range(3)) and (z[2] - a[2]) < 0.75:
                usa = min(gasto, 0.3)
        so = (R.random(), R.random())
        if pregos and k == 1 and t[0] > 0.8:
            chata, larga = (w, u) if t[2] < t[1] else (u, w)
            e = min(t[1], t[2]) / 2
            for s in (1, -1):
                for lado in (1, -1):
                    for v in ((0.25, -0.25) if max(t[1], t[2]) > 0.11 else (0,)):
                        novos.append((m + d * s * (t[0] / 2 - 0.07) + larga * v * max(t[1], t[2]) + chata * lado * (e + 0.001), chata * lado))
        redondo = len(g) > 24
        larga = tabuas and k == 1 and t[1] >= 0.5 and t[2] <= 0.3
        for f in g:
            n = f.normal
            tira = math.floor((f.calc_center_median() - m).dot(u) / 0.2) if larga else 0
            for l in f.loops:
                p = l.vert.co - m
                x = p.dot(d) if not linha else l.vert.co.dot(d)
                if redondo:
                    y = math.atan2(p.dot(w), p.dot(u)) * 0.3
                else:
                    y = p.dot(u) if abs(n.dot(w)) >= abs(n.dot(u)) else p.dot(w)
                    if abs(n.dot(d)) > 0.8:
                        x, y = p.dot(u) * 0.25, p.dot(w)
                l[uv].uv = (x / 1.1 + tira * 0.61 + (0.0 if linha else so[0]), y / 0.62 + so[1] + tira * 0.37)
                l[u2].uv = (1.0, k + 0.9 * f[quina])
                l[c] = (*(luz[f.material_index] or l[c])[:3], (0.0 if liso in ("mole", None) else liso) if k == 4 else usa)
    for p, n in novos:
        q = n.to_track_quat("Z", "Y").to_matrix().to_4x4()
        k = bmesh.ops.create_cone(b, cap_ends=True, segments=6, radius1=0.013, radius2=0.008, depth=0.007)["verts"]
        for v in k:
            v.co = Matrix.Translation(p + n * 0.003) @ q @ v.co
        for f in {f for v in k for f in v.link_faces}:
            f.material_index = 0
            for l in f.loops:
                l[c] = (0.36, 0.35, 0.34, gasto); l[u2].uv = (1, 2.0); l[uv].uv = (p.x, p.z)
    # face virada para dentro no meio de um pedaço certo (tampa em cone): vira só ela, senão a sombra é medida por dentro
    b.normal_update()
    vira = [f for f in b.faces if f.calc_area() > 0.002 and abre(f, -1) > abre(f, 1) * 1.5 + 3]
    if vira:
        r = bmesh.ops.split(b, geom=vira)      # o split devolve faces novas: as antigas não valem mais
        bmesh.ops.reverse_faces(b, faces=[f for f in r["geom"] if isinstance(f, bmesh.types.BMFace)])
        b.normal_update()
    # sombra nos encaixes: quanto do céu cada canto vê, até 0,7 m
    b.normal_update()
    ds = direcoes(36)
    for v in b.verts:
        for f in v.link_faces:
            n = (f.normal * 0.6 + v.normal * 0.4).normalized()
            q = n.to_track_quat("Z", "Y")
            m = f.calc_center_median()      # um pouco para dentro da face: a ponta do cano fica escondida no anel e não vale pela peça toda
            longe = max((m - v.co).length, 0.001)
            medidas = []      # três distâncias da ponta: um poste ou um anel em cima dela não pode escurecer a face toda
            for passo in ((0.04,) if solo else ()) + ((0.11, 0.2, 0.32) if longe > 0.24 else (0.11,)):
                o = v.co.lerp(m, min(0.45 if passo < 0.12 else 0.8, passo / longe)) + n * 0.006
                if solo:      # ponto dentro de outra peça (o pé de um cano): bate no avesso dela e não vale
                    h = arvore.ray_cast(o, n, 0.7)
                    if h[0] and h[1].dot(n) > 0.3:
                        continue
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
                medidas.append(1 - s / peso)
            vivas = sorted(k for k in medidas if k > 0.12) or medidas or [0.6 if aberto else 0.0]      # sem medida nenhuma não é preto: é não saber
            for l in f.loops:
                if l.vert is v:
                    l[u2].uv = (vivas[-1 if linha or aberto else len(vivas) // 2], l[u2].uv.y)      # na linha vale o mais aberto: reta e curva têm de ter o mesmo tom
    for f in b.faces:      # face reta: a ponta que ficou escondida atrás de outra peça segue as que se veem
        v = [l[u2].uv.x for l in f.loops]
        if len(v) > (2 if solo else 3) and f.calc_area() > 0.03 and max(v) > 0.5:
            for l in f.loops:
                l[u2].uv.x = max(l[u2].uv.x, max(v) * 0.45)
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
        f.smooth = liso != 0.5      # folha é facetada: lisa, a soja virava bola
    for e in b.edges:
        e.smooth = not (len(e.link_faces) == 2 and e.calc_face_angle(0) > 0.95)
        if solo and e.smooth and len(e.link_faces) == 2 and e.calc_face_angle(0) > 0.12:      # chapa ondulada: a onda só se vê com a quina viva
            if abs(e.verts[0].co.z - e.verts[1].co.z) < 0.004 and all(abs(f.normal.z) < 0.75 for f in e.link_faces) and not any(f[quina] for f in e.link_faces):
                e.smooth = False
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


# ------------------------------------------------------------------ em lote: um modelo do jogo inteiro, com o acabamento do nível dele
pontos = {}      # de onde sai o vapor de cada uma
GASTO = [1.0, 0.8, 0.55, 0.22, 0.06]      # do nível 1, bem usado, ao 5, quase novo
VAPOR = {"misturador": 0.5, "prensa": 0.8, "refinadora": 1.0}


def objeto(p, nome, origem=(0, 0, 0)):
    """Uma Peca vira um objeto solto na cena."""
    bmesh.ops.recalc_face_normals(p.b, faces=p.b.faces)
    p.b.transform(JOGO)
    me = bpy.data.meshes.new(nome)
    p.b.to_mesh(me)
    for m in MATS:
        me.materials.append(m)
    o = bpy.data.objects.new(nome, me)
    o.location = JOGO @ Vector(origem)
    bpy.context.scene.collection.objects.link(o)
    return o


def lugar_na_parede(arvore, raio, alto, longe, alvo, faixa=None):
    """Um pedaço liso da parede do letreiro (+x), do tamanho pedido e livre. Medidas no eixo do Godot: devolve (x, y, z)."""
    bom = None
    vistos = [arvore.ray_cast(JOGO @ Vector((3, y * 0.1, z * 0.1)), Vector((-1, 0, 0)))[0] for y in range(2, 12) for z in range(-8, 9)] if alto[1] < 1.3 else [arvore.ray_cast(JOGO @ Vector((3, alto[0] + (alto[1] - alto[0]) * y / 9, z * 0.1)), Vector((-1, 0, 0)))[0] for y in range(10) for z in range(-14, 15) if not faixa or faixa[0] <= z * 0.1 <= faixa[1]]
    vistos = [round(v.x, 2) for v in vistos if v]
    parede = max(set(vistos), key=vistos.count)
    for iz in range(-36, 37):
        for iy in range(5, 60):
            z, y = iz * 0.05, iy * 0.05
            if not alto[0] <= y <= alto[1] or (faixa and not faixa[0] <= z <= faixa[1]) or any(math.hypot(z - a[1], y - a[0]) < a[2] + raio for a in longe):
                continue
            xs = []
            for a, b in [(0, 0)] + [(math.cos(k * 0.785) * r, math.sin(k * 0.785) * r) for k in range(8) for r in (raio, raio * 0.55)]:
                h = arvore.ray_cast(JOGO @ Vector((3, y + b, z + a)), Vector((-1, 0, 0)))
                xs.append(h[0].x if h[0] else -9)
            if max(xs) - min(xs) > 0.05 or abs(max(xs) - parede) > 0.03:
                continue
            nota = -abs(z - alvo) - abs(y - (alto[0] + alto[1]) / 2)
            if bom is None or nota > bom[0]:
                bom = (nota, max(xs), y, z)
    return bom and bom[1:]


# onde cada item leva relógio e luminária: alturas da parede e lugares. None: não leva
PADRAO = dict(relogio=[(0.95, 1.2), (0.3, 1.2)], z=-0.72, luz=(0.95, 1.2), onde={4: [0.1], 5: [0.6, -0.2]})
ENFEITE = {
    "receptor": dict(relogio="redondo", luz=None),      # no meio do tanque, entre os dois visores
    "deposito_ovos": dict(relogio=None, luz=None),      # a placa ocupa a parede toda; o 4 e o 5 já têm luz dentro
    "galinheiro": dict(relogio=None, luz=(1.75, 2.45), onde={4: [-1.35], 5: [-1.35]}, faixa=(-1.72, -1.0)),
    "tanque": dict(relogio=None, luz="placa"), "lavoura": dict(relogio=None, luz="placa"),
    "nada": dict(relogio=None, luz=None), "curral": dict(relogio=None, luz=None), "ordenhadeira": dict(relogio=None, luz=None), "plantas": dict(relogio=None, luz=None)}


def vivo(nome, nivel, arvore, caixa_letreiro, placa=None):
    """O que o acabamento vivo acrescenta em cada nível: relógio do 3 em diante, luminária no 4 e no 5."""
    novos, longe = [], [caixa_letreiro] if caixa_letreiro else []
    e = ENFEITE.get(nome, PADRAO)
    if nivel >= 3 and e["relogio"]:
        l, gira = None, 0.0
        if e["relogio"] == "redondo":
            gira = math.radians(45)
            d = JOGO @ Vector((math.cos(gira), 0, math.sin(gira)))
            h = [arvore.ray_cast(d * 3 + Vector((0, 0, y)), -d)[0] for y in (1.33, 1.45, 1.57)]
            r = [math.hypot(p.x, p.y) for p in h if p]
            if len(r) == 3 and max(r) - min(r) < 0.05:
                l = (max(r), 1.45, 0.0)
        for faixa in e["relogio"] if not gira else []:
            l = l or lugar_na_parede(arvore, 0.11, faixa, longe, e["z"])
        if not l:
            print("AVISO", nome, nivel, "sem lugar para o relógio")
        if l:
            x, y, z = l
            r = 0.12
            longe.append((y, z, r + 0.12))
            borda = OURO if nivel == 5 else ACO
            p = Peca()
            p.cl(r, 0.05, borda, x + 0.02, y, z, (0, 0, 90), n=20); p.cl(r * 0.84, 0.06, CAL, x + 0.025, y, z, (0, 0, 90), n=20)
            for i in range(7):
                a = math.radians(-120 + i * 40)
                p.cx((0.006, 0.028, 0.010), OXI if i > 4 else COURO, x + 0.057, y + math.cos(a) * r * 0.66, z + math.sin(a) * r * 0.66, (math.degrees(a), 0, 0))
            q = Peca()
            q.cx((0.008, r * 0.68, 0.015), OXI, 0, r * 0.24, 0); q.cl(0.018, 0.012, COURO, 0, 0, 0, (0, 0, 90), n=8)
            novos += [objeto(p, "relogio"), objeto(q, "ponteiro", (x + 0.064, y, z))]
            if gira:
                bpy.context.view_layer.update()
                for o in novos:
                    o.matrix_world = Matrix.Rotation(-gira, 4, "Z") @ o.matrix_world
    if e["luz"] == "placa" and nivel >= 4 and placa:      # placa em poste, sem parede: a luminária sai de um mastro em cima dela
        x, y, z = placa
        p = Peca()
        p.tubo([(x - 0.05, y - 0.12, z), (x - 0.05, y + 0.34, z), (x + 0.03, y + 0.42, z), (x + 0.16, y + 0.36, z)], 0.016, ACO, n=6)
        p.cl(0.12, 0.07, OXI if nivel == 4 else VERDE, x + 0.16, y + 0.32, z, rt=0.04, n=12)
        p.bola((0.065, 0.065, 0.065), CAL, x + 0.16, y + 0.27, z, mat=LUZ, sub=1)
        novos.append(objeto(p, "luminaria_1"))
    for _, alvo in enumerate(e["onde"].get(nivel, []) if isinstance(e["luz"], tuple) else []):
        l = lugar_na_parede(arvore, 0.07, e["luz"], longe, alvo, e.get("faixa"))
        if not l:
            print("AVISO", nome, nivel, "sem lugar para a luminária")
        if l:
            x, y, z = l
            longe.append((y, z, 0.42))
            p = Peca()      # luminária de celeiro: braço, prato e lâmpada
            p.cl(0.05, 0.02, ACO, x + 0.01, y, z, (0, 0, 90), n=10)
            p.tubo([(x, y, z), (x + 0.08, y + 0.05, z), (x + 0.15, y + 0.03, z)], 0.011, ACO, n=5)
            p.cl(0.085, 0.05, OXI if nivel == 4 else VERDE, x + 0.15, y, z, rt=0.03, n=12)
            p.bola((0.05, 0.05, 0.05), CAL, x + 0.15, y - 0.045, z, mat=LUZ, sub=1)
            novos.append(objeto(p, "luminaria_%d" % (_ + 1)))
    return novos


LISO = {"agua": 1.0, "peixe": 0.0, "ovo": 0.0, "ovos": 0.0, "racao": 0.0, "grao": 0.0, "nivel": 0.0}
luzes = {}       # as lâmpadas que o modelo já tinha
VIRA = Matrix.Rotation(math.radians(-90), 4, "Z")      # frente em -z passa para +x enquanto se trabalha


def lote(de, nivel, saida=None):
    """de: caminho em modelos/fazenda, sem o .glb."""
    limpa()
    R.seed(nivel * 31 + len(de))
    bpy.ops.import_scene.gltf(filepath=os.path.join(MODELOS, de + ".glb"))
    obs = [o for o in bpy.data.objects if o.type == "MESH"]
    bpy.context.view_layer.update()
    tipo_ = re.sub(r"_\d+$", "", de.split("/")[1])
    tipo_ = "plantas" if tipo_.startswith("plantas") else tipo_
    vira = tipo_ == "galinheiro" or (tipo_ == "curral" and nivel > 1)
    if vira:
        for o in obs:
            o.matrix_world = VIRA @ o.matrix_world
        bpy.context.view_layer.update()

    def arvore_de(l):
        vs, fs = [], []
        for o in l:
            i = len(vs)
            vs += [o.matrix_world @ v.co for v in o.data.vertices]
            fs += [[i + x for x in p.vertices] for p in o.data.polygons]
        return BVHTree.FromPolygons(vs, fs)
    corpo = [o for o in obs if o.name == "corpo"]
    parado = arvore_de(corpo)
    le = [o.matrix_world @ v.co for o in obs if o.name == "letreiro" for v in o.data.vertices]
    longe = None
    if le:
        ys, zs = [v.z for v in le], [-v.y for v in le]
        longe = ((min(ys) + max(ys)) / 2, (min(zs) + max(zs)) / 2, 0.16)
    placa = (max(v.x for v in le), max(ys) + 0.07, sum(zs) / len(zs)) if le else None
    novos = vivo("nada" if de in LOTE_4 else tipo_, nivel, arvore_de(corpo + [o for o in obs if o.name in ("letreiro", "lampada")]), longe, placa)
    bpy.context.view_layer.update()
    tudo = arvore_de(obs + novos)
    total = 0
    for o in obs + novos:
        o.data = o.data.copy()
        k = dict(corta=(0.4,)) if o.name == "corpo" else dict(some=False)
        if o.name == "letreiro" or o in novos:
            k.update(canto=0.0)
        parte = re.sub(r"_\d+$", "", o.name)
        if tipo_ == "plantas":
            k = dict(canto=0.0, some=False, liso=0.5)
        elif parte in LISO:
            k.update(canto=0.0, liso=LISO[parte])
        elif de not in [x[0] for x in LOTE_1]:
            k.update(texto=[[f(v[i] for v in le) for i in range(3)] for f in (min, max)] if le else None)
            k.update(solo="leira" if tipo_ == "lavoura" else True)      # as leiras são terra em pedaços curtos
            if tipo_ == "curral":      # muita grade fina: arredondar cada uma triplicava o peso
                k.update(fino=0.0135)
        if o not in novos:
            for g in lampadas(o):
                if all((g - x).length > 1.2 for x in luzes.setdefault(de, [])):
                    luzes[de].append(g)
        if tipo_ == "ordenhadeira":      # baixinha: a poeira do pé cobria a peça toda e o pneu ficava marrom
            k.update(gasto=GASTO[nivel - 1] * 0.45)
        onde, chao = tudo, 0.0
        if de in LOTE_4:
            q = LOTE_4[de]
            k = dict(k, **{x: y for x, y in q.items() if x not in ("nivel", "mao")})
            if q.get("mao"):      # anda na mão ou no lombo: o chão não faz sombra nela
                chao = -99.0
            if parte.startswith("roda"):      # a roda gira: sombra do chão e da lataria rodaria junto
                onde, chao = arvore_de([o]), -99.0
                k.update(solo=False)
            elif parte == "caixa":      # as caixas aparecem uma a uma, e papelão não tem veio
                onde = arvore_de(corpo + [o])
                k.update(liso=0.0)
            elif parte == "leite":
                k.update(canto=0.0, liso=0.0)
            elif o.name == "corpo" and any(x.name.startswith("caixa_") for x in obs):
                onde = parado
            k.update(texto=[(x.matrix_world @ p.center, (x.matrix_world.to_3x3() @ p.normal).normalized()) for x in obs if x.name == "letreiro" for p in x.data.polygons] or None)
            if o.name == "letreiro":
                k.update(canto=0.0, gasto=min(0.3, q["gasto"]))
        k.setdefault("gasto", GASTO[nivel - 1] if o.name != "letreiro" else GASTO[nivel - 1] * 0.6 if de in [x[0] for x in LOTE_1] else min(0.3, GASTO[nivel - 1]))
        total += acabar(o, onde, chao, True, fixo=parado, **k)
    vs = [o.matrix_world @ v.co for o in corpo for v in o.data.vertices]
    vs = [v for v in vs if not (v.x > 0.6 and v.y > 0.45)]
    topo = max(v.z for v in vs)
    alto = [v for v in vs if v.z > topo - 0.12]
    m = sum(alto, Vector()) / max(1, len(alto))
    vai = saida or de
    os.makedirs(os.path.dirname(os.path.join(SAI, vai)), exist_ok=True)
    if vira:
        for o in obs + novos:
            o.matrix_world = VIRA.inverted() @ o.matrix_world
        luzes[de] = [VIRA.inverted() @ x for x in luzes.get(de, [])]
        bpy.context.view_layer.update()
    grava_cena(vai)
    pontos[vai] = [round(m.x, 2), round(m.z, 2), round(-m.y, 2)] if nivel >= 3 and vai.split("/")[1].rsplit("_", 1)[0] in VAPOR else None
    if pontos[vai] and (topo < 1 or m.length < 1):      # sem isto o vapor saía do meio da máquina, calado
        raise SystemExit("ERRO: topo não achado em " + vai)
    print("LOTE", vai, total, [o.name for o in novos], "topo", [round(m.x, 2), round(m.z, 2), round(-m.y, 2)])


def lampadas(o):
    """O meio de cada lâmpada acesa deste objeto."""
    b = bmesh.new()
    b.from_mesh(o.data)
    b.transform(o.matrix_world)
    bmesh.ops.delete(b, geom=[f for f in b.faces if "ffe08a" not in o.data.materials[f.material_index].name], context="FACES")
    bmesh.ops.remove_doubles(b, verts=b.verts, dist=0.001)
    l = [sum((f.calc_center_median() for f in g), Vector()) / len(g) for g in ilhas(b)]
    b.free()
    return l


LOTE_1 = [(("fabrica/envasadora_1" if q == "embaladora" and n == 1 else ("pecas/" if q == "embaladora" else "fabrica/") + "%s_%d" % (q, n)), n)
          for q in ("misturador", "embaladora", "prensa", "refinadora", "moinho", "encaixotadora", "organizador") for n in range(1, 6)]


F_ = "fabrica/"
LOTE_2 = [(F_ + "curral_%d" % n, n) for n in range(1, 6)] + [("inicio/galinheiro", 1)] + [(F_ + "galinheiro_%d" % n, n) for n in range(2, 6)]
LOTE_2 += [(p % n, n) for p in ("pecas/receptor_%d", F_ + "deposito_ovos_%d", F_ + "silo_%d", F_ + "tanque_%d", F_ + "lavoura_%d") for n in range(1, 6)]
LOTE_2 += [("inicio/ordenhadeira", 1), (F_ + "ordenhadeira_2", 2)] + [(F_ + "plantas_" + g, 3) for g in ("milho", "soja", "amendoim")]


# ------------------------------------------------------------------ lote 4: começo do jogo, ferramentas, potes e caminhões
def _p(gasto, **k):      # peça pequena, que anda na mão
    return dict(dict(nivel=1, gasto=gasto, canto=0.007, fino=0.0016, mao=True, aberto=True), **k)


VIDRO, FAROL, FERRO = (0.87, 0.93, 0.94), (0.98, 0.96, 0.85), ((0.44, 0.36, 0.33), 0, 0.15)      # ferro preto não é madeira escura
LOTE_4 = {"pecas/caminhao_%d" % n: dict(nivel=n, gasto=GASTO[n - 1] * 0.85, aberto=True, tabuas=True, pinta=[(VIDRO, 2, 0.03), (FAROL, 3 if n > 3 else 0, 0.05), FERRO]) for n in range(1, 6)}      # o 4 e o 5 acendem o farol
LOTE_4 |= {"inicio/venda": dict(nivel=1, gasto=0.6), "inicio/cozinha": dict(nivel=1, gasto=0.7), "inicio/caminhonete": dict(nivel=1, gasto=0.8, tabuas=True, pinta=[(VIDRO, 2, 0.03), (FAROL, 0, 0.05), FERRO]), "inicio/cercado": dict(nivel=1, gasto=0.3)}
LOTE_4 |= {"inicio/" + n: _p(g) for n, g in dict(balde=0.6, cesta=0.5, corda=0.4, banquinho=0.8, caixote=0.7, estaca=0.8, martelo=0.6, martelo_so=0.6,
                                                panela_pequena=0.5, panela_grande=0.5, mexedor=0.5, carrinho=0.7, leite_60=0.35).items()}
LOTE_4 |= {"inicio/%s_%d" % (q, n): _p(0.55 - n * 0.1, liso="mole") for q in ("potes", "ovos") for n in range(1, 5)}
LOTE_4["inicio/panela_pequena"].update(pinta=[FERRO])
LOTE_4["inicio/martelo"].update(pinta=[(x, 4, 0.0) for x in ((0.89, 0.76, 0.65), (0.85, 0.71, 0.59), (0.5, 0.63, 0.69), (0.53, 0.68, 0.75))])      # mão e manga
LOTE_4 |= {"inicio/ovo_caipira": _p(0.0, liso=0.0, canto=0.0), "inicio/ovo_em_pe": _p(0.0, liso=0.0, canto=0.0)}
LOTE_4 |= {"mao/pote_" + n: _p(0.1, liso=0.0) for n in ("whey", "ovo", "nobre", "soja", "hiper", "oleo", "amendoim", "omega", "colageno")}
LOTE_4 |= {F_ + n: _p(0.3, liso=0.0) for n in ("caixa_4", "saca_milho", "saca_soja", "saca_amendoim")}
LOTE_4 |= {F_ + "caixa_peixe": _p(0.4, pinta=[(x, 4, 0.0) for x in ((0.94, 0.96, 0.96), (0.97, 0.98, 0.98), (0.91, 0.94, 0.95), (0.94, 0.95, 0.93), (0.73, 0.82, 0.84), (0.64, 0.74, 0.76), (0.77, 0.84, 0.8), (0.9, 0.76, 0.63), (0.91, 0.76, 0.71))]), F_ + "palete": dict(nivel=2, gasto=0.6, canto=0.01), F_ + "conteiner": dict(nivel=4, gasto=0.4)}


# ------------------------------------------------------------------ lote 3: as peças das linhas
# peça: [as que ficam junto dela no jogo, se ela se repete a cada metro]. Só para medir a sombra
LOTE_3 = {"esteira_reto": (["correia_meio", "esteira_pe"], True), "esteira_dobra": ([], True), "esteira_pe": (["esteira_reto", "correia_meio"], True),
          "esteira_motor": (["esteira_reto", "correia_meio", "esteira_pe"], True), "esteira_mesa": ([], False),
          "correia_comeco": (["esteira_reto", "esteira_pe"], False), "correia_fim": (["esteira_reto", "esteira_pe"], False), "correia_so": (["esteira_reto", "esteira_pe"], False),
          "cano_reto": ([], True), "cano_liso": ([], True), "cano_dobra": ([], True), "cano_pe": (["cano_liso"], True), "cano_flange": (["cano_liso"], False), "cano_juncao": ([], False),
          "ponta_cano": ([], False), "ponta_esteira": ([], False), "boca_cano_entrada": ([], False), "boca_cano_saida": ([], False),
          "boca_esteira_entrada": ([], False), "boca_esteira_saida": ([], False), "boca_mangueira": ([], False)}
ANDA = ("correia", "liquido", "vidro")      # estes o jogo desenha por conta própria


def linha(nome):
    limpa()
    abre_ = lambda n: (bpy.ops.import_scene.gltf(filepath=os.path.join(MODELOS, "linhas", n + ".glb")), [o for o in bpy.context.selected_objects if o.type == "MESH"])[1]
    com, repete = LOTE_3[nome]
    vs, fs, donas = [], [], 0
    obs = abre_(nome)
    for i, l in enumerate([obs] + [abre_(n) for n in com]):
        bpy.context.view_layer.update()
        for o in l:
            if o.name.startswith("brilho"):
                continue
            for dy in (0, 1, -1) if repete else (0,):
                k = len(vs)
                vs += [o.matrix_world @ v.co + Vector((0, dy, 0)) for v in o.data.vertices]
                q = [[k + x for x in p.vertices] for p in o.data.polygons if "vidro" not in o.data.materials[p.material_index].name]
                if i == 0 and dy == 0:
                    meus_v, meus_f = (meus_v, meus_f) if donas else ([], [])
                    m = len(meus_v)
                    meus_v += vs[k:]
                    meus_f += [[m + x - k for x in f] for f in q]
                    donas = 1
                fs += q
        if i:
            for o in l:
                bpy.data.objects.remove(o)
    arvore, sozinha = BVHTree.FromPolygons(vs, fs), BVHTree.FromPolygons(meus_v, meus_f)
    total = 0
    for o in obs:
        if o.name.startswith("brilho"):
            continue
        o.data = o.data.copy()
        b = bmesh.new()
        b.from_mesh(o.data)
        bmesh.ops.delete(b, geom=[f for f in b.faces if any(a in o.data.materials[f.material_index].name for a in ANDA)], context="FACES")
        b.to_mesh(o.data)
        b.free()
        total += acabar(o, arvore, 0.0, True, gasto=0.18 if nome.startswith("cano") else 0.45, fixo=sozinha, linha=True, canto=0.012, fino=0.004, some=o.name == "corpo",
                        cortes=[i / 10 - 0.5 for i in range(1, 10)] if nome.endswith("_dobra") else (-0.45, -0.36, -0.24, 0.24, 0.36, 0.45) if nome in ("cano_reto", "cano_liso") else ())      # sem anel perto da ponta, a sombra do encaixe escurece o tubo inteiro
    grava_cena("linhas/" + nome)
    print("LINHA", "linhas/" + nome, total)


def roda(numero, l, i, de=8):
    """Uma parte do lote. de: em quantos processos ele foi dividido."""
    for x in l[i::de]:
        lote(*x)
    json.dump({k: [[round(p.x, 2), round(p.z, 2), round(-p.y, 2)] for p in v] for k, v in luzes.items() if v}, open(os.path.join(SAI, "luz_%d_%d.json" % (numero, i)), "w"))


if __name__ == "__main__":
    os.makedirs(SAI, exist_ok=True)
    F = lambda n: os.path.join(FONTE_, n + ".glb")
    J = lambda n: os.path.join(MODELOS, "lugar", n + ".glb")
    T = {"detalhe": detalhe, "extras": extras}
    for i in range(7):
        T["lote1_%d" % i] = lambda i=i: [lote(*x) for x in LOTE_1[i * 5:i * 5 + 5]] and json.dump(pontos, open(os.path.join(SAI, "vapor_%d.json" % i), "w"))
    for i in range(8):
        T["lote2_%d" % i] = lambda i=i: roda(2, LOTE_2, i)
    for i in range(6):
        T["lote4_%d" % i] = lambda i=i: roda(4, [(n, q["nivel"]) for n, q in LOTE_4.items()], i, 6)
        T["lote3_%d" % i] = lambda i=i: [linha(n) for n in list(LOTE_3)[i::6]]
    for l in "ab":
        T["maquina_" + l] = lambda l=l: peca("maquina", F("maquina"), l, corta=(0.4,))
        T["linhas_" + l] = lambda l=l: peca("linhas", F("linhas"), l, canto=0.012)
        for v in ("cerca_1", "cerca_1_luz", "cerca_1_conserto"):
            T[v + "_" + l] = lambda l=l, v=v: peca(v, J(v), l, corta=(0.25,), canto=0.02, torto=2.2 if l == "b" else 0.0, pregos=l == "b", some=False)
    for q in (sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else T):
        R.seed(5)
        T[q]()
