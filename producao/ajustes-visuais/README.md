# Ajustes visuais pedidos pelo Pedro

Para a máquina que cuida do visual. Lote de 31/12/2026, da rodada da exportação. Depois do `git pull` na `etapa-2`, leia os itens em ordem e olhe o print de cada um.

- **Pedido** é o que o Pedro quer. **Causa** é o que se viu no código: "confirmado" foi lido no código, "provável" ainda precisa ser reproduzido.
- Cada item diz o que é **Visual** (desta máquina) e o que é **Regra** (da máquina da lógica). Não mexa na Regra, para as duas não mudarem a mesma coisa.
- Ao terminar a parte visual de um item, troque `[ ]` por `[x]`.
- Suba em uma branch própria e avise o Pedro. A lógica só junta quando ele pedir.
- Para montar uma fábrica cheia de linhas e testar: tela inicial, "Dos $ 21.000 por minuto".

## Resumo

| Item | O quê | Print |
|---|---|---|
| 1 | Cano entrando dentro de outro na junção | `prints/01-cano-dentro-do-cano.png` |
| 2 | Esteira dobra e acelera na curva | `prints/02-esteira-dobra-na-curva.png` |
| 3 | Segundo galinheiro sem galinhas | `prints/03-galinheiro-cerca-e-galinhas.png` |
| 4 | Cerca baixa em volta das galinhas | `prints/03-galinheiro-cerca-e-galinhas.png` |
| 5 | Canos lado a lado, um dentro do outro | `prints/04-canos-lado-a-lado-juncao.png` |
| 6 | Escolher na junção: somar ou dividir | `prints/04-canos-lado-a-lado-juncao.png` |
| 7 | Esteiras e cano embolados na mesa | `prints/05-esteiras-e-cano-na-mesa.png` |
| 8 | Números de produção: faltam e poluem | `prints/06-numeros-de-producao.png` |

## Itens

### [ ] 1. Cano entrando dentro de outro na junção
![](prints/01-cano-dentro-do-cano.png)

- **Pedido:** a junção está com bug, um cano passa por dentro do outro. Corrigir.
- **No print:** o cano que passa por cima desce antes da hora e atravessa o cano de baixo, encostado na bola da junção e no pé da entrada.
- **Causa (provável):** a ponte de um cano sobre o outro tem tamanho fixo (`PONTE`, em `prototipo/linhas.gd`) e não olha se há uma junção, uma curva ou uma boca logo ao lado. Ver `_encontrar` e `_com_pontes`.
- **Visual:** a ponte só desce depois de passar da junção, da curva e da boca.
- **Pronto quando:** nenhum cano atravessa outro cano, junção ou boca, em cruzamento reto e colado na entrada de uma máquina.

### [ ] 2. Esteira dobra e acelera na curva
![](prints/02-esteira-dobra-na-curva.png)

- **Pedido:** em algumas curvas a esteira faz uma dobra que não faz sentido, e ali fica super acelerada.
- **No print:** o lado de dentro da curva vira ao avesso, entre a boca e a mesa de rebites.
- **Causa (confirmado em parte):** o raio da curva da esteira é 0,5 (`RAIO`, em `prototipo/linha_3d.gd`) e a esteira tem 1 metro de largura: o lado de dentro já fica com raio zero. Com pouco espaço reto antes ou depois, `_montar` encolhe o raio ainda mais, e o lado de dentro se cruza. A aceleração provavelmente vem daí, porque o desenho da correia fica espremido.
- **Visual:** nunca usar raio menor que meia largura mais uma folga. Sem espaço para a curva, usar a mesa ou um canto reto. As setas mantêm a mesma velocidade da reta.
- **Pronto quando:** curva colada em boca, em mesa e em outra curva sai sem dobra, com setas na velocidade normal.

### [ ] 3. Segundo galinheiro sem galinhas
![](prints/03-galinheiro-cerca-e-galinhas.png)

- **Pedido:** o primeiro galinheiro tem galinhas, o segundo não. É um bug.
- **Causa (confirmado):** só o primeiro solta galinhas (`_soltar_galinhas`, em `prototipo/etapa2.gd`). O segundo é a peça `granja`, montada em `prototipo/linhas.gd`, sem nenhuma.
- **Visual:** pôr galinhas na `granja` também, com a mesma `Galinha`. Elas acompanham quando ele muda de lugar.

### [ ] 4. Cerca baixa em volta das galinhas
![](prints/03-galinheiro-cerca-e-galinhas.png)

- **Pedido:** as galinhas ficam soltas. Criar uma cerca, mesmo que baixa, que segure as galinhas e mostre onde esteira e cano não podem passar.
- **Visual:** cerca baixa nos dois galinheiros, presa a eles. A referência é `modelos/fazenda/lugar/cerca_*`. Deixar aberta a saída dos ovos (lado +x), a entrada da ração (lado -x) e o lugar onde o jogador pega os ovos. As galinhas andam só ali dentro: hoje elas passeiam até 2 metros da casa delas (`PERTO`, em `prototipo/galinha.gd`).
- **Regra:** proibir esteira, cano e construção dentro da cerca. **Escreva aqui o tamanho final do cercado, em metros e a partir do centro do galinheiro:** a regra vai usar esse número.
  - Tamanho: (preencher)

### [ ] 5. Canos lado a lado, um dentro do outro
![](prints/04-canos-lado-a-lado-juncao.png)

- **Pedido:** isto não pode acontecer, um cano sobre o outro, entrando um dentro do outro.
- **Causa (confirmado):** o jogo só recusa linhas que se cruzam (`_cruzes`, em `prototipo/linhas.gd`). Duas linhas lado a lado, perto demais, não se cruzam e por isso passam.
- **Regra (feita):** o jogo recusa a linha que corre colada em outra na mesma altura. De centro a centro, o mínimo é 0,55 m entre canos, 1,1 m entre esteiras e 0,75 m entre um cano e uma esteira (`COLADO`, em `prototipo/linhas.gd`). Perto do ponto em que duas linhas se juntam, até 0,8 m, continua permitido.
- **Visual:** conferir a saída da junção, para dois canos que saem dela não nascerem colados.

### [ ] 6. Escolher na junção: somar ou dividir
![](prints/04-canos-lado-a-lado-juncao.png)

- **Pedido:** um jeito simples de escolher, no cruzamento de canos ou de esteiras, se ele soma as linhas ou divide entre elas.
- **Regra (feita):** o jogo conta o que passa em cada linha. Com o cano ou a esteira na mão, mirar na junção diz se ela soma ou divide, e quanto passa. Na que divide, **F** escolhe quem recebe primeiro ou volta para partes iguais. No meio de uma linha pronta, **F** troca entre puxar um ramo que divide e um que soma, quando os dois são possíveis.
- **Para o desenho:** `jogo.linhas.fluxo.juncoes()` devolve cada junção com `p` (posição), `tipo` ("cano" ou "esteira"), `soma` (verdadeiro ou falso) e `q` (a máquina). `fluxo.primeiro(q)` diz quem recebe primeiro; vazio é partes iguais. O silo não entra no F: a escolha dele é nele mesmo.
- **Visual:** dois desenhos fáceis de distinguir de longe, para cano (`cano_juncao`) e para esteira (`esteira_mesa`): somar, com setas entrando e uma saindo; dividir, com uma entrando e setas saindo.

### [ ] 7. Esteiras e cano embolados na mesa
![](prints/05-esteiras-e-cano-na-mesa.png)

- **Pedido:** mais bugs de esteiras que não estão bons. Resolver.
- **No print:** três coisas. A mesa de rebites junta esteiras coladas e deixa pontas de guarda soltas em cima dela. O cano atravessa a guarda e a correia. A curva atrás tem a mesma dobra do item 2.
- **Causa (provável):** `_pedacos` corta sempre meio metro de cada lado da mesa (`MESA`), mesmo com duas mesas coladas. A folga entre cano e esteira, em `_problema`, compara só o centro dos dois, sem contar a guarda.
- **Visual:** mesas coladas viram uma só, sem ponta de guarda no meio, e o cano passa inteiro por cima ou por baixo da esteira.
- **Regra:** se faltar folga para o cano passar, recusar a linha. Diga aqui a folga que o desenho precisa: (preencher)

### [ ] 8. Números de produção: faltam em algumas máquinas e poluem a tela
![](prints/06-numeros-de-producao.png)

- **Pedido:** algumas máquinas estão sem o número da produção. Aproveitar e melhorar a leitura, porque a informação está muito poluída.
- **Causa (confirmado):** `_atualizar_placas`, em `prototipo/telas.gd`, só escreve em quatro lugares: receptor, depósito, um misturador e caminhonete. Ficam sem número: silo, lavouras, moinho, extratora, currais, galinheiros, os outros misturadores, a envasadora e o contêiner.
- **Visual:** um desenho mais limpo, igual para todas. Sugestão: de longe, só um sinal na máquina que está segurando a produção; de perto ou na mira, o número e uma palavra. Rever também os textos que sobem, como "+6 potes de $ 119".
- **Regra (feita):** `jogo.linhas.fluxo.numeros(q)` devolve o número de qualquer máquina: `agora` (média do último minuto), `unidade` ("L", "ovos", "sacas", "potes" ou "hipercalóricos") e `falta` (por que está parada, ou vazio). `q` é cada chave de `jogo.linhas.pecas`, mais "panela", "galinheiro", "envasadora" e "caminhonete". Falta só a tela usar.
