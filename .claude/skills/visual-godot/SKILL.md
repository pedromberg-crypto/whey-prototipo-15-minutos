---
name: visual-godot
description: Melhora o visual do jogo no Godot (céu, nuvens, gramado, água, materiais, brilhos, contornos, efeitos) usando os repositórios que o time escolheu, guardados em referencias/godot. Use quando pedirem para melhorar céu, piso, grama, terreno, material, shader ou efeito do protótipo.
---

# Visual do jogo com as referências do time

Os repositórios ficam em `referencias/godot/`. A pasta tem `.gdignore`: o Godot não importa nada dali, e o jogo não fica mais pesado. São material de consulta. Só entra no jogo o que for copiado de propósito.

| Pasta | Para quê | Licença |
|---|---|---|
| `sky3d/` | Céu: nuvens, sol, lua, estrelas e neblina que mudam com a hora | MIT. A foto da Via Láctea é CC BY 4.0 e exige crédito |
| `simple-grass-textured/` | Grama em volume, que reage a quem passa | MIT |
| `godot-shaders/` | Exemplos de shader: água, fogo, líquido, vento, contorno, brilho | MIT. Só os shaders estão aqui |

Ficaram de fora:

- **Terrain3D** (https://github.com/TokisanGames/Terrain3D): o terreno do jogo é plano, e a construção depende disso. Precisa também de um programa compilado para cada sistema.
- **Imagens e modelos do godot-shaders**: são CC BY-NC-SA, que proíbe uso comercial. Não copie para o jogo.

## Antes de mexer

1. Leia o que o jogo já tem. Em geral é melhor levar uma ideia ou um trecho do que instalar o plugin inteiro.
   - Céu: `prototipo/ceu_melhorado.gd` e `.gdshader`.
   - Gramado: `scripts/gramado.gd`, `gramado.gdshaderinc`, `planta.gdshader`, `chao.gdshader`.
   - Canos e esteiras: `prototipo/linha_3d.gd`, `correia.gdshader`, `liquido.gdshader`, `vidro.gdshader`.
2. O jogo usa o modo gráfico leve, `gl_compatibility`. Shader que lê profundidade ou a tela pode sair diferente ou não funcionar.
3. O estilo é de poucos polígonos e cores chapadas. Efeito realista destoa.

## Cuidados de cada um

- **Sky3D**: no modo leve, o README pede `Sky Contribution = 0.75` e `Fog Density = 0.01`. O shader desse modo é `SkyMaterial-Compat.gdshader`. O relógio do jogo é `Partida.hora()`: não deixe o `TimeOfDay` dele correr sozinho. Não pode haver dois `WorldEnvironment`.
- **SimpleGrassTextured**: a grama precisa sumir debaixo das máquinas, dos canos e das esteiras. Hoje quem faz isso é o gramado do jogo, pela lista `construido`. O plugin cria um autoload chamado `SimpleGrass`.
- **godot-shaders**: confira o cabeçalho de cada arquivo, e se ele pede uma textura que não veio.

## Para aplicar

1. Trabalhe em uma branch própria.
2. Copie só os arquivos usados para `prototipo/` ou `scripts/`, com um comentário de origem no topo. Guarde junto a licença MIT do autor.
3. Meça os quadros por segundo antes e depois, no mesmo lugar e na mesma hora do jogo. `prototipo/olhar.tscn` mostra os quadros.
4. Tire fotos de dia, no fim da tarde e à noite: `-- hora=12`, `-- hora=17.5`, `-- hora=22`.
5. Se usar a Via Láctea, ponha nos créditos: "The Milky Way panorama by ESO/S. Brunier, CC BY 4.0".
6. Suba a branch. A máquina da lógica puxa, valida e junta na `etapa-2`.
