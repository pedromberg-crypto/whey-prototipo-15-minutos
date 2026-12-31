#!/usr/bin/env python3
"""Confere os modelos da fábrica, dos lotes 3 a 7. Uso: python producao/3d/conferir_fabrica.py [nome ...]

Usa as mesmas regras do conferir.py e mais uma: a peça tem de caber no espaço dela no terreno ("cabe_m").
A lista fica em itens_fabrica.json. Sai com erro se faltar modelo ou se algum tiver problema.
"""
import json
import sys

from conferir import AQUI, RAIZ, conferir, ler

FOLGA_TERRENO = 0.12  # poste, letreiro e beiral podem passar isto de cada lado


def passa(item, g):
    """Quanto a peça sai do seu espaço no terreno, por eixo."""
    ruim = []
    for n in g["nodes"]:
        if n.get("name") in item.get("fora_da_medida", []):
            continue
        lugar = n.get("translation", [0, 0, 0])
        for q in g["meshes"][n["mesh"]]["primitives"]:
            pos = g["accessors"][q["attributes"]["POSITION"]]
            for nome, e, cabe in (("largura", 0, item["cabe_m"][0]), ("fundo", 2, item["cabe_m"][1])):
                fora = max(-pos["min"][e] - lugar[e], pos["max"][e] + lugar[e]) - cabe / 2
                if fora > FOLGA_TERRENO:
                    ruim.append("%s passa %.2f m do espaço na parte %s" % (nome, fora, n["name"]))
    return sorted(set(ruim))


def main():
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    pedido = json.loads((AQUI / "itens_fabrica.json").read_text(encoding="utf-8"))
    so, prontos, falhas = set(sys.argv[1:]), 0, 0
    for item in (i for i in pedido["itens"] if not so or i["nome"] in so):
        arquivo = RAIZ / pedido["pasta"] / (item["nome"] + ".glb")
        if arquivo.exists():
            g = ler(arquivo)
            ruim, total = conferir(item, g)
            ruim += passa(item, g)
        else:
            ruim, total = ["falta o modelo"], 0
        prontos += not ruim
        falhas += bool(ruim)
        print("  %s %s (%d triângulos)" % ("AJUSTE " if ruim else "ok     ", item["nome"], total))
        for r in ruim:
            print("            - " + r)
    print("\n%d prontos, %d para ajustar" % (prontos, falhas))
    sys.exit(1 if falhas else 0)


if __name__ == "__main__":
    main()
