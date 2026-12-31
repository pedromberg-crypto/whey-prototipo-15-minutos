"""Separa as rodas dos caminhões da fazenda completa, para elas girarem e virarem. A forma e a cor não mudam.
Rodar de novo não estraga: quem já tem as rodas separadas fica como está.
Uso: blender -b --factory-startup -t 4 -P rodas_caminhao.py"""
import os
import bpy, bmesh
from mathutils import Matrix, Vector

PASTA = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../modelos/fazenda/pecas"))
RAIO = 0.45
EIXOS = {"f": 2.7, "m": -1.8, "t": -3.0}      # frente, meio e trás. Aqui a frente é +y
LADOS = {"e": -1.1, "d": 1.1}


def da_roda(f, centro):
    return all(abs(v.co.x - centro.x) < 0.22 and (v.co - centro).yz.length < RAIO + 0.02 for v in f.verts)


for i in range(1, 6):
    arq = os.path.join(PASTA, "caminhao_%d.glb" % i)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=arq)
    corpo = bpy.data.objects["corpo"]
    if "roda_fe" in bpy.data.objects:
        print("JA", i)
        continue
    antes, conta = len(corpo.data.polygons), []
    for e, y in EIXOS.items():
        for l, x in LADOS.items():
            c = Vector((x, y, RAIO))
            o = corpo.copy()
            o.data = corpo.data.copy()
            o.name = o.data.name = "roda_" + e + l
            bpy.context.scene.collection.objects.link(o)
            for alvo, fica in ((o, True), (corpo, False)):
                b = bmesh.new()
                b.from_mesh(alvo.data)
                bmesh.ops.delete(b, geom=[f for f in b.faces if da_roda(f, c) != fica], context="FACES")
                if fica:
                    conta.append(len(b.faces))
                    b.transform(Matrix.Translation(-c))
                b.to_mesh(alvo.data)
                b.free()
            o.matrix_world = corpo.matrix_world @ Matrix.Translation(c)
    for o in bpy.data.objects:
        if o.type == "MESH":
            o.data.color_attributes.active_color = o.data.color_attributes[0]
            o.data.color_attributes.render_color_index = 0
    assert len(set(conta)) == 1 and len(corpo.data.polygons) + sum(conta) == antes, (conta, antes)
    bpy.ops.export_scene.gltf(filepath=arq, export_format="GLB", export_yup=True, export_vertex_color="ACTIVE", export_animations=False,
                              export_cameras=False, export_lights=False, export_texcoords=False)
    print("FEITO", i, antes, conta)
