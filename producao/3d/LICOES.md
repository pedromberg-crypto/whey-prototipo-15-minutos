# Lições: erros que não se repetem

Leia antes de mexer em modelo, acabamento ou foto. Erro novo entra aqui no mesmo dia, com a causa e a trava que impede de voltar. Trava automática vale mais que lembrete.

## Como trabalhar

1. **O conferidor roda antes de olhar foto.** `blender -b --factory-startup -t 1 -P producao/3d/blender/confere_acabamento.py -- fabrica/prensa_3` compara o modelo novo com o original por raios e acusa FURO, COR, FORMA, ESCURO, TAPA, TEXTO e VEIO. São 40 modelos em poucos segundos. Lote só é mostrado com tudo "ok".
2. **"Ok" não dispensa olhar.** Toda foto do lote é vista antes de ir para o Pedro. O conferidor não julga se ficou bonito, nem olha os enfeites novos: relógio e luminária são conferidos no olho.
3. **Defeito igual em duas peças tem uma causa só.** Achar a causa antes de ajustar número. No lote 1, tampo escuro, tina marrom e cilindro sumido eram o mesmo erro.
4. **Defeito que o conferidor não pegou vira regra nova nele**, não só conserto na peça.
5. **Regra nova só vale depois de acusar um caso ruim de verdade.** No lote 2, a primeira regra da placa dizia "ok" para uma placa lascada, porque olhava a letra e não a tábua.
6. **As folhas finais são olhadas de novo, inteiras.** No lote 2, três erros só apareceram nelas: luz do lado errado, soja lisa e pneu marrom.

## O que já deu errado

| Sintoma | Causa | Trava |
|---|---|---|
| Tampo ou tina inteira escura | A sombra era medida só na ponta da face, e ali havia um poste ou um anel | Três medidas por ponta, vale a do meio. O conferidor acusa ESCURO |
| Cilindro da prensa sumiu | A face foi dada como escondida: anel no meio e nas pontas tapava os pontos medidos | Vários pontos por face. Acusa FURO |
| Faixa pintada e rótulo do pote sumiram | Faces vizinhas de cores diferentes foram unidas | Separar por cor antes de unir. Acusa COR |
| Tampa em cone escura | Face virada para dentro, e o conserto não pegava: o `split` do Blender devolve faces novas e as antigas deixam de valer | Usar sempre o retorno do `split` |
| Funil serrilhado | Corte de quina no limite de 36 graus, que pegava só algumas quinas da peça de 10 lados | O limite fica longe dos ângulos comuns (36 e 45 graus) |
| Peças escuras demais | A cor do vértice já chega pronta no shader e foi convertida de novo | Não converter `COLOR` |
| Raios do volante sumiram | Parte que gira foi tratada como parada | `some=False` em tudo que se mexe |
| Sombra da luminária em cima do letreiro | Enfeite novo com sombra perto de texto | Luminária não faz sombra. Texto fica sempre livre |
| Vapor saindo do meio da máquina | A conta do topo não achou ponto e devolveu zero, sem avisar | Conferir o "topo" que o script escreve: zero é erro |
| Esteira com quina na boca da máquina | Curva reta na saída | Curva sempre suave. Conferir com foto de perto |
| Piso grande do curral escuro | Medido só nas pontas, onde há postes | O piso vira quadros de 0,9 m. Acusa ESCURO |
| Tampa escura em volta de um cano | O ponto medido caía dentro do cano | Ponto dentro de peça sólida não vale |
| Leira da lavoura com veio de madeira | Marrom era sempre madeira | Peça larga, baixa e rente ao chão é terra. Acusa VEIO |
| "LAVOURA" virou "LÁVOURA" | A lasca da tinta caiu em cima da letra. A tábua mora no `corpo`, só as letras são `letreiro` | A tábua atrás das letras não lasca. Acusa TEXTO |
| Relógio em cima do visor do leite e da placa | O lugar livre só olhava se a parede era lisa | Acusa TAPA. Sem lugar livre, o item fica sem relógio |
| Ovo preto na prateleira coberta | A sombra cortava a cor e também a luz do ambiente | Ovo, planta, água e ração são tipo "liso", com sombra leve |
| Onda da chapa do silo sumiu | As quinas suaves apagaram a onda | Quina deitada de chapa fica viva |
| Soja virou bola lisa | Folha com quina suave | Planta fica facetada |
| Pneu e peça baixa marrons | A poeira do pé vai até 0,6 m e cobria a peça toda | Cor escura pega menos poeira, e peça baixinha tem menos gasto |
| Luz da noite do lado oposto da luminária | A posição ignorava o giro do item com frente em -z | A luz usa o lugar e o giro da luminária. Conferir a foto da noite |
| Dentes escuros na dobra do cano | A caixa que faz a sombra tinha o tamanho do cano e furava a curva | Caixa de sombra sempre bem menor que a peça (0,6 no cano). Conferir a dobra em pé, de perto |
| Sombra da curva da esteira serrilhada no chão | Uma caixa solta por trecho, com um vão entre elas | As caixas vizinhas dividem a mesma quina |
| Cano reto mais escuro que a dobra | O tubo só tinha pontos nas duas pontas, encostados no anel, e a sombra do encaixe se espalhava por ele todo | Anel de corte perto de cada encaixe. Comparar reta e curva na mesma foto |
| Correia sumiu na foto | Peça que o jogo desenha não tem modelo novo, e o código tentava abrir | Só abre o modelo novo se ele existe. A foto procura `SCRIPT ERROR` |
| Foto com a terra ainda fechada | O chão pisado abre aos poucos e a foto saía antes | Esperar 1,2 s depois de montar a cena |
| Peça de linha acusada de escura sem estar | O conferidor não via as vizinhas de cada metro | Medir e conferir a peça com as vizinhas ao lado |
| Mão e manga do martelo com veio e lasca | A cor da pele parecia madeira | `pinta` diz pela cor o que é: pele, pano, vidro, farol, ferro preto |
| Papelão e gelo tratados como tinta velha | Sem dizer o material, tudo vira pintado | Papelão, gelo, peixe e produto são "liso" |
| Gelo e clara do ovo pretos ou cinzas | Face pequena tinha um ponto de medida só, e ele caía debaixo de outra peça | Com `aberto`, a face pequena mede também perto das pontas. Sem medida nenhuma não vale como preto |
| Assoalho do caminhão era uma tábua gigante | A peça é uma só no modelo | `tabuas` corta em tiras de 0,2 m, cada uma com o seu veio |
| Panela preta e cercado branco marrons | Poeira do pé na peça inteira | Peça de mão usa material com `poeira` 0,12. Vale também ao ligar no jogo |
| Letra lascando na placa da venda e na porta | A tábua atrás da letra gastava como as outras | As faces atrás das letras têm gasto de no máximo 0,3 |
| Conferidor disse ok sem olhar 12 modelos | O script dividia em 8 partes e só rodava 6 | O número de conferidos tem que bater com o de gerados |
| Peça cortada ou de costas na foto | O centro do modelo não é o meio da peça, e a frente muda de peça para peça | A foto centraliza pela medida e usa o giro de `VIRA`. Olhar a folha antes de mostrar |
