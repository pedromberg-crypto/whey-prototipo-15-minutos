# Segunda rodada: envasadora e fazenda completa

Pedidos do Pedro em 31/12/2026. Ficou guardada em uma máquina só até ele decidir, no mesmo dia, construir tudo em um lugar.

## 1. Envasadora
![](prints/01-envase-uma-entrada.png)

- **Pedido (31/12/2026):** todas as misturas entram por uma boca só. Não dá para saber quanto ela embala nem se está dando conta. Ter só uma não faz sentido. Falta informação nela e uma evolução.
- **No código:** o envase é instantâneo, sem limite (`Etapa2.envasar`). Só param a produção o palete cheio (32 potes, vezes a carroceria) e a caminhonete. Ela também não entra na conta do gargalo (`Linhas.taxas`). Misturadores e extratora usam a mesma entrada.
- **Documentado:** só no jogo original, 15 potes por minuto por embaladora, $ 4.500, e várias por fábrica. Para os níveis 2 a 5 existem os modelos `pecas/embaladora_2` a `embaladora_5`, sem números.
- **Proposta, sem aprovação:** limite por minuto e 5 níveis; mais de uma envasadora; duas entradas separadas, whey e hipercalórico; produção, limite e fila à vista; entrar na conta do gargalo.

## 2. Fazenda completa (partida de demonstração)

- **Pedido:** uma partida pronta, com tudo construído e ligado, da evolução mais simples à mais complexa, árvore de skills e dinheiro infinito, para ver a produção ao vivo e decidir o que mudar.
- **Já tem modelo e regra:** vaca, curral, galinheiro, receptor, depósito, misturador, lavoura, silo, moinho, extratora, envasadora, caminhonete, contêiner.
- **Tem modelo, falta regra:** painel.

## Andamento (31/12/2026)

- **Pronto, na fazenda completa:** níveis em todas as máquinas, envasadora com limite e duas entradas, ligações que acompanham a mudança, refinadora, encaixotadora, organizador, peixes, soja, amendoim, equipe e habilidades.
- **Falta:** levar para a partida normal, com mão livre, caixa e cesta, compra sem limite, lotes, preços e a loja B.

## Números propostos, sem aprovação

| Item | Proposta |
|---|---|
| Refinadora | 5 potes viram 4, que valem o dobro |
| Encaixotadora | o caminhão leva o dobro, e o pote vale 10% a mais |
| Organizador | o pote com ovo selecionado vale 15% a mais |
| Soja | 1 saca vira 2 potes de proteína, $ 120 cada |
| Amendoim | rende 1,5 vez o milho; cada saca vira 1 pasta de $ 150 |
| Peixe | cada um vira 1 ômega-3 de $ 200 e 1 colágeno de $ 120 |
| Tratador | +15% de leite e ovos, $ 200 por minuto |
| Agricultor | +20% na lavoura e nos peixes, $ 200 |
| Operador | +15% nas máquinas, $ 400 |
| Motorista | viagem de 12 para 9 segundos, $ 300 |

A capacidade de cada nível está em `TIPOS`, em `prototipo/maquinas.gd`.
