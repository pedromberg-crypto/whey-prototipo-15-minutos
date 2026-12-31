# Whey to a Billion: protótipo dos 15 minutos

Protótipo do começo do jogo, com formas simples. Serve para testar o ritmo, da primeira ordenha até a primeira ordenhadeira. Não tem som, não salva e não usa internet durante o jogo.

## Rodar no Windows

1. Clone este repositório.
2. Dê dois cliques em `JOGAR.bat`.

Na primeira vez ele baixa o Godot 4.7.2 do site oficial e prepara os modelos. Depois abre direto.

## Controles

- W A S D ou setas: andar. Shift: correr. Espaço: pular. Mouse: olhar.
- 1 balde, 2 caixa de whey, 3 carrinho, 4 corda. A roda do mouse também troca.
- Na vaca e na panela, alternar os botões esquerdo e direito: quanto mais rápido, mais rende.
- E: vender o que está na mão, abrir a loja, pôr leite na panela e pegar os potes.
- Corda na mão e E na vaca: levar para outro lugar. R gira, E põe, botão direito devolve.
- E, de frente para a porta da casa: entrar e sair.
- O mini mapa, no canto de baixo à direita, gira com o jogador. O N mostra o norte.
- O rodapé mostra os comandos de cada lugar.
- Esc: parar e ajustar a velocidade do mouse.

O tempo de cada compra fica em `%APPDATA%\Godot\app_userdata\Whey prototipo 15 minutos\testes`.

O código do protótipo está em `prototipo/`. O resto é a base da versão 0.32.0 do jogo.

## Levar para o jogo

Para quem programa: [`producao/README.md`](producao/README.md) diz o que mudou e tem o script que atualiza o protótipo dentro do jogo, passo a passo.

## Modelos 3D

Para quem modela: [`producao/3d/README.md`](producao/3d/README.md) é o pedido, com medidas, partes, cores e um conferidor.
