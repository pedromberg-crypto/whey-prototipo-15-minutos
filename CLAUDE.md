# Whey to a Billion, protótipo: como se trabalha aqui

Leia antes de mexer. Vale desde 31/12/2026.

## Quem faz o quê

| Máquina | Papel |
|---|---|
| **Oficina** (a mais forte) | Tudo é construído, juntado e testado aqui: regra, visual, modelos e documentos |
| **Mesa de teste** (a do Pedro) | Só baixa a `etapa-2`, abre o jogo e o Pedro valida jogando. Não altera código |

- **Um lugar só:** tudo vai para a branch `etapa-2`. Branch separada só para experiência, e a oficina mesma junta de volta.
- **Só sobe o que passou.** Rode `TESTAR.bat -Mudou`: ele roda só os testes do que mudou, como o Pedro pediu em 31/12/2026. Antes de juntar na `main`, rode `TESTAR.bat` inteiro. Com tudo passando, faça commit do código junto com `producao/testes/resultado.md` e dê push na `etapa-2`.
- **Se um teste falhar,** conserte antes de subir. Nunca apague nem afrouxe um teste para ele passar. Se a regra mudou de propósito, mude o teste e diga isso no commit.
- **Push recusado:** outra pessoa subiu antes. Busque, junte, rode os testes de novo e só então suba. Nunca force.
- **Avise o Pedro** quando houver algo pronto para jogar: o que mudou, em poucas linhas. Não diga o que testar: ele quer descobrir jogando.

## Testar

`.\TESTAR.bat` roda 16 testes em paralelo, em cerca de 1 min 15 s, e escreve `producao/testes/resultado.md`. Registros e fotos ficam em `producao/testes/saida/`, fora do Git.

- `.\TESTAR.bat -Mudou` compara com o que está no GitHub. Arquivo usado por todos, como `jogo.gd` e `linhas.gd`, roda tudo. Só imagem, texto ou cena de prova, apenas confere se o código compila. A lista está em `prototipo/testar.ps1`: arquivo novo de um assunto só entra nela.
- Só uma parte: `.\TESTAR.bat -So janela` ou `-So regras-fazenda`.
- Mais testes ao mesmo tempo: `.\TESTAR.bat -Juntos 12 -Janelas 5`. O normal é 8 e 4. As janelas usam a placa de vídeo; com muitas, os tempos por quadro deixam de valer.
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
| `prototipo/lampadas.gd` | A cor da lâmpada de cada máquina, em 5 passos, e o elo aberto de quem está sem ligação. Card e mapa usam `cor(q)` |
| `prototipo/telas.gd` | O que aparece na tela durante o jogo |
| `prototipo/loja.gd` | A loja: uma prateleira por vez, com até 5 máquinas (`POR_TELA`), e páginas Máquinas e Ferramentas. As fotos vêm de `icones.tscn -- so=loja` |
| `prototipo/painel_mao.gd` | A lista das 8 ferramentas e o que está na mão |
| `prototipo/previa_mudar.gd` | A prévia das linhas quando uma construção muda de lugar. A conta é de `linhas.gd` (`comecar`, `avancar`, `aplicar`) |
| `producao/3d/LICOES.md` | **Ler antes de mexer em modelo ou acabamento:** os erros que já aconteceram e a trava de cada um |
| `producao/3d/FABRICA.md` | Os modelos: medidas, bocas e partes que se mexem |

- Os nomes `Planta`, `Praca` e outros já existem em `scripts/`, que é a base do jogo. Não repita `class_name`.
- Os scripts rodados com `--script` não podem citar as classes do jogo direto. Use o objeto (`pl.EQUIPE`, e não `Maquinas.EQUIPE`).
- Máquina nova: linha em `TIPOS`, `PRECISA`, `MANDA`, `ORDEM` e `LIGA_N`, o que ela faz em `_trabalhar` e a parte dela em `previsto`. O teste compara o previsto com o que saiu.

## Onde estamos

**Pronto, esperando o Pedro jogar:**

- A fazenda completa (botão na tela inicial), com dinheiro livre: 8 linhas, níveis 1 a 5 em todas as máquinas, refinadora, encaixotadora, organizador de ovos, soja, amendoim, peixes, equipe (tecla J) e 12 habilidades (tecla K). Na partida normal nada disso entrou ainda.
- O pente fino 1 inteiro, V1 a V5, na partida normal e na fazenda completa: a loja, uma prateleira por vez, as ferramentas de 4 níveis, a mão livre com as 8 teclas e a prévia de mudar construção com as linhas junto. Ver `producao/pente-fino-1/LIGAR.md`.

**Próximos passos, nesta ordem:**

1. A terceira rodada: `producao/terceira-rodada/README.md`. T4 e T5 estão no jogo. Os outros esperam a escolha dos modelos.
2. Na partida normal: compra sem limite, lotes e preços (R4 a R6). A loja já é a nova. Falta a regra.
3. Envasadora com limite e duas entradas na partida normal. Ver `producao/segunda-rodada/README.md`.

**Espera decisão do Pedro:** a cerca deve segurar o jogador? Como dividir diamantes e conquistas? O equilíbrio da etapa de exportação. Quando juntar na `main`.
