"""Compara cada modelo com acabamento com o original dele, por raios vindos de fora. Acusa o que o olho deixa passar:
TAPA (enfeite novo na frente de letra, visor ou janela), TEXTO (placa tão gasta que a lasca cai na letra),
VEIO (terra da lavoura com cara de madeira),
FURO (sumiu uma face), COR (trocou a cor), FORMA (a superfície saiu do lugar), ESCURO (sombra forte onde o lugar é aberto).
Uso: blender -b --factory-startup -t 1 -P confere_acabamento.py -- fabrica/misturador_2 pecas/embaladora_5"""
import bpy, math, os, sys
from mathutils import Vector
from mathutils.bvhtree import BVHTree
AQUI = os.path.dirname(os.path.abspath(__file__))
MODELOS = os.path.normpath(os.path.join(AQUI, "../../../modelos/fazenda"))
NOVOS = ("relogio", "ponteiro", "luminaria")


def abre(caminho):
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o)
    bpy.ops.import_scene.gltf(filepath=caminho)
    bpy.context.view_layer.update()
    vs, fs, dados = [], [], []
    for o in bpy.data.objects:
        if o.type != "MESH" or o.name == "lampada":
            continue
        me, i = o.data, len(vs)
        cor = me.color_attributes[0] if me.color_attributes else None
        uv = me.uv_layers[1].data if len(me.uv_layers) > 1 else None
        vs += [o.matrix_world @ v.co for v in me.vertices]
        for p in me.polygons:
            fs.append([i + v for v in p.vertices])
            c = cor.data[p.loop_start if cor.domain == "CORNER" else p.vertices[0]].color if cor else (1, 1, 1)
            dados.append((o.name, tuple(c)[:3], sum(uv[l].uv.x for l in p.loop_indices) / len(p.loop_indices) if uv else 1, "luz" in me.materials[p.material_index].name,
                          int(uv[p.loop_start].uv.y + 0.04) if uv else 0, c[3] if len(c) > 3 else 1, me.materials[p.material_index].name))
    return BVHTree.FromPolygons(vs, fs), dados, vs


def raios(vs):
    a = Vector([min(v[i] for v in vs) for i in range(3)])
    z = Vector([max(v[i] for v in vs) for i in range(3)])
    m, r = (a + z) / 2, (z - a).length
    for k in range(18):      # de todos os lados e de cima, como o jogador vê
        g, alto = k * math.tau / 9, 0.25 if k < 9 else 0.95
        d = Vector((math.cos(g) * math.cos(alto), math.sin(g) * math.cos(alto), math.sin(alto)))
        q = d.to_track_quat("Z", "Y")
        for i in range(-24, 25):
            for j in range(-24, 25):
                yield m + d * r + q @ Vector((i * r / 48, j * r / 48, 0)), -d


def ceu(arvore, p, n):
    """Quanto do céu se vê daqui, sem depender da conta do acabamento."""
    q, livre = n.to_track_quat("Z", "Y"), 0
    for i in range(24):
        z = 1 - (i + 0.5) / 24
        r = math.sqrt(1 - z * z)
        livre += not arvore.ray_cast(p + n * 0.006, q @ Vector((math.cos(i * 2.4) * r, math.sin(i * 2.4) * r, z)), 0.7)[0]
    return livre / 24


def novo_faces(nome):
    """O meio e o lado de cada letra do modelo que está aberto."""
    return [(o.matrix_world @ p.center, (o.matrix_world.to_3x3() @ p.normal).normalized()) for o in bpy.data.objects if o.type == "MESH" and o.name.startswith("letreiro") for p in o.data.polygons]


def confere(nome):
    perto = None
    if nome.startswith("linhas/"):      # peça de linha: o que fica junto dela no jogo também tapa o céu
        sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
        import acabamento
        com, repete = acabamento.LOTE_3[nome[7:]]
        pv, pf = [], []
        for n in [nome[7:]] + com:
            abre(os.path.join(MODELOS, "linhas", n + ".glb"))
            for o in [o for o in bpy.data.objects if o.type == "MESH" and o.name != "brilho"]:
                for dy in (0, 1, -1) if repete else (0,):
                    k = len(pv)
                    pv += [o.matrix_world @ v.co + Vector((0, dy, 0)) for v in o.data.vertices]
                    pf += [[k + x for x in p.vertices] for p in o.data.polygons if "vidro" not in o.data.materials[p.material_index].name]
        perto = BVHTree.FromPolygons(pv, pf)
    velho, dv, vs = abre(os.path.join(MODELOS, nome + ".glb"))
    novo, dn, _ = abre(os.path.join(MODELOS, "acabamento", nome + ".glb"))
    erros, tapa, total = {}, {}, 0
    for o, d in raios(vs):
        h, g = velho.ray_cast(o, d), novo.ray_cast(o, d)
        if not h[0] or abs(h[1].dot(d)) < 0.35:
            continue
        a = dv[h[2]]
        if any(k in a[6] for k in ("correia", "liquido", "vidro")) or a[0] == "brilho":      # isto o jogo desenha
            continue
        if g[0] and dn[g[2]][0].startswith(NOVOS):      # enfeite não pode tapar letra, visor nem janela
            tapado = a[0].startswith(("letreiro", "nivel", "ovo")) or max(a[1]) < 0.2
            if tapado and abs(d.z) < 0.5:
                k = ("TAPA", dn[g[2]][0], a[0])
                e = tapa.setdefault(k, [0, Vector()])
                e[0] += 1; e[1] += h[0]
            continue
        total += 1
        erro = None
        if not g[0] or g[3] > h[3] + 0.06:
            erro = "FURO"
        elif abs(g[3] - h[3]) > 0.035:
            erro = "FORMA"
        else:
            b = dn[g[2]]
            if max(abs(x - y) for x, y in zip(a[1], b[1])) > 0.06 and not b[3]:
                erro = "COR"
            elif b[2] < 0.35:
                n = g[1] if g[1].dot(d) < 0 else -g[1]
                if ceu(perto or velho, h[0], n) > 0.6:
                    erro = "ESCURO"
            if not erro and "lavoura" in nome and b[4] == 1 and h[0].z < 0.32 and h[1].z > 0.6 and max(abs(h[0].x), abs(h[0].y)) < 2.2:
                erro = "VEIO"
        if erro:      # na beirada o canto arredondado muda mesmo: só vale erro no meio da face
            q = d.to_track_quat("Z", "Y")
            viz = [velho.ray_cast(o + q @ Vector((x, y, 0)), d) for x, y in ((0.035, 0), (-0.035, 0), (0, 0.035), (0, -0.035))]
            if not all(v[0] and dv[v[2]][1] == a[1] and v[1].dot(h[1]) > 0.75 and abs(v[3] - h[3]) < 0.12 for v in viz):
                continue
            k = (erro, a[0], tuple(round(x, 1) for x in a[1]))
            e = erros.setdefault(k, [0, Vector()])
            e[0] += 1; e[1] += h[0]
    for i, p in enumerate(novo_faces(nome)):      # a tábua atrás de cada letra não pode ser das que lascam
        for s in (1, -1):
            g = novo.ray_cast(p[0] + p[1] * s * 0.002, p[1] * s, 0.08)
            if g[0] and not dn[g[2]][0].startswith("letreiro") and dn[g[2]][4] == 0 and dn[g[2]][5] > 0.5:
                e = erros.setdefault(("TEXTO", "placa"), [0, Vector()])
                e[0] += 1000; e[1] += p[0] * 1000
    ruins = [(k, n, s / n) for k, (n, s) in erros.items() if n > max(25, total * 0.004)]
    ruins += [(k, n, s / n) for k, (n, s) in tapa.items() if n > 6]
    print("CONFERE", nome, "ok" if not ruins else "RUIM", total)
    for k, n, m in sorted(ruins, key=lambda x: -x[1]):
        print("   ", *k, "%.1f%%" % (100 * n / total), "perto de", tuple(round(x, 2) for x in m))


for x in sys.argv[sys.argv.index("--") + 1:]:
    confere(x)
