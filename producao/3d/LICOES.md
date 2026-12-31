# Lições: erros que não se repetem

Leia antes de mexer em modelo, acabamento ou foto. Erro novo entra aqui no mesmo dia, com a causa e a trava que impede de voltar. Trava automática vale mais que lembrete.

## Como trabalhar

1. **O conferidor roda antes de olhar foto.** `blender -b --factory-startup -t 1 -P producao/3d/blender/confere_acabamento.py -- fabrica/prensa_3` compara o modelo novo com o original por raios e acusa FURO, COR, FORMA e ESCURO. São 35 máquinas em 3 segundos. Lote só é mostrado com tudo "ok".
2. **"Ok" não dispensa olhar.** Toda foto do lote é vista antes de ir para o Pedro. O conferidor não julga se ficou bonito, nem olha os enfeites novos: relógio e luminária são conferidos no olho.
3. **Defeito igual em duas peças tem uma causa só.** Achar a causa antes de ajustar número. No lote 1, tampo escuro, tina marrom e cilindro sumido eram o mesmo erro.
4. **Defeito que o conferidor não pegou vira regra nova nele**, não só conserto na peça.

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
