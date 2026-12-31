# Pedido de modelos 3D

Para a máquina que faz os modelos. Tudo o que você precisa está aqui e em [`itens.json`](itens.json), que traz a descrição completa, as origens e a referência de cada item.

O protótipo usa formas simples, montadas no código (`prototipo/formas.gd`). Queremos trocar por modelos com a mesma cara dos que já existem em `modelos/fazenda/`.

> **Entregues:** lotes 1 a 7. O último foi o [depósito de ovos](PEDIDO-DEPOSITO-DE-OVOS.md). Nenhum pedido aberto.

## Comece por aqui

```
git switch main && git pull
git switch -c modelos-3d
python producao/3d/conferir.py
```

O último comando mostra o que falta. Repita depois de cada item: ele confere medida, partes, cor e triângulos.

1. Abra dois ou três modelos parecidos em `modelos/fazenda/` e veja a foto do item em `fotos/`.
2. Faça o item, exporte para `modelos/fazenda/inicio/NOME.glb` e rode o conferidor.
3. Olhe o resultado ao lado de um modelo antigo. Se parecer de outro jogo, refaça.
4. Faça commit e push a cada 2 ou 3 itens, no ramo `modelos-3d`. Assim dá para ir testando daqui.

## O que fazer, nesta ordem

### Lote 1: trocar as formas simples

Já estão no jogo. **As medidas são fechadas**, porque a colisão e o lugar das mãos dependem delas.

| Item | Largura × altura × fundo, em m | Triângulos, no máximo | Partes | O que é |
|---|---|---|---|---|
| `balde` | 0,38 × 0,50 × 0,38 | 700 | `corpo`, `leite` | Balde de lata do começo |
| `carrinho` | 0,78 × 1,00 × 2,00 | 1800 | `corpo`, `roda`, `tampa_0`, `tampa_1`, `tampa_2` | Carrinho de mão com 3 latões de leite |
| `caixote` | 0,74 × 0,17 × 0,50 | 400 | `corpo` | Caixote aberto que leva 6 potes, em 2 fileiras de 3 |
| `venda` | 5,20 × 3,95 × 3,60 | 4500 | `corpo`, `letreiro` | Venda de beira de estrada |
| `cozinha` | 3,40 × 3,00 × 2,30 | 3500 | `corpo`, `fogo`, `letreiro` | Fogão a lenha coberto, na varanda |
| `panela_pequena` | 0,68 × 0,26 × 0,46 | 500 | `corpo`, `leite`, `colher` | Panela de ferro, sem tampa, com 2 alças |
| `panela_grande` | 0,94 × 0,42 × 0,72 | 600 | `corpo`, `leite`, `colher` | Panelão de alumínio |
| `ordenhadeira` | 0,95 × 0,80 × 0,75 | 2200 | `corpo`, `roda`, `mangueira` | A primeira máquina do jogo |
| `banquinho` | 0,50 × 0,39 × 0,50 | 250 | `corpo` | Banquinho de ordenha, com 3 pés |
| `estaca` | 0,24 × 1,05 × 0,24 | 250 | `corpo` | Estaca fincada, um pouco torta, com o nó da corda em y 0,7 |
| `corda` | 0,30 × 0,30 × 0,12 | 600 | `corpo` | Corda enrolada na mão |

### Lote 2: próxima etapa do jogo

Ainda é proposta: só comece depois do lote 1. As medidas podem mudar um pouco.

| Item | Largura × altura × fundo, em m | Triângulos, no máximo | Partes | O que é |
|---|---|---|---|---|
| `galinheiro` | 4,00 × 2,80 × 3,50 | 3000 | `corpo`, `ovo_1` a `ovo_6` | Galinheiro pequeno, de usar |
| `galinha` | 0,28 × 0,42 × 0,45 | 700 | `corpo`, `cabeca`, `pe_e`, `pe_d` | Galinha caipira |
| `cesta` | 0,50 × 0,42 × 0,38 | 900 | `corpo`, `ovo_1` a `ovo_6` | Cesta de palha com alça, para levar os ovos na mão |
| `pote_ovo` | 0,35 × 0,42 × 0,33 | 350 | `corpo` | O pote de whey com ovo, que vale mais |
| `mexedor` | 1,10 × 1,10 × 0,80 | 1500 | `corpo`, `roda`, `pa` | Motor com braço que mexe a panela grande sozinho |
| `caminhonete` | 1,95 × 2,00 × 4,60 | 3500 | `corpo`, `roda_fe`, `roda_fd`, `roda_te`, `roda_td`, `letreiro` | O primeiro caminhão |

### Não precisa fazer

- **Vaca e segunda vaca:** o modelo atual já tem 5 raças, por cor.
- **Vendedor:** usa os personagens que já existem.
- **Pote comum:** é o `mao/pote`.
- **Capim do pasto:** usa o pacote de natureza que já está em `modelos/quaternius/`.

## O padrão dos modelos atuais

Medido nos arquivos de `modelos/fazenda/`:

- **Um `.glb` por item**, em metros. Nome em minúsculas, sem acento.
- **Sem textura e sem imagem.** A cor fica nos vértices (`COLOR_0`), com faces lisas e poucas facetas. Grave o valor da cor de tela, sem converter para linear: `#8c3527` vira 0,549, 0,208, 0,153.
- **Materiais, só estes nomes:** `faz_fosco` (rugosidade 0,88, metal 0), `faz_metal` (rugosidade 0,38, metal 0,35) e `faz_luz_ffe08a` para o que brilha. O jogo junta todos pelo nome: copie de um `.glb` existente.
- **O que se mexe é uma parte separada**, com o nome da tabela e a origem no eixo do movimento. O resto fica em `corpo`.
- **Origem no chão, no centro do item**, salvo quando o `itens.json` diz outra coisa. Aplique rotação e escala antes de exportar. O `caminhao_1` é exceção antiga, vem girado: não copie isso dele.
- **A frente é -Z no Godot** (+Y no Blender). `venda` e `cozinha` são exceção: a frente é +Z, como já está no código.
- **Sem animação e sem esqueleto.** Quem mexe é o código.

### Cores

Use primeiro estas, que são as mais comuns nos modelos atuais. Variações leves são bem-vindas: os modelos atuais também têm.

| Uso | Cores |
|---|---|
| Madeira | `#8a5f3a` `#5b3d26` `#a4532f` |
| Vermelho da fazenda | `#8c3527` |
| Amarelo de detalhe | `#d9a93a` `#d8b45a` |
| Metal | `#a3aaa5` `#7d8580` `#6b726e` `#4c5a5c` `#c3ccd0` |
| Escuro | `#26201d` `#2a1c17` |
| Creme e parede | `#efe6d2` `#f3ead6` `#cdb98a` |
| Tijolo | `#a65b3f` |
| Azul e verde | `#3f6c86` `#36596e` `#2f7f7a` `#6f9c8f` |
| Palha | `#a8792c` `#c39a42` |

## Como entregar

- O `.glb` em `modelos/fazenda/inicio/`. Se tiver o Godot, abra o projeto uma vez e mande também o `.glb.import` que ele cria.
- O script do Blender, se usar, em `producao/3d/blender/`. Assim dá para ajustar depois.
- Só modelos feitos para este jogo ou com licença CC0. Se usar algo de fora, anote o autor em `modelos/LEIA-ME.md`.
- **Não mexa em `prototipo/` nem em `scripts/`.** A troca no código é feita na outra máquina, para não dar conflito.
