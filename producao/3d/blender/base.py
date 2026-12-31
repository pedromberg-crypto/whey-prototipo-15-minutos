"""Formas, cores e exportação dos modelos do começo do jogo.
Medidas em metros, no eixo do Godot: x = largura, y = altura, z = fundo. A frente é -z."""
import bpy, bmesh, math, os, random, sys
from mathutils import Matrix, Vector

AQUI = os.path.dirname(os.path.abspath(__file__))
FONTE = os.path.join(AQUI, "fonte", "bowlby-one-latin-400-normal.woff2")
SAIDA = os.path.normpath(os.path.join(AQUI, "../../../modelos/fazenda/inicio"))
JOGO = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))      # do eixo do Godot para o do Blender

MAD, MAD2, FERR, OXI = "8a5f3a", "5b3d26", "a4532f", "8c3527"
OURO, OURO2 = "d9a93a", "d8b45a"
ZINCO, CINZA, CINZA2, ACO, CLARO = "a3aaa5", "7d8580", "6b726e", "4c5a5c", "c3ccd0"
PRETO, COURO = "26201d", "2a1c17"
CAL, CAL2, CREME = "efe6d2", "f3ead6", "cdb98a"
TIJ, AZUL, AZUL2, VERDE, VAGUA = "a65b3f", "3f6c86", "36596e", "2f7f7a", "6f9c8f"
PALHA, PALHA2, LEITE = "a8792c", "c39a42", "fbf7ea"
FOSCO, METAL, LUZ = 0, 1, 2
rnd = random.Random(7)
rr = rnd.uniform


def cor_de(h, v=0.0):
    """Cor de tela, como o jogo lê. v = variação leve do claro."""
    k = 1 + (rr(-v, v) if v else 0)
    return (*(min(1.0, int(h[i:i + 2], 16) / 255 * k) for i in (0, 2, 4)), 1.0)


def _material(nome, rug, metal, luz=None):
    m = bpy.data.materials.new(nome)
    m.use_nodes = True
    m.use_backface_culling = False
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Roughness"].default_value = rug
    b.inputs["Metallic"].default_value = metal
    b.inputs["Base Color"].default_value = (1, 1, 1, 1)
    if luz:
        c = tuple(x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in cor_de(luz)[:3]) + (1.0,)
        b.inputs["Base Color"].default_value = b.inputs["Emission Color"].default_value = c
        b.inputs["Emission Strength"].default_value = 0.7
    return m


bpy.ops.wm.read_factory_settings(use_empty=True)
MATS = [_material("faz_fosco", 0.88, 0), _material("faz_metal", 0.38, 0.35), _material("faz_luz_ffe08a", 0.5, 0, "ffe08a")]


def onde(p, r=(0, 0, 0)):
    x, y, z = (Matrix.Rotation(math.radians(a), 4, e) for a, e in zip(r, "XYZ"))
    return Matrix.Translation(p) @ x @ y @ z


class Peca:
    """Uma parte do item. Tudo vira uma malha só, com a cor guardada nos vértices."""
    def __init__(s):
        s.b = bmesh.new()
        s.cor = s.b.loops.layers.float_color.new("cor")

    def _fim(s, verts, m, cor, mat, v=0.0):
        for a in verts:
            a.co = m @ a.co
        c = cor_de(cor, v)
        for f in {f for a in verts for f in a.link_faces}:
            f.material_index = mat
            for l in f.loops:
                l[s.cor] = c

    def cx(s, t, cor, x, y, z, r=(0, 0, 0), mat=FOSCO, v=0.0, q=0.0):
        """Caixa. q = canto quebrado."""
        k = bmesh.ops.create_cube(s.b, size=1)["verts"]
        for a in k:
            a.co = Vector((a.co.x * t[0], a.co.y * t[1], a.co.z * t[2]))
        if q:
            g = bmesh.ops.bevel(s.b, geom=list({e for a in k for e in a.link_edges}), offset=q, segments=1, affect="EDGES")
            k = list({a for f in g["faces"] for a in f.verts})
        s._fim(k, onde((x, y, z), r), cor, mat, v)

    def cl(s, rb, h, cor, x, y, z, r=(0, 0, 0), rt=None, n=10, mat=FOSCO, v=0.0):
        """Cilindro em pé, pelo meio. rt = raio de cima."""
        k = bmesh.ops.create_cone(s.b, cap_ends=True, segments=n, radius1=rb, radius2=rb if rt is None else rt, depth=h)["verts"]
        s._fim(k, onde((x, y, z), r) @ Matrix.Rotation(-math.pi / 2, 4, "X"), cor, mat, v)

    def bola(s, t, cor, x, y, z, r=(0, 0, 0), mat=FOSCO, sub=1, v=0.0):
        k = bmesh.ops.create_icosphere(s.b, subdivisions=sub, radius=1)["verts"]
        s._fim(k, onde((x, y, z), r) @ Matrix.Diagonal((*(t if isinstance(t, tuple) else (t, t, t)), 1)), cor, mat, v)

    def cano(s, a, b, raio, cor, mat=FOSCO, n=6, fim=None, v=0.0):
        a, b = Vector(a), Vector(b)
        d = b - a
        k = bmesh.ops.create_cone(s.b, cap_ends=True, segments=n, radius1=raio, radius2=raio if fim is None else fim, depth=d.length)["verts"]
        s._fim(k, Matrix.Translation((a + b) / 2) @ d.to_track_quat("Z", "Y").to_matrix().to_4x4(), cor, mat, v)

    def tubo(s, pts, raio, cor, mat=FOSCO, n=6, fecha=False, cor2=None):
        """Tubo dobrado sem emenda. cor2 alterna com cor, trecho a trecho."""
        pts = [Vector(p) for p in pts]
        N = len(pts)
        ants, aneis = None, []
        for i, p in enumerate(pts):
            d = (pts[(i + 1) % N] - pts[i - 1]) if fecha or 0 < i < N - 1 else (pts[1] - pts[0] if i == 0 else pts[-1] - pts[-2])
            d.normalize()
            if ants is None:
                ants = d.cross(Vector((0, 0, 1)) if abs(d.z) < 0.9 else Vector((1, 0, 0)))
            u = (ants - d * ants.dot(d)).normalized()
            ants, w = u, d.cross(u)
            aneis.append([s.b.verts.new(p + (u * math.cos(a) + w * math.sin(a)) * raio) for a in (k / n * math.tau for k in range(n))])
        for i in range(N if fecha else N - 1):
            a, b = aneis[i], aneis[(i + 1) % N]
            for k in range(n):
                s.face((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]), cor2 if cor2 and i % 2 else cor, mat)
        if not fecha:
            s.face(aneis[0], cor, mat); s.face(aneis[-1], cor, mat)

    def torno(s, perfil, x=0, y=0, z=0, r=(0, 0, 0), n=12, mat=FOSCO, e=1.0, fecha=False, sx=1.0, sz=1.0, onda=(), trama=None):
        """Peça de torno: (raio, altura, cor do trecho até o próximo). fecha = o último liga no primeiro, como um anel.
        sx e sz achatam. onda = anéis com gomos. trama = segunda cor, em xadrez."""
        m = onde((x, y, z), r)
        aneis = [[s.b.verts.new(m @ Vector((math.cos(a) * q[0] * g * e * sx, q[1] * e, math.sin(a) * q[0] * g * e * sz)))
                  for a, g in (((k + 0.5) / n * math.tau, 0.94 if i in onda and k % 2 else 1) for k in range(n))] for i, q in enumerate(perfil)]
        for i, (q, a, b) in enumerate(zip(perfil, aneis, aneis[1:] + (aneis[:1] if fecha else []))):
            for k in range(n):
                s.face((a[k], b[k], b[(k + 1) % n], a[(k + 1) % n]), trama if trama and (i + k) % 2 else q[2], mat)
        if not fecha:
            s.face(aneis[0], perfil[0][2], mat)
            s.face(aneis[-1], perfil[-1][2], mat)

    def casco(s, aneis, n=8, mat=FOSCO):
        """Corpo deitado no eixo z: lista de (z, altura do meio, meia largura, meia altura, cor até o próximo)."""
        vs = [[s.b.verts.new((math.cos(a) * rx, y + math.sin(a) * ry, z)) for a in ((k + 0.5) / n * math.tau for k in range(n))] for z, y, rx, ry, _ in aneis]
        for q, a, b in zip(aneis, vs, vs[1:]):
            for k in range(n):
                s.face((a[k], b[k], b[(k + 1) % n], a[(k + 1) % n]), cor_de(q[4], 0.05), mat)
        s.face(vs[0], aneis[0][4], mat); s.face(vs[-1], aneis[-1][4], mat)

    def prisma(s, pts, e, cor, x=0, y=0, z=0, r=(0, 0, 0), mat=FOSCO, v=0.0):
        """Desenho em x e y, com espessura e no eixo z."""
        m = onde((x, y, z), r)
        a, b = ([s.b.verts.new(m @ Vector((px, py, d))) for px, py in pts] for d in (e / 2, -e / 2))
        c = cor_de(cor, v)
        s.face(a, c, mat); s.face(b, c, mat)
        for i in range(len(pts)):
            j = (i + 1) % len(pts)
            s.face((a[i], a[j], b[j], b[i]), c, mat)

    def face(s, verts, cor, mat=FOSCO):
        f = s.b.faces.new([v if isinstance(v, bmesh.types.BMVert) else s.b.verts.new(v) for v in verts])
        f.material_index = mat
        c = cor if isinstance(cor, tuple) else cor_de(cor)
        for l in f.loops:
            l[s.cor] = c

    def letras(s, t, x, y, z, larg, torto=1.0, frente=OXI, sombra=OURO, vao=0.07, sobra=0.02, m0=Matrix()):
        """Letreiro pintado à mão, virado para +z: cada letra com a sua sombra. larg = largura da palavra.
        m0 leva o letreiro pronto para outro lado."""
        fonte = bpy.data.fonts.load(FONTE, check_existing=True)
        malhas = []
        for l in t:
            c = bpy.data.curves.new("l", "FONT")
            c.body, c.font, c.size, c.resolution_u = l, fonte, 1.0, 2
            o = bpy.data.objects.new("l", c)
            bpy.context.scene.collection.objects.link(o)
            bpy.context.view_layer.update()
            me = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get()))
            xs, ys = [v.co.x for v in me.vertices], [v.co.y for v in me.vertices]
            malhas.append((me, min(xs), max(xs), (min(ys) + max(ys)) / 2))
            bpy.data.objects.remove(o)
        k = larg / (sum(b - a for _, a, b, _ in malhas) + vao * (len(t) - 1))
        px = x - larg / 2
        for me, a, b, meio in malhas:
            w = (b - a) * k
            m = onde((px + w / 2, y + rr(-0.03, 0.03) * k * torto, z), (0, 0, rr(-3, 3) * torto)) @ Matrix.Scale(k, 4) @ Matrix.Translation((-(a + b) / 2, -meio, 0))
            for cor, d, dz in ((sombra, sobra * k * 1.6, 0.0), (frente, 0, 0.006))[0 if sombra else 1:]:
                vs = [s.b.verts.new(m0 @ Matrix.Translation((d, -d, dz)) @ m @ v.co) for v in me.vertices]
                for f in me.polygons:
                    s.face([vs[i] for i in f.vertices], cor)
            px += w + vao * k


def grava(nome, partes):
    """partes: {nome: Peca ou (Peca, origem)}. A malha de cada parte é feita em volta da origem dela."""
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o)
    total = 0
    for parte, p in partes.items():
        p, origem = p if isinstance(p, tuple) else (p, (0, 0, 0))
        if parte != "letreiro":
            bmesh.ops.recalc_face_normals(p.b, faces=p.b.faces)
        p.b.transform(JOGO)
        usados = sorted({f.material_index for f in p.b.faces})
        for f in p.b.faces:
            f.material_index = usados.index(f.material_index)
        me = bpy.data.meshes.new(parte)
        p.b.to_mesh(me)
        for i in usados:
            me.materials.append(MATS[i])
        me.color_attributes.active_color = me.color_attributes["cor"]
        me.color_attributes.render_color_index = 0
        me.calc_loop_triangles()
        total += len(me.loop_triangles)
        o = bpy.data.objects.new(parte, me)
        o.location = JOGO @ Vector(origem)
        bpy.context.scene.collection.objects.link(o)
        o.name = parte
        o.select_set(True)
    os.makedirs(SAIDA, exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(SAIDA, nome + ".glb"), export_format="GLB", use_selection=True, export_yup=True,
                              export_vertex_color="ACTIVE", export_animations=False, export_cameras=False, export_lights=False, export_texcoords=False)
    print("FEITO", nome, total)
