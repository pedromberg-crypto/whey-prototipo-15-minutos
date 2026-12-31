# Pedido, lote 7: depósito de ovos

Para a máquina que faz os modelos. São 5 peças: `deposito_ovos_1` a `deposito_ovos_5`, em `modelos/fazenda/fabrica/`.

## Comece por aqui

```
git switch modelos-3d && git pull
python producao/3d/conferir_fabrica.py deposito_ovos_1 deposito_ovos_2 deposito_ovos_3 deposito_ovos_4 deposito_ovos_5
```

O conferidor já conhece as 5 peças e avisa que faltam. Valem as regras de cor, material e eixo do [`README.md`](README.md) e as de encaixe do [`FABRICA.md`](FABRICA.md).

## Para que serve

É o reservatório dos ovos, como o `pecas/receptor` é o do leite. Os ovos chegam do galinheiro pela esteira, ficam guardados e saem por outra esteira até o misturador. O jogador precisa ver **de longe** se está cheio ou vazio.

**Não é o `organizador`:** aquele separa os ovos em cartelas, em cima de uma bancada, e não guarda. O depósito tem de parecer um lugar de guardar: alto, com prateleiras ou gavetas cheias de ovos à vista.

## Medidas e partes

- **Espaço:** 2 x 2 m. Origem no chão, no centro.
- **Esteira:** boca escura de entrada em +z e de saída em -z, as duas em x -0,5, na mesma altura do `organizador`. A função `boca` do `maq.py` já faz isso.
- **Triângulos:** até 4000 por peça. Ovo é pequeno e se repete: use poucas facetas.

| Parte | O que é |
|---|---|
| `corpo` | Tudo o que não muda, com as prateleiras vazias |
| `ovos_1` a `ovos_4` | Um quarto dos ovos cada, de baixo para cima. O jogo mostra um por vez conforme enche. Com os quatro escondidos, o depósito tem de parecer vazio |
| `lampada` | Sinal, no mesmo lugar das outras máquinas |
| `letreiro` | Placa com **OVOS**, no mesmo lado das outras máquinas |

Os ovos precisam aparecer por pelo menos dois lados: o do letreiro (+x) e o da saída (-z).

## Os 5 níveis

Cada nível guarda mais e parece mais moderno, no mesmo caminho do `receptor` e do `organizador`: mesmas cores e mesma base em cada nível.

| Peça | Altura, em m | Ideia |
|---|---|---|
| `deposito_ovos_1` | 3,08 | Estante de madeira com telhadinho e cestos de palha |
| `deposito_ovos_2` | 3,08 | Armário pintado, com tela de galinheiro na frente e gavetas inclinadas |
| `deposito_ovos_3` | 3,08 | Estante de aço com bandejas |
| `deposito_ovos_4` | 3,40 | Câmara fria com portas de vidro |
| `deposito_ovos_5` | 3,90 | Torre automática clara, com bandejas empilhadas e elevador fixo |

As alturas contam a lâmpada, que é o ponto mais alto nos três primeiros. As ideias podem mudar, se o resultado ficar melhor.

## Está pronto quando

1. O conferidor dá `ok` nas 5.
2. Cheio, meio cheio e vazio se distinguem a uns 15 m.
3. Ao lado do `receptor` e do `organizador` do mesmo nível, parece da mesma família, e ninguém confunde com o `organizador`.

**Se for fazer uma primeiro, faça o nível 1:** é o que entra antes no jogo. Faça commit e push no ramo `modelos-3d`, sem mexer em `prototipo/` nem em `scripts/`.
