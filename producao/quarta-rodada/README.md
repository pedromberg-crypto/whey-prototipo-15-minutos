# Quarta rodada: anotações do Pedro

**Fechada pelo Pedro em 31/12/2026.** Começa pelo Q5. Os outros itens esperam a escolha dele no Q5. Os modelos T2, T3 e T10 da [terceira rodada](../terceira-rodada/README.md) esperam a escolha da loja, no Q3.

Cada anotação nova é comparada com o que já foi pedido. O que se repete fica na tabela de repetidos e não vira pedido de novo.

## Ordem

1. **Q5**, o teste de acabamento. Pode mudar o visual de tudo, então vem antes.
2. **Q4**, fotos de frente. Tirar de novo depois que o acabamento escolhido entrar nas máquinas.
3. **Q3** com o **Q2**, a loja em prancheta e os itens bloqueados.
4. **Q1**, o resumo do canto, no estilo da loja escolhida.

## Itens novos

### Q1. Resumo do canto esquerdo

Print: `prints/2-resumo-do-canto.png`

- **Pedido:** as letras estão grandes demais e o visual não agrada. Deve seguir o painel do lado direito e a loja.
- **Hoje:** o dinheiro e até 4 linhas de frases soltas em cima do cenário (`Telas._diz_completa` e `_saindo`). Na partida normal, o mesmo canto mostra a próxima compra e a meta.
- **Proposta:** o dinheiro como número principal, menor que hoje. Embaixo, poucos números com ícone no lugar de frases: potes por minuto, dinheiro por minuto e a máquina que segura a linha, com a foto dela.
- A linha de produção só aparece perto dela. O detalhe fica no mapa da fábrica (T3).
- Os atalhos J e K viram teclas pequenas, no estilo do painel direito.
- Vale nos dois modos, em todos os estados: dinheiro livre, falta dinheiro, próxima compra e meta.
- **3 modelos para escolher**, com o painel direito aparecendo na mesma imagem. Fazer depois da escolha do Q3, para seguir o estilo novo.

### Q2. Item bloqueado na loja

- **Pedido:** explicar quando desbloqueia ou o que precisa.
- **Hoje:** aparece um cadeado com uma frase curta e pequena, como "Antes: Silo" ou "Chega com 120 potes por minuto". Não diz quanto falta, o que a máquina faz nem quanto custa.
- **Proposta, no cartão do item bloqueado:**
  - o que ele faz e o preço, para dar vontade de chegar lá;
  - lista do que precisa, com a foto de cada item e um certo no que já foi feito;
  - quando depende de meta, uma barra com o quanto já tem: "82 de 120 potes por minuto";
  - E no bloqueado leva direto ao item que falta comprar.
- Vale para máquinas, ferramentas e para as abas fechadas.
- O cartão bloqueado aparece dentro dos 3 modelos do Q3. Não precisa de 3 modelos separados.

### Q3. Loja em estilo prancheta

Referência feita pelo Pedro: `prints/3-loja-prancheta-referencia.png`. **Foi a que ele mais gostou.**

- **Pedido:** refazer a loja a partir dessa imagem e trazer mais 2 opções que melhorem o mesmo modelo. O Pedro avalia as 3.
- **Os 3 modelos:**
  - **A. Fiel:** o mais perto possível da referência.
  - **B e C. Evoluções:** a mesma ideia, melhorada de dois jeitos bem diferentes entre si. Dizer em uma frase o que cada uma melhora.
- **O que não pode se perder:** papel azul de planta com quadriculado, moldura de madeira, desenho técnico das máquinas em traço claro, cartões com borda de papel, abas como etiquetas coladas, fita adesiva, botão amarelo e carteira no rodapé.
- **O que falta na referência e a loja precisa ter:**
  - o botão **Melhorar**, com o ganho. Na imagem só há Construir;
  - o preço, e quanto falta quando o dinheiro não dá;
  - quantas o jogador tem e quantas estão guardadas para pôr no lugar;
  - **E sempre constrói e R sempre melhora.** Na imagem as duas teclas aparecem no mesmo botão Construir;
  - o cartão bloqueado, com as informações do Q2;
  - a página Ferramentas, com os 4 níveis de cada uma.
- **Tela deitada:** a referência está em pé. Adaptar para 16:9, com até 5 máquinas por prateleira e sem letra miúda.
- **A barra do rodapé** precisa de um significado, como o quanto falta para a próxima compra. Sem isso, sai.
- **Desenho das máquinas:** gerar a partir dos modelos 3D do jogo, para cada nível ficar igual à máquina de verdade.
- **Não copiar da imagem:** o título "(Estilo Diegético & Prancheta)" e os rabiscos sem sentido.
- Mostrar cada modelo em 3 telas: máquinas com dinheiro livre, máquinas na partida normal com itens bloqueados, e ferramentas.
- São só imagens. A loja de hoje continua no jogo até o Pedro escolher.

**O estilo escolhido aqui vale para as outras telas:** card da máquina (T2), mapa da fábrica (T3), vagas e tela inicial (T10) e resumo do canto (Q1).

### Q4. Fotos de costas na loja

- **Pedido:** nas fotos dos itens, alguns aparecem de costas. Todos precisam estar de frente.
- **Causa:** `_loja`, em `prototipo/icones.gd`, fotografa quase tudo do mesmo lado. Serve para as máquinas de letreiro, mas não para os modelos com a frente em outro lado.
- **Conferido nas 93 fotos em 31/12/2026:**
  - **De costas:** os 5 galinheiros (`inicio_galinheiro` e `fabrica_galinheiro_2` a `5`). Só aparece a parede lisa ou os ventiladores. A frente é o lado da porta, da janela e dos ninhos.
  - **De traseira:** a caminhonete (`inicio_caminhonete`). Deve mostrar a cabine e o farol, como os caminhões já mostram.
  - **Placa virada:** o curral 2 (`fabrica_curral_2`). A placa aparece em branco.
  - **Conferir de perto:** currais 3, 4 e 5. Escolher o lado da entrada e do letreiro.
  - **Certas:** as máquinas com letreiro, receptores, silos, depósitos, tanques e caminhões.
- **Conserto:** cada modelo diz de que lado é a frente, e a foto usa isso. Girar a câmera, e não o modelo no jogo, para não mudar as bocas das esteiras.
- **É conserto, sem 3 modelos.** Fazer depois do Q5 e **antes do Q3**, porque os desenhos da prancheta saem das mesmas fotos.
- **Pronto quando:** uma folha com todas as fotos juntas mostra porta, letreiro ou cabine em cada uma. Conferir também as fotos de `Vitrine` e o mesmo item em todos os níveis, sempre do mesmo lado.

### Q5. Teste de acabamento: um pedaço da fazenda

- **Pedido:** subir o nível de design. Testar em uma cena, e não só na máquina: a máquina no chão, o piso, a cerca atrás e a luz.
- **A cena, igual nos 3 modelos:** o misturador com um cano e uma esteira ligados, o chão em volta, um trecho de cerca, mato, uma árvore e a serra ao fundo. Mesma câmera e mesma hora do dia.

| Parte | A. Limpo | B. Artesanal | C. Vivo |
|---|---|---|---|
| Máquina | Cantos arredondados e sombra nos encaixes | A, mais veio de madeira, metal riscado e desgaste | B, mais vapor, vibração, ponteiro e peças que se mexem |
| Piso | Terra e grama com passagem suave | Terra batida, pedrinhas e marca de uso em volta da máquina | B, mais poeira leve e grama que se mexe com o vento |
| Cerca | Tábuas com espessura e cantos suaves | Tábuas tortas, pregos e tinta gasta | B, mais mato subindo nela e uma luminária |
| Luz | Sol, sombra e cor do céu ajustados | A, mais contraste de sombra no pé dos objetos | B, mais lâmpada que brilha, luz do fim da tarde e névoa leve ao longe |

- **O que entregar:**
  - uma imagem com A, B e C lado a lado e, embaixo, a cena de hoje para comparar;
  - cada modelo de dia, no fim da tarde e à noite;
  - um detalhe de perto da máquina, do piso e da cerca;
  - **uma cena que abre e em que se anda**, trocando entre hoje, A, B e C com uma tecla. Movimento e luz não se avaliam em foto.
- **Medir o peso:** quadros por segundo, tempo por quadro e triângulos de cada modelo, na cena e com 40 máquinas repetidas. A medida que vale é a do notebook do Pedro: deixar pronto um comando que mede e escreve o resultado.
- **Limites de partida, a confirmar medindo:** até 8 mil triângulos na máquina, uma textura dividida por todas as peças, poucas luzes com sombra e detalhe simples de longe.
- **Cuidados:** não trocar o modo de desenho do Godot (Compatibilidade) sem perguntar. Se um efeito não existir nele, dizer qual e usar outro caminho. Manter as cores e o estilo do jogo: é a mesma fazenda, mais bem acabada, e não um jogo realista.
- **É só teste:** nada entra no jogo até o Pedro escolher. Ele pode misturar, como a máquina do C com o piso do B.
- **Depois da escolha:** o acabamento vira padrão escrito em `producao/3d/README.md` e é aplicado por partes: máquinas, piso, cerca e resto. O que for escolhido no T6, no T7 e no T8 mantém a forma e recebe o acabamento novo.

### Q5: pronto para o Pedro escolher (31/12/2026)

- **Imagens:** `opcoes/Q5_1_cena.png` até `opcoes/Q5_5_cerca.png`.
- **Andar na cena:** `ACABAMENTO.bat`. Tab troca hoje, A, B e C. H troca dia, fim da tarde e noite.
- **Medir:** `MEDIR_ACABAMENTO.bat`, cerca de 1 minuto. Escreve em `peso.md`.
- **Como é feito:** `producao/3d/blender/acabamento.py` recebe uma peça pronta e devolve com o acabamento, com uma textura só para todas. Nada disso está no jogo.
- **Efeito que ficou de fora:** a sombra de contato calculada na tela. No lugar, a sombra dos encaixes vai gravada na peça.

## Repetidos: já estão pedidos

| Anotação | Já está em | O que acrescenta |
|---|---|---|
| Curva reta na esteira, saindo do galinheiro | T5 | Outro caso para conferir: `prints/1-curva-reta-no-galinheiro.png`, na **saída**. O print do T5 é na entrada do depósito |
