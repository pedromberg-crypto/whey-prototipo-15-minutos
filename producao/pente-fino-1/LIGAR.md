# Como ligar no jogo o que o Pedro escolheu

**Tudo ligado em 31/12/2026**, na partida normal e na fazenda completa. Este arquivo fica como guia de como cada parte funciona.

| Item | Onde está | Partida normal | Fazenda completa |
|---|---|---|---|
| V1, loja | `prototipo/loja.gd` | Compras, preços e ordem de sempre | Os 16 tipos, sem limite e sem preço |
| V2, ferramentas | `FAMILIAS` em `jogo.gd` | 4 níveis. Preços novos aprovados pelo Pedro em 31/12/2026 | 4 níveis, sem preço |
| V3, melhorias | `vitrine.gd` | Sim | Sim |
| V4, mão livre | `painel_mao.gd`, `mira.gd` | Teclas 1 a 8 | Teclas 1 a 8 |
| V5, mudar | `previa_mudar.gd` e `linhas.gd` | Paga ou recebe só a diferença | Sem custo |

A conta do V5 anda aos poucos, `CONTA_US` de cada imagem, para o jogo não travar: `comecar`, `avancar` e, ao soltar, `aplicar`. O teste é `.\TESTAR.bat -So loja`.

## Ferramentas (V2)

Modelos em `modelos/fazenda/inicio/`: `potes_1` a `potes_4` (6, 12, 24, 48), `ovos_1` a `ovos_4` (6, 12, 24, 48) e `leite_60`.
Ícones em `prototipo/icones/`, com o mesmo nome. O vazio termina em `_vazio`. O `leite_60` só tem o cheio.

`modelos/fazenda/inicio/lugares_mao.json` traz, para cada modelo:

| Campo | O que é |
|---|---|
| `onde` | posição na mão. Não tapa a mira |
| `preso` | `camera` para o que se leva na mão, `chao` para o que tem roda (filho do jogador, como o carrinho de hoje) |
| `lugares` | posição de cada pote ou ovo, na ordem em que aparecem |
| `escala` | tamanho do pote (`Formas.pote`) ou do ovo dentro dele |

Os ovos são `inicio/ovo_em_pe` (claro) e `inicio/ovo_caipira`. No `leite_60`, a parte `roda` gira no eixo x e as tampas são `tampa_0` a `tampa_2`, uma para cada 20 L.

## Mão livre e painel (V4)

`prototipo/painel_mao.gd` (`PainelMao`) substitui a lista e a foto grande do canto direito:

```gdscript
var painel := PainelMao.new()          # no lugar de _montar_mao
painel.mostrar_nomes()                 # ao trocar de ferramenta
painel.atualizar(lugares, na_mao)      # pode chamar todo quadro: só redesenha quando muda
```

`lugares` leva só as famílias que o jogador já tem, na ordem das teclas:
`{"tecla": 2, "id": "leite", "nome": "Pipa de 60 L", "icone": "leite_60", "carga": "24 de 60 L"}`.
A mão livre é `{"tecla": 1, "id": "mao_livre", "nome": "Mão livre", "icone": "mao_livre"}`: com ela na mão, a foto grande some.

Na mira, `_mira.mao = true` quando a mão está livre e o alvo se usa com a mão. A mãozinha aparece e some sozinha.

## Mudar uma construção com as linhas junto (V5)

`prototipo/previa_mudar.gd` (`PreviaMudar`) desenha as linhas, as etiquetas e a conta. `linhas.gd` calcula o caminho e o preço.
Os sinais estão em `prototipo/sinal_mudar.gd`.

```gdscript
var previa := PreviaMudar.new()                    # filha da tela, ocupando a tela toda
previa.mostrar(mundo, linhas, dinheiro)            # todo quadro, com a construção na mão
if PreviaMudar.pode(linhas, dinheiro): ...         # só então o E solta
previa.esconder()                                  # ao soltar ou desistir
```

Cada item de `linhas`:
`{"nome": "Ovos", "tipo": "esteira", "pontos": pontos, "metros": 3.0, "preco": 120.0, "motivo": ""}`.

- `pontos` é `Array[Vector3]` no mundo, como em `Linha3D.criar`.
- `metros` e `preco` são a diferença para a linha de hoje. Negativo quer dizer que encurtou e devolve.
- `motivo` vazio quer dizer que passa. Sem caminho, traz o porquê ("O palete está no caminho"), e `pontos` vai só até onde a linha chega.

Esconda os modelos das linhas antigas enquanto a prévia aparece, e devolva se o jogador desistir.
Prenda a posição à grade antes de calcular.
