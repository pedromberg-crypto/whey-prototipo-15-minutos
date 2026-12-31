# Whey to a Billion, protótipo: como se trabalha aqui

Leia antes de mexer. Vale desde 31/12/2026.

## Quem faz o quê

| Máquina | Papel |
|---|---|
| **Oficina** (a mais forte) | Tudo é construído, juntado e testado aqui: regra, visual, modelos e documentos |
| **Mesa de teste** (a do Pedro) | Só baixa a `etapa-2`, abre o jogo e o Pedro valida jogando. Não altera código |

- **Um lugar só:** tudo vai para a branch `etapa-2`. Branch separada só para experiência, e a oficina mesma junta de volta.
- **Só sobe o que passou.** Rode o `TESTAR.bat`. Com tudo passando, faça commit do código junto com `producao/testes/resultado.md` e dê push na `etapa-2`.
- **Se um teste falhar,** conserte antes de subir. Nunca apague nem afrouxe um teste para ele passar. Se a regra mudou de propósito, mude o teste e diga isso no commit.
- **Push recusado:** outra pessoa subiu antes. Busque, junte, rode os testes de novo e só então suba. Nunca force.
- **Avise o Pedro** quando houver algo pronto para jogar: o que mudou, em poucas linhas. Não diga o que testar: ele quer descobrir jogando.

## Testar

`.\TESTAR.bat` roda 14 testes em paralelo e escreve `producao/testes/resultado.md`. Registros e fotos ficam em `producao/testes/saida/`, fora do Git.

- Só uma parte: `.\TESTAR.bat -So janela` ou `-So regras-fazenda`.
- Mais testes ao mesmo tempo: `.\TESTAR.bat -Juntos 12 -Janelas 3`. As janelas usam a placa de vídeo; com muitas, os tempos por quadro deixam de valer.
- Os testes `janela-*` abrem o jogo de verdade por um tempo. Olhe as fotos de `saida/fotos`: teste que passa não garante que ficou bonito.
- Enquanto as janelas do teste estiverem abertas, não clique nelas nem minimize: minimizada, a janela pode não desenhar, e o teste trava.

| Grupo | O que confere |
|---|---|
| `regras-*` | A conta da fábrica, sem janela. `RUINS 0` é o certo |
| `robo-*` | Um robô joga a partida normal até a meta. Compare o `Tempo` com o resultado anterior |
| `janela-*` | Mouse, teclado, ligações e telas, com fotos |

Item novo entra com o teste dele. Se for uma etapa nova, crie também um ponto de partida em `PARTIDAS` (`prototipo/jogo.gd`): o Pedro não quer jogar o começo de novo.

## Regras do Pedro

- **Pedido visual:** sempre 3 modelos bem diferentes e todos bons, lado a lado em uma imagem. Ele escolhe um, e só o escolhido entra no jogo.
- **Menos poluição na tela:** letras pequenas, poucos textos, estilo "Campo livre" (`prototipo/campo.gd`).
- **Número sem aprovação** aparece no jogo como "(número proposto)".
- **Textos** em português simples, sem palavra técnica, para quem não programa.
- **A `main`** só recebe a `etapa-2` quando ele autorizar.
- O repositório é público: nada de senha nem de dado pessoal.

## Onde está cada coisa

| Arquivo | O que é |
|---|---|
| `prototipo/jogo.gd` | A partida: jogador, compras, passo do jogo |
| `prototipo/linhas.gd` | Canos e esteiras: portas, rotas, desenho, e as linhas que acompanham a máquina que muda de lugar |
| `prototipo/maquinas.gd` | As construções numeradas (`misturador#3`): níveis, estoque, limite, equipe, habilidades e a conta prevista |
| `prototipo/completa.gd` | A fazenda completa, com 8 linhas de produção |
| `prototipo/telas.gd` | Tudo o que aparece na tela |
| `producao/3d/FABRICA.md` | Os modelos: medidas, bocas e partes que se mexem |

- Os nomes `Planta`, `Praca` e outros já existem em `scripts/`, que é a base do jogo. Não repita `class_name`.
- Os scripts rodados com `--script` não podem citar as classes do jogo direto. Use o objeto (`pl.EQUIPE`, e não `Maquinas.EQUIPE`).
- Máquina nova: linha em `TIPOS`, `PRECISA`, `MANDA`, `ORDEM` e `LIGA_N`, o que ela faz em `_trabalhar` e a parte dela em `previsto`. O teste compara o previsto com o que saiu.

## Onde estamos

**Pronto, esperando o Pedro jogar:** a fazenda completa (botão na tela inicial), com dinheiro livre. Tem 8 linhas, níveis 1 a 5 em todas as máquinas, refinadora, encaixotadora, organizador de ovos, soja, amendoim, peixes, equipe (tecla J) e 12 habilidades (tecla K). Na partida normal nada disso entrou ainda.

**Próximos passos, nesta ordem:**

1. ~~Juntar a `pente-fino-visual` (V2 a V5) e a `main` (sons).~~ Feito em 31/12/2026. Os modelos escolhidos no V2, V4 e V5 estão prontos, mas não ligados: ver `producao/pente-fino-1/LIGAR.md`.
2. O que o Pedro mandar ajustar depois de jogar a fazenda completa.
3. Ligar no jogo V2, V4 e V5, junto com as regras deles, R1 a R3: linhas que acompanham na partida normal, mão livre, caixa e cesta com 4 níveis. `Linhas.acompanhar` já faz o R1 na fazenda completa. Ver `producao/pente-fino-1/README.md`.
4. Catálogo único, compra sem limite, lotes e preços (R4 a R6), com a loja **B, A prateleira**. O modelo está em `prototipo/opcoes_loja/loja_b.gd`. Só depois dos ajustes do item 2.
5. Envasadora com limite e duas entradas na partida normal. Ver `producao/segunda-rodada/README.md`.

**Espera decisão do Pedro:** a cerca deve segurar o jogador? Como dividir diamantes e conquistas? O equilíbrio da etapa de exportação. Quando juntar na `main`.
