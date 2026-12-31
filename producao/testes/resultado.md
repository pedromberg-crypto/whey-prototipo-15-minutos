# Resultado dos testes

- **Versão:** a etapa-2 (7d18a05) junta com a main (56a752a)
- **Quando:** 31/12/2026 21:19
- **Máquinas:** regras e robôs em 32 núcleos, sem placa de vídeo. Janelas em uma RTX 3060
- **Resultado:** o código compila, e 16 de 16 testes passaram
- **Rodaram todos os pedidos**

| Teste | Resultado | Segundos | Observação |
|---|---|---|---|
| regras-fazenda-completa | passou | 8 |  |
| regras-fabrica | passou | 2 |  |
| regras-cento | passou | 2 |  |
| regras-exporta | passou | 3 |  |
| robo-ordenhadeira | passou | 124 |  |
| robo-fabrica | passou | 39 |  |
| robo-exporta | passou | 16 |  |
| janela-mouse | passou | 8 |  |
| janela-junta | passou | 25 |  |
| janela-cresce | passou | 14 |  |
| janela-espera | passou | 18 |  |
| janela-exporta | passou | 32 |  |
| janela-milho | passou | 44 |  |
| janela-loja | passou | 15 |  |
| janela-loja-completa | passou | 14 |  |
| janela-fazenda-completa | passou | 23 |  |

## Números

```
[regras-fazenda-completa]
ok    Linha 1 saiu 45, previsto 45, $ 4.500 por minuto, segura o misturador
ok    Linha 2 saiu 75, previsto 75, $ 7.500 por minuto, segura o misturador
ok    Linha 3 saiu 110, previsto 110, $ 11.000 por minuto, segura o misturador
ok    Linha 4 saiu 153, previsto 153, $ 41.250 por minuto, segura a refinadora
ok    Linha 5 saiu 240, previsto 240, $ 65.032 por minuto, segura a envasadora
ok    Linha 6 saiu 60, previsto 60, $ 7.200 por minuto, segura a lavoura
ok    Linha 7 saiu 52, previsto 52, $ 8.320 por minuto, segura o tanque de peixes
ok    Linha 8 saiu 45, previsto 45, $ 6.750 por minuto, segura a lavoura
ok    Linha 1, valor do pote entrou 100, previsto 100
ok    Linha 2, valor do pote entrou 100, previsto 100
ok    Linha 3, valor do pote entrou 100, previsto 100
ok    Linha 4, valor do pote entrou 270, previsto 270
ok    Linha 5, valor do pote entrou 271, previsto 271
ok    Linha 6, valor do pote entrou 120, previsto 120
ok    Linha 7, valor do pote entrou 160, previsto 160
ok    Linha 8, valor do pote entrou 150, previsto 150
RUINS 0
[regras-fabrica]
RUINS 0
[regras-cento]
RUINS 0
[regras-exporta]
RUINS 0
[robo-ordenhadeira]
Tempo: 32:45
Vendido: $ 49.502
Potes: 611
Potes por minuto: Leite 60, Ovos 63, Misturador 90, Caminhonete 97
[robo-fabrica]
Tempo: 36:26
Vendido: $ 55.386
Potes: 676
Potes por minuto: Leite 60, Ovos 63, Misturador 90, Caminhonete 97
[robo-exporta]
Tempo: 60:15
Vendido: $ 493.576
Potes: 4638
Potes por minuto: Leite 172, Ovos 173, Misturador 195, Caminhonete 193
```
