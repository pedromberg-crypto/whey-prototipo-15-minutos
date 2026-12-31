# Terceira rodada: enxergar a fábrica

Pedido do Pedro em 31/12/2026, depois de jogar a fazenda completa. **Só começa depois do lote que liga a prateleira, as ferramentas, a mão livre e a prévia (V1 a V5).**

Situação: **regras fechadas pelo Pedro em 31/12/2026.** T4 e T5 já estão no jogo. Os modelos da etapa 1 estão em `opcoes/`. Escolhas do Pedro logo abaixo.

## Modelos para escolher

| Imagem | Item | Recomendado |
|---|---|---|
| `opcoes/T8_potes.png` | T8. Potes | A, uma embalagem para cada |
| `opcoes/T1_produto_na_maquina.png` | T1. O que sai de cada máquina | A, vitrine iluminada |
| `opcoes/T2_card_da_maquina.png` | T2. Card da máquina | A, balcão |
| `opcoes/T3_mapa.png` | T3. Mapa da fábrica | A, linha por linha |
| `opcoes/T6_deposito_de_ovos.png` | T6. Depósito de ovos | A, arquibancada |
| `opcoes/T7_juncao.png` | T7. Junção | A, mesa de roletes |
| `opcoes/T9_vila.png` | T9. Vila perto da casa | A, fila na fachada |
| `opcoes/T10_vagas.png` | T10. Quadro de vagas | A, prateleira de gente |
| `opcoes/T10_tela_inicial.png` | T10. Tela inicial | A, três quadros |

### O que o Pedro escolheu, em 31/12/2026

| Item | Escolha |
|---|---|
| T8 | A, com outro símbolo no whey: a gota azul parece água. Escolhida a B, a colher medidora: `opcoes/T8_simbolo_do_whey.png` |
| T1 | Nenhum: grandes demais, poluem quando a fábrica cresce. Na segunda tentativa, a C, pote em cima da saída: `opcoes/T1_segunda_tentativa.png` |
| T2 | A |
| T3 | A, com mais espaço entre os elementos: `opcoes/T3_A_com_respiro.png` |
| T6 | B |
| T7 | A |
| T9 | A |
| T10 | B nas vagas e B na tela inicial |

**Já no jogo:** T1, T6, T7, T8 e T9. **Esperam a escolha da loja, no Q3 da quarta rodada:** T2, T3 e T10.

A tela da Venda continua na B, uma prateleira por vez com 5 cartões, escolhida e aprovada depois.

**A ideia da rodada:** olhar para qualquer máquina, ou para a fábrica inteira, e entender em um segundo o que ela faz, como está e o que falta.

## Quem faz o quê

| Quem | Papel nesta rodada |
|---|---|
| **Aqui** (mesa de teste) | Fechar as regras e os números com o Pedro, escrever os pedidos, conferir o que voltou e abrir para ele jogar |
| **Oficina** (outra máquina) | Fazer os 3 modelos de cada item visual, construir o escolhido, testar e enviar |
| **Pedro** | Escolher 1 de 3 em cada item visual, decidir as regras e validar jogando |

## Resumo

| Item | O que muda | 3 modelos? | Etapa |
|---|---|---|---|
| T1 | Ver o que sai de cada máquina | sim | 1 e 3 |
| T2 | Card da máquina, no lugar do texto em cima dela | sim | 1 e 3 |
| T3 | Mapa da fábrica em tela inteira, com problemas e marcação | sim | 1 e 3 |
| T4 | Lâmpadas por faixa de produção | não, ele já gosta delas | 2 |
| T5 | Curva suave também perto da máquina | não, é conserto | 2 |
| T6 | Depósito de ovos mais baixo | sim | 1 e 3 |
| T7 | Junção mais bonita | sim | 1 e 3 |
| T8 | Um pote diferente para cada produto | sim | 1 e 3 |
| T9 | Equipe, vagas, venda e primeira panela perto da casa | sim, 3 plantas | 1 e 3 |
| T10 | Quadro de vagas e tela inicial no nível da loja | sim | 1 e 3 |
| T11 | Esteira com níveis e capacidade à vista | sim | 4 |
| T12 | Uma saída por produto, e a divisão na esteira | usa o T7 | 4 |

## Os itens

### T1. Ver o que sai de cada máquina

- **Pedido:** identificar de forma fácil e visual o item final de toda máquina que transforma algo.
- **Hoje:** só o nome da máquina. O produto não aparece nela.
- **Proposta:** o produto de verdade, grande, sempre no mesmo lugar em todas as máquinas, do lado da saída. Troca sozinho quando o produto muda (a extratora faz hipercalórico, óleo de soja ou pasta de amendoim, conforme o grão). Lê de longe, sem texto.
- **Três caminhos para os modelos:** vitrine iluminada com o produto dentro; placa pendurada com o desenho; produto gigante em cima da máquina.

### T2. Card da máquina

Print: `prints/1-refinadora-texto.png`, `prints/2-placas-e-lampadas.png`

- **Pedido:** trocar o texto em cima da máquina, ruim de ler, por um card dinâmico e visual.
- **Hoje:** até 5 linhas de texto no céu, que se misturam com as placas das outras máquinas. Os comandos ficam em outro bloco, no meio da tela.
- **Proposta, em dois tamanhos:**
  - **Chegando perto:** card pequeno, preso na máquina. Só o que entra, o que sai, a barra de produção e a cor da lâmpada. Um card por vez.
  - **Apertando E:** card completo. O que entra e o que sai com imagem, produção agora e no máximo, estoque, nível e o próximo, quem trabalha nela, o problema em uma frase e o botão que resolve.
- **Regras:** nunca dois textos um em cima do outro. "(número proposto)" vai só no card completo, pequeno.
- **Mudar de lugar** sai do E e passa a funcionar **só com o martelo na mão**. O card não tem botão para isso. Ajustar os textos de ajuda e os testes que usam o E.

### T3. Mapa da fábrica

- **Pedido:** um atalho que abre em tela inteira a fábrica em formato simples, com as linhas ligadas, para decidir melhorias e achar falhas. Clicar marca a máquina no mundo.
- **Proposta:** tecla **M**.
  - Cada máquina é um bloco com o desenho dela, o produto e a cor da lâmpada. As ligações mostram o que passa e quanto.
  - A máquina que segura cada linha fica em destaque: é a melhor resposta para "o que eu melhoro agora?".
  - **Lista de problemas:** saída solta, entrada solta, linha pela metade, parada por falta de algo, depósito cheio.
  - **Marcar:** um clique marca ou desmarca, e pode marcar quantas quiser. No mundo aparece um sinal alto, visto de longe e na bússola do topo.
  - **A marca some** quando o problema se resolve ou quando se aperta E na máquina. Marcada sem ter problema, some só com o E ou com outro clique.
- **O que já existe:** o jogo já sabe quem liga em quem, quanto passa, o motivo da parada e o que falta ligar. O trabalho é a tela e a marcação.
- **Falta criar:** hoje só se avisa quando a máquina não tem **nenhuma** saída ligada. É preciso avisar cada boca solta e cada linha pela metade.
- **Três caminhos para os modelos:** diagrama por linha de produção, da esquerda para a direita; planta vista de cima, no lugar real; painel de trilhos, como mapa de metrô.

### T4. Lâmpadas

O Pedro gosta das lâmpadas e quer ver uma evolução: preto, vermelho, laranja, amarelo e verde. Mudam só as faixas, pela produção de agora sobre o máximo da máquina:

| Produção | Cor |
|---|---|
| 90% a 100% | verde |
| 50% a 89% | amarelo |
| 20% a 49% | laranja |
| 1% a 19% | vermelho |
| parada | apagada, preta |

- **Hoje:** verde quer dizer "no limite, vazio ou cheio", por isso o silo do print `prints/9-silo-duas-saidas.png` está com 0 de 480 e a luz verde.
- **Falta de ligação** vira um sinal próprio, que não depende da cor.
- **Depósito, receptor e silo não produzem.** Neles a luz mede o quanto entregam do que as máquinas seguintes pedem. O estoque aparece no card.
- **Para não piscar:** usar a média do último minuto e só trocar a cor quando a mudança durar alguns segundos.
- A mesma cor vale na lâmpada, no card e no mapa.

### T5. Curva suave perto da máquina

Prints: `prints/3-curva-reta.png` (errada), `prints/4-curva-suave.png` (certa)

- **Causa:** a curva suave precisa de espaço. A menos de 1 metro de uma junção ou de outra curva, ou a menos de meio metro da boca, o jogo a troca pelo canto quadrado, porque o lado de dentro virava do avesso.
- **Conserto, nesta ordem:** o caminho passa a deixar espaço para a curva antes da boca; onde não houver, entra uma curva fechada nova, também redonda. O canto quadrado some.
- **Onde:** `Linhas._mesas_de`, `Linhas.caminho` e `Linha3D.CURVA`.
- **Pronto quando:** nas 8 linhas nenhuma curva simples é quadrada, a correia não vira do avesso e os itens não saem da correia.

### T6. Depósito de ovos

Print: `prints/5-deposito-alto.png`

- **Pedido:** o primeiro nível com a altura só da caixa de baixo, crescendo pouco até o último.
- **Hoje:** 3,08 m no nível 1 e 3,90 m no nível 5.
- **Proposta de alturas:** 1,2 / 1,4 / 1,7 / 2,0 / 2,3 m. O nível 5 fica mais baixo que o nível 1 de hoje.
- **Como evoluir sem crescer:** material, tampa, bandejas, vidro e luz. O espaço no chão continua 2 x 2 m, com as bocas no mesmo lugar.
- **Manter:** ver de longe se está cheio ou vazio.
- O organizador de ovos passa pela mesma conferência.

### T7. Junção

Print: `prints/6-juncao.png`

- **Pedido:** setas e cubo vermelho mais bonitos e modernos.
- **O que são hoje:** as setas mostram o que entra e o que sai. O cubo diz se ali soma ou divide.
- **Proposta:** tirar o cubo e as setas soltas. A própria peça mostra o caminho, com a correia passando por ela, e um indicador baixo mostra quem recebe primeiro.
- **Três caminhos para os modelos:** mesa de roletes com luz no chão; desviador com braço que se mexe; plataforma giratória.
- Vale também para a junção dos canos.

### T8. Um pote para cada produto

- **Hoje:** existe um pote só, igual para tudo.
- **São 9 produtos:** whey, whey com ovo, whey nobre, proteína de soja, hipercalórico, óleo de soja, pasta de amendoim, ômega-3 e colágeno.
- **Proposta:** mudar a forma, e não só a cor: balde grande para o hipercalórico, garrafa para o óleo, vidro para a pasta, frasco pequeno para o ômega-3. Dá para reconhecer na esteira em movimento.
- **Usar o mesmo desenho** na esteira, no T1, no card, no mapa, no caminhão e na loja.
- **Atenção:** quando dois produtos entram na mesma envasadora, a esteira de saída tem de mostrar os dois, na proporção certa.

### T9. Vila perto da casa

Print: `prints/7-casa-da-equipe.png`

- **Pedido:** casa da equipe, vagas, venda e primeira panela juntas, perto da casa principal, sem atrapalhar quando ela crescer.
- **Hoje:** a equipe e o quadro estão no meio do espaço de construir. A venda e a panela já ficam perto da casa.
- **Proposta:** um pátio na frente da casa, com caminho de terra ligando tudo.
- **Medida que manda:** a casa maior tem cerca de 33 m de largura por 16 m de fundo. O pátio já nasce medido por ela.
- **Conferir:** caminho dos caminhões, lugares prontos de construção e porta da casa livre.
- **Três caminhos para os modelos:** 3 plantas vistas de cima, cada uma com a casa menor e a maior.

### T10. Quadro de vagas e tela inicial

Print: `prints/8-quadro-de-vagas.png`

- **Pedido:** os dois no mesmo nível da loja.
- **Vagas:** o rosto de cada pessoa, o que ela melhora e quanto **sobra** com ela. Destacar quem mais compensa agora. Hoje são 32 botões iguais.
- **Tela inicial:** começar, continuar de um ponto e fazenda completa, com imagem de cada um e pouco texto.

### T11. Esteira com níveis

- **Pedido:** ver a capacidade da esteira. O Pedro lembrava de uma evolução com velocidade e carga.
- **Hoje isso não existe:** esteira e cano levam qualquer quantidade, sem limite. A única melhoria é a "Transporte barato", que corta o preço pela metade.
- **Proposta:** 4 níveis, com 60, 120, 240 e 480 itens por minuto (número proposto). Cada nível anda mais rápido e leva itens mais juntos, e isso se vê.
- **Como mostrar:** a cor da lateral diz o nível. Na mira, uma barra mostra quanto passa e quanto cabe. No mapa, a ligação cheia fica laranja.
- **Cuidado:** muda o equilíbrio de tudo. Antes de valer, as 8 linhas recebem o nível de que precisam e têm de render o mesmo de hoje.
- **O cano** segue a mesma regra, em litros, depois que a esteira for aprovada.

### T12. Uma saída ou duas

Print: `prints/9-silo-duas-saidas.png`

- **Hoje:** só o silo e a prensa de peixe têm duas saídas. No silo as duas levam o mesmo milho; na prensa, cada uma leva um produto.
- **Achado:** na fazenda completa toda divisão é em partes iguais. Escolher quem recebe primeiro só funciona na partida normal.
- **Decidido: dividir na esteira, e não na máquina.** Regra fácil de lembrar: **uma saída para cada produto.**
  - Silo: uma saída só. A divisão entre moinho e extratora vira uma junção.
  - Prensa: continua com duas, porque ômega-3 e colágeno são produtos diferentes.
- **Na junção, F troca entre:** partes iguais, primeiro este, primeiro aquele. A escolha é de cada junção, e o que sobra segue para o outro.
- **Por que é melhor:** uma regra vale para todas as máquinas, dá para dividir em 3 ou mais, a escolha fica visível no chão e o mapa mostra a divisão.
- **O custo:** a esteira única do silo leva tudo, então depende do T11. Hoje a prioridade do silo é a ração primeiro; a junção nova nasce assim para nada mudar sozinho.

## Ordem

1. **Etapa 1, escolher:** a oficina faz os 3 modelos de T1, T2, T3, T6, T7, T8, T9 e T10. São imagens, sem mexer no jogo.
2. **Etapa 2, consertar:** T4 e T5. Não esperam escolha.
3. **Etapa 3, construir o escolhido:** primeiro T8, porque T1, T2 e T3 usam os potes novos. Depois T1, T2, T3, T6, T7, T9 e T10.
4. **Etapa 4, regra nova:** T11 e T12 juntos, por último, já com o mapa pronto para enxergar o efeito.

## Decisões do Pedro (31/12/2026)

| | Decisão |
|---|---|
| D1 | O E abre o card completo. Mudar de lugar, só com o martelo na mão |
| D2 | Lâmpada em 5 passos: preto, vermelho, laranja, amarelo e verde |
| D3 | Uma saída para cada produto. A divisão é feita na esteira |
| D4 | A esteira passa a ter limite e níveis. Os números ainda são proposta |

## Pronto quando

- Cada item visual teve 3 modelos bem diferentes, lado a lado em `producao/terceira-rodada/opcoes/`, e só o escolhido entrou.
- Vale na partida normal e na fazenda completa. Se um item só couber em uma, dizer qual e por quê.
- Cada item novo tem teste, e o `TESTAR.bat` passa inteiro.
- Um teste do mapa solta uma linha de propósito, confere o aviso, marca a máquina, liga de novo e confere que a marca some.
- As 8 linhas rendem o mesmo de antes, menos onde uma decisão mudou isso.
