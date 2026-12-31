# Pente fino 1: loja, ferramentas e mudança de lugar

Pedidos do Pedro em 31/12/2026, divididos entre a máquina do **Visual** e a máquina da **Regra**.

> **Mudou em 31/12/2026:** Visual e Regra agora são feitos na mesma máquina, direto na `etapa-2`. Onde este texto separa as duas ou proíbe mexer em arquivos do jogo, vale o [`CLAUDE.md`](../../CLAUDE.md).

## Como trabalhar neste lote

1. **Três modelos primeiro.** Em cada item visual, faça **3 modelos bem diferentes entre si e todos bons**, não três variações do mesmo. O Pedro escolhe um. Só o escolhido vai para o jogo.
2. **Mostre lado a lado.** Uma imagem por item, com A, B e C, em `producao/pente-fino-1/opcoes/` (por exemplo, `V1-loja.png`). Diga em uma frase a ideia de cada um e qual você recomenda.
3. **Branch própria** a partir da `etapa-2`: `pente-fino-visual`. A Regra só junta quando o Pedro pedir.
4. **Não mexa ainda** em `prototipo/telas.gd`, `jogo.gd`, `linhas.gd`, `etapa2.gd` e `fluxo.gd`: a Regra está mudando esses arquivos agora. Faça os modelos em cena própria ou em imagem, com os dados de exemplo daqui. A tela escolhida entra no jogo depois, com a Regra pronta.
5. Siga o estilo "Campo livre" (`prototipo/campo.gd`) e as cores e eixos de `producao/3d/README.md`.

## Resumo

| Item | O quê | Visual | Regra |
|---|---|---|---|
| V1 | Loja: separar construção, melhoria e ferramenta | 3 modelos da tela | dados, quantidade, lotes |
| V2 | Evolução das ferramentas: leite, potes e ovos | 3 modelos por família | capacidades e preços |
| V3 | Melhorias com imagem própria | 3 modelos de cada ícone | nada |
| V4 | Mão livre e painel lateral | 3 modelos | trocar, guardar e esconder o antigo |
| V5 | Mudar construção com canos e esteiras juntos | 3 modelos da prévia | linhas que acompanham e custo |

Ordem sugerida: V1, V2, V3, V4, V5.

## Itens

### [x] V1. A loja

> **Escolhido pelo Pedro em 31/12/2026: B, A prateleira.** Já está no jogo. Depois de jogar, o Pedro achou a tela embolada e escolheu, entre 3 modelos novos, **B, Uma prateleira por vez, com 5 máquinas por tela**. É a que está no jogo: ![](opcoes/V1b-venda.png)

![](prints/01-loja-construcao-e-melhoria-misturadas.png)
![](prints/02-loja-ferramentas-misturadas.png)

**Pedido**
- Construções e melhorias estão misturadas na mesma lista. Separar, para se entender de relance.
- Na aba Ferramentas, a ferramenta está misturada com a melhoria dela. Separar bem, e mostrar a evolução em sequência: balde, carrinho com latões, carrinho de 60 L.
- Construção não acaba mais em "Comprado". Depois de liberada, dá para comprar quantas quiser, e a tela mostra **quantas você já tem**.
- As construções são liberadas **por lotes**, como no jogo das Pirâmides. O lote seguinte aparece fechado, com o que falta para abrir.
- Embaixo de cada construção: **o que ela produz hoje** e **o que o próximo nível traz**.

**A tela precisa mostrar**

| Tipo | O que aparece |
|---|---|
| Construção | nome, foto, produção de uma unidade, quantas você tem, preço da próxima |
| Melhoria de construção | a máquina a que pertence, nível atual e próximo, ganho em número e em %, preço |
| Ferramenta | a família em sequência, qual está em uso, a próxima e o que ela muda, preço |
| Melhoria do jogador (mão, banquinho) | separada das ferramentas, com o efeito |
| Lote fechado | nome, o que vem nele, quanto falta |

Estados: dá para comprar, falta dinheiro (quanto), lote fechado, no nível máximo, comprado e guardado para construir.

**Dados de exemplo.** Os níveis do galinheiro já existem no jogo. Os outros números são só para desenhar, e a Regra ainda vai fechar.

| Construção | Você tem | Produz | Próxima custa |
|---|---|---|---|
| Galinheiro | 2 | 24 ovos por minuto | $ 1.800 |
| Curral | 1 | 7 de 10 vacas | $ 3.000 |
| Misturador | 3 | 45 potes por minuto | $ 13.500 |
| Lavoura de milho | 2 | 12 sacas por minuto | $ 18.000 |

| Melhoria | De | Para | Ganho | Preço |
|---|---|---|---|---|
| Galinheiro nível 2 | 12 ovos por minuto | 24 | +100% | $ 2.000 |
| Galinheiro nível 3 | 24 | 40 | +67% | $ 3.500 |
| Galinheiro nível 4 | 40 | 63 | +58% | $ 5.500 |
| Motor forte (misturador) | 45 potes por minuto | 75 | +67% | $ 12.000 |

| Lote | Abre com | O que traz |
|---|---|---|
| 1. Quintal | começo | panela, ferramentas |
| 2. Primeiras máquinas | 30 potes vendidos | ordenhadeira, galinheiro |
| 3. Venda automática | 120 | caminhonete, envasadora |
| 4. Fábrica sozinha | 250 | receptor, depósito |
| 5. Fábrica grande | 400 | curral, misturadores |
| 6. Milho | 1.200 | lavoura, silo, moinho, extratora |
| 7. Exportação | 4.000 | contêiner |

**Os 3 modelos** precisam ter organizações diferentes, não só cores. Por exemplo: (A) lista com seções Construir e Melhorar; (B) cartões em grade, com a máquina e os níveis dentro do mesmo cartão; (C) trilha dos lotes, em que se vê o caminho todo. Se tiver ideia melhor, troque.

Entregue de cada modelo: a tela de construções, a de ferramentas e um lote fechado, em 1920 x 1080. Letras do tamanho das de hoje ou menores: o Pedro já pediu menos poluição. Tem de funcionar com mouse e com teclado.

**Pronto quando:** alguém que nunca jogou aponta, em 3 segundos, o que é construção, o que é melhoria e o que é ferramenta.

### [x] V2. Evolução das ferramentas

> **Escolhido pelo Pedro em 31/12/2026: potes A (Marcenaria), ovos B (Bandeja) e a pipa de 60 L.** Como ligar: [LIGAR.md](LIGAR.md).

**Pedido:** a caixa de potes trava em 12 desde sempre. Criar uma evolução consistente, que ajude e possa virar estratégia de speedrun. A cesta de ovos também. No leite, a sequência já existe e serve de exemplo.

| Família | 1 | 2 | 3 | 4 |
|---|---|---|---|---|
| Leite | balde de 5 L | balde de 10 L | carrinho com latões, 30 L | carrinho de 60 L |
| Potes | caixa de 6 | caixa de 12 | caixa alta de 24 | carrinho de entrega de 48 |
| Ovos | cesta de 6 | cesta de 12 | cesta dupla de 24 | carrinho de ovos de 48 |

As capacidades novas (24 e 48) são proposta da Regra e podem mudar. A forma de cada nível pode ser outra, se ficar melhor.

- **Fazer:** 3 modelos da família de Potes e 3 da família de Ovos. Em cada um, os 4 níveis lado a lado. No Leite, o carrinho de 60 L precisa parecer diferente do de 30 L: hoje a foto é a mesma.
- **Cada nível se reconhece pela silhueta**, sem ler o nome, na mão e no ícone de 38 pixels.
- **Na mão, não pode tapar a mira nem o caminho.** Mostre também a vista em primeira pessoa, cheia e vazia.
- Os potes e os ovos continuam aparecendo dentro, um a um. Diga a posição de cada lugar.
- Depois da escolha: `.glb` em `modelos/fazenda/inicio/`, ícone cheio e vazio em `prototipo/icones/`.

### [x] V3. Melhorias com imagem própria

> **Escolhido pelo Pedro em 31/12/2026: B, Placa esmaltada.** Já aplicada nas 16 melhorias, em `prototipo/vitrine.gd`.

**Pedido:** "Mão firme" não pode ser representada por uma vaca, e sim por uma mão forte.

- **Mão firme:** 3 modelos de uma mão forte.
- **Mesmo problema em outras:** motor novo, cliente fixo, caminhonete reforçada e carroceria alta giram a mesma caminhonete na loja. Misturador nível 2 usa a panela grande. Ver `MODELO`, em `prototipo/vitrine.gd`.
- **Fazer:** 3 estilos para a melhoria, aplicados em mão firme, motor novo e cliente fixo. O escolhido vale para as outras. A ideia é bater o olho e saber que é melhoria, não construção.

### [x] V4. Mão livre e painel lateral

> **Escolhido pelo Pedro em 31/12/2026: A, Tela limpa.** A peça está pronta. Como ligar: [LIGAR.md](LIGAR.md).

**Pedido:** falta poder ficar com a mão livre, sem balde nem caixa. E a ferramenta que já evoluiu não precisa mais aparecer no painel: com o carrinho de leite, o balde some.

O painel passa a ter um lugar por família, sempre na evolução mais alta:

| 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|
| Mão livre | Leite | Potes | Ovos | Corda | Cano | Esteira | Martelo |

- **Fazer:** 3 modelos do conjunto: o que se vê na tela com a mão livre (nada, mãos aparecendo de leve ou outra ideia), o ícone dela e o painel com os 8 lugares.
- O painel continua discreto: ícone e número, com o nome sumindo sozinho.

### [x] V5. Mudar uma construção com as linhas junto

> **Escolhido pelo Pedro em 31/12/2026: A, A linha pronta.** A peça está pronta. Como ligar: [LIGAR.md](LIGAR.md).

**Pedido:** ao mudar uma construção de lugar, os canos e as esteiras se desligam. Eles devem acompanhar e se adaptar ao lugar novo, se houver dinheiro para esticar.

- **Fazer:** 3 modelos da prévia, enquanto a construção está na mão. Mostrar o caminho novo de cada linha e o custo total.
- Três situações: **cabe e tem dinheiro**; **cabe, mas falta dinheiro** (quanto falta); **uma das linhas não tem caminho** (qual, e por quê).
- A cor não pode ser o único sinal: use também forma, traço ou ícone.
- Encurtar devolve dinheiro. A prévia mostra isso também.

## A parte da Regra

Feita na outra máquina. Está aqui para o Visual saber o que vai existir.

- **R1.** Linhas acompanham a construção que muda de lugar. Paga só a diferença de metros e devolve quando encurta. Sem dinheiro ou sem caminho, a tela diz antes de soltar.
- **R2.** Mão livre, na tecla 1. O painel mostra só a evolução mais alta de cada família.
- **R3.** Potes e ovos com 4 níveis, com preços que façam da venda na mão uma estratégia possível.
- **R4.** Comprar quantas construções quiser. O preço sobe a cada unidade.
- **R5.** Construções liberadas por lotes, pelo total de potes vendidos. O dinheiro só paga.
- **R6.** Um catálogo único para a tela ler: tipo, lote, quantidade, nível, produção atual, produção do próximo nível e ganho.

**Base do R4 e do R5**, do estudo das Pirâmides (só princípios e números, nada copiado): lá, todo desbloqueio da loja vem dos tijolos colocados, e a moeda só paga. O preço de cada cópia sobe de 1,05 a 1,1 vez no básico e de 1,35 a 1,5 vez nas máquinas fortes. O que falhou lá foi o fim: nos últimos 32% da obra nada mais abre, e sobra dinheiro. O nosso último lote não pode chegar cedo demais.

## O que já está pronto e não precisa refazer

Curral, depósito, galinheiro, lavoura, misturador, moinho, prensa e silo já têm modelos até o nível 5 em `modelos/fazenda/fabrica/` (o galinheiro 1 fica em `inicio/`). Use-os nas telas.
