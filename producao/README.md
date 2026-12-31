# Produção: do protótipo para o jogo

Para quem programa o [whey-to-a-million](https://github.com/NatanaelHLacerda/whey-to-a-million). Diz o que mudou no protótipo, por que mudou e como levar para o jogo.

## Atualizar o jogo, em 3 comandos

O protótipo já mora dentro do jogo desde a versão 0.34.0, na pasta `prototipo/`, com adaptações feitas lá. **Não copie a pasta por cima**: isso apagaria as adaptações. O script junta os dois lados e explica cada passo na tela.

Com os dois repositórios baixados e atualizados (`git pull` em cada um), na pasta do protótipo:

```
python producao/levar_para_o_jogo.py ../whey-to-a-million
python producao/levar_para_o_jogo.py ../whey-to-a-million --aplicar --godot CAMINHO_DO_GODOT
cd ../whey-to-a-million && git diff
```

1. O primeiro é um ensaio: mostra o que mudaria e não grava nada.
2. O segundo cria o ramo `prototipo-<commit>` no jogo, grava e testa.
3. O terceiro mostra tudo para você ler antes do commit.

O script nunca faz commit, nunca envia e nunca muda a versão do jogo. Ele anota em `prototipo/ORIGEM.txt`, dentro do jogo, qual commit entrou. Na próxima vez, parte dali.

### Se der conflito

O jogo e o protótipo mudaram a mesma linha. O arquivo fica com três partes: `JOGO` (o que você tinha), `ANTES` (a base) e `PROTOTIPO NOVO` (o que chegou). Guarde a intenção dos dois lados, apague as marcas e teste.

### O que é do jogo e precisa continuar

| Adaptação | Por quê |
|---|---|
| `Partida.hora_do_teste` no lugar de trocar `Rede.relogio` | O relógio do jogo é o do servidor |
| `sair()` com `Rede.fechar_prototipo()` | Volta para a fazenda, em vez de fechar o jogo |
| `_vigiar()` só em versão de desenvolvimento | Não grava um arquivo a cada 2 segundos no jogo pronto |
| Os `.uid` do jogo | Cada script tem o seu número no projeto |

O script confere as principais. Se criar uma adaptação nova no jogo, ponha na lista `ADAPTACOES` dele.

## O que mudou depois da 0.34.0

| Mudança | Como funciona | Onde |
|---|---|---|
| Comandos no rodapé | Mudam com o que está na frente e na mão | `telas.gd`: `_comandos()`, `_atualizar_rodape()` |
| Correr | Shift: de 5 para 9 m/s. Com carga, 84% da velocidade | `jogo.gd`: `velocidade()` |
| Ordenha por ritmo | Cada clique alternado rende. Rápido, até 50% a mais. Repetir o botão rende 35% | `jogo.gd`: `_clique()`, `_ordenhar()` |
| Colher por ritmo | O mesmo clique mexe a panela. Segurar não mexe mais | `jogo.gd`: `_colherada()`, `mexer()` |
| Ferramentas | 1 balde, 2 caixa de whey, 3 carrinho, 4 corda. A roda do mouse também troca | `jogo.gd`: `FERRAMENTAS`, `pegar()` |
| Cargas separadas | Cada ferramenta guarda a sua. O pote pronto espera no balcão. A venda compra só o que está na mão | `jogo.gd`: `cargas`, `potes`, `potes_balcao` |
| Canos, esteiras e encaixes | A linha segue qualquer caminho e para quando não há o que levar. Cada entrada e saída de máquina tem o seu encaixe: amarelo sai, azul entra. Máquina nova com linha ganha a sua posição em `_boca()` | `prototipo/linha_3d.gd`, `linhas.gd`; `modelos/fazenda/linhas`, feitos em `producao/3d/blender/linhas.py` |
| Gramado | O chão é grama florida. Em volta de cada construção ficam terra e grama pisada, no tamanho dela. Para uma peça nova abrir a terra, ponha ela na lista de `construido()`. Longe da câmera as plantas vão rareando, para pesar menos: `CHEIO` e `RALA` dizem quanto | `scripts/gramado.gd`, `chao.gdshader`, `planta.gdshader`; `etapa2.gd`: `construido()` |
| Mini mapa | Redondo, gira com o jogador, e o N corre pela borda. Mostra vaca, venda, cozinha, praça e o destino da seta amarela | `scripts/mini_mapa.gd`, `telas.gd`: `_montar_mapa()` |
| Casa por dentro | E, de frente para a porta. Quarto, sala e cozinha, uma versão por patente. A parede do norte passou para a paisagem | `scripts/interior.gd`, `scripts/paisagem.gd`: `passar_porta()` |
| Pracinha | No meio da fazenda, uma por patente; aqui, sempre a primeira. O que fica embaixo da vaca some até ela sair | `scripts/praca.gd` |
| Céu | O mesmo relógio e as mesmas cores, agora com nuvens de duas cores, disco do sol e brilho no pôr do sol. `-- hora=17` começa o dia em outra hora, para testar | `ceu_melhorado.gd`, `ceu_melhorado.gdshader` |
| Sons | Cada som sai do lugar da coisa e some com a distância. Poucos ao mesmo tempo. O volume fica na pausa | `scripts/som.gd`, `sons/`; as chamadas `Som.` em `jogo.gd`, `etapa2.gd` e `linhas.gd` |
| Caminhonete | Arranca e freia aos poucos, inclina na curva, abaixa com a carga e vira as rodas da frente. Na volta passa da vaga, para e entra de ré, já vazia. O tempo da viagem é o mesmo de antes: o que ela perde nas curvas sai do tempo na cidade. Não usa a física do motor, para nunca bater nem atrasar a entrega | `trajeto.gd` (o caminho com hora marcada), `molas.gd` (o balanço), `etapa2.gd`: `_tracar()`, `_rodar()` |
| Serra e mata | Fora da cerca: serra com picos e vales, capões de mata, araucárias em taça, jerivás e arbustos. As árvores sobem os morros. Só enfeite, sem colisão. Para mudar, edite e rode `producao/3d/blender/paisagem.py`; os picos estão na lista `PICOS` | `modelos/fazenda/horizonte`; `scripts/paisagem.gd`: `_relevo()` |
| Caminhões da fazenda completa | Andam como a caminhonete: arrancam, freiam, inclinam na curva e voltam de ré para a vaga. Rodas que giram, poeira, luz de freio e de ré valem para todos. O tempo da viagem não mudou | `prototipo/maquinas.gd`: `_dirigir()` e `_rota()`; `prototipo/rodagem.gd`; rodas separadas por `producao/3d/blender/rodas_caminhao.py` |
| Fazenda completa mais leve | O que só muda quando se mexe em algo fica guardado: encaixes, tipo de cada máquina. O que anda em cada esteira é um desenho só. Canos e esteiras têm versão simples para longe, e a sombra deles é uma caixa. Pecinhas com menos de 0,8 m não fazem sombra e somem de longe. O caminhão anda a cada imagem, e não a cada conta (0,1 s) | `prototipo/linhas.gd`: `_mostrar_bocas()`, `_levar()`; `prototipo/linha_3d.gd`: `simplificar()`, `_por_sombra()`; `prototipo/maquinas.gd`: `aliviar()`, `_dirigir()` |
| Caminhões 32% mais devagar e com motor | Na estrada eles andam a 68% do que a conta da entrega pede. O tempo a mais na estrada sai do tempo de carregar, e a entrega por minuto não muda. Só a caminhonete sem motor novo perde um pouco (33,3 para 32,5 potes por minuto), porque carregar nunca leva menos de 2 s. Os 8 caminhões da fazenda completa soam o motor quando rodam; tocam os 2 mais próximos | `prototipo/etapa2.gd`: `DEVAGAR`, `vel()`, `carrega_s()`; `prototipo/maquinas.gd`: `ESTRADA`, `estrada_s()`, `carga_s()`, `_vestir()` |
| Vaca muda de lugar | Com a corda, desde o começo. Nunca vende. Recusa cerca, casa e a frente da venda e do fogão | `jogo.gd`: `soltar_vaca()`, `por_vaca()`, `_lugar_livre()` |

### Números

Ficam no começo de `jogo.gd`. O alvo de cada compra está em `COMPRAS`.

| Número | Valor |
|---|---|
| Litros por clique: começo, mão firme, banquinho | 0,15, 0,3 e 0,6 |
| Ritmo: começa e chega ao máximo | 2,5 e 9 cliques por segundo |
| Panela pequena e grande | 40 e 48 cliques, sem o bônus |
| Caixa e balcão | 6 potes cada |

### Três cuidados no código

- `leite` é o que está na ferramenta da mão. Para um lugar certo, use `cargas.balde` ou `cargas.carrinho`.
- `UBERE` agora é a partir da vaca. Para o ponto no mundo, use `vaca_em(UBERE)`.
- `mexer()` recebe a parte feita, de 0 a 1, e não mais segundos.

## Medidas

Tempo até a ordenhadeira:

| Quem jogou | Tempo |
|---|---|
| Robô, antes das mudanças | 13:10 |
| Robô, 4 cliques por segundo | 11:35 |
| Robô, 4 por segundo, com a vaca perto da venda | 10:37 |
| Robô, 8 por segundo e paradas curtas | 6:45 |
| Pedro, antes | 14:50 |
| Pedro, depois | 7:09 |

Para medir de novo:

```
CAMINHO_DO_GODOT --headless --fixed-fps 60 --path . prototipo/robo.tscn -- ritmo=0.25
```

`ritmo` são os segundos entre cliques, `pensa` os de cada parada e `loja` os de cada compra. `corre=0` só anda, e `muda=1` leva a vaca para perto da venda.

### O que a rodada mostrou

O ritmo do clique ficou gostoso e deve continuar. O que ainda não fecha é a economia:

1. **A panela pequena rende menos que vender leite cru.** Na rodada, a renda caiu de uns $ 225 para menos de $ 100 por minuto.
2. **A panela grande só empata com o leite cru.** O whey devia ser o grande salto.
3. **A ordenhadeira enche 30 L em 20 s. Na mão, leva de 4 a 6 s**, e com ela não dá mais para ordenhar na mão.

As rendas são aproximadas, de uma rodada só, de quem já conhece o jogo.

**Em aberto, sem aprovação:** pote de $ 25 para uns $ 40, ordenhadeira de $ 350 para uns $ 900, ordenha na mão junto com ela, e alvo de 10 minutos em vez de 15. Não programe estes números ainda.

## Quando for para o jogo de verdade

O script atualiza só o teste do menu. Levar uma mecânica para a fazenda é outro trabalho, e estas são as diferenças que pedem decisão:

| No protótipo | No jogo hoje |
|---|---|
| Teclas 1 a 4, com ferramentas próprias | 1 e 2, em `jogador.gd` e `barra.gd` |
| Shift corre, a 9 m/s | Shift está livre. Só anda, a 5 m/s (`VELOCIDADE` em `dados.gd`) |
| E usa, R gira | Iguais |
| Preços em `jogo.gd` | Em `dados.gd`. Se mudar o tempo até a meta, mude também `REGRAS` |
| Não salva | O que for novo entra nas listas de `salvo.gd` |

Uma mecânica por vez, cada uma com o seu teste em `testes/teste.gd`.

## Manter este documento

Mudou o protótipo? No mesmo commit, atualize a tabela do que mudou e as medidas. A mensagem do commit aparece no passo 2 do script: escreva a intenção, e não só o que foi feito.
