# Resultado dos testes

- **Versão:** 5b1360c da branch etapa-2, com mudanças ainda não guardadas
- **Quando:** 31/12/2026 12:44
- **Máquina:** 16 núcleos, 8 testes ao mesmo tempo
- **Resultado:** 14 de 14 passaram

| Teste | Resultado | Segundos | Observação |
|---|---|---|---|
| regras-fazenda-completa | passou | 19 |  |
| regras-fabrica | passou | 4 |  |
| regras-cento | passou | 6 |  |
| regras-exporta | passou | 9 |  |
| robo-ordenhadeira | passou | 67 |  |
| robo-fabrica | passou | 32 |  |
| robo-exporta | passou | 22 |  |
| janela-mouse | passou | 7 |  |
| janela-junta | passou | 31 |  |
| janela-cresce | passou | 17 |  |
| janela-espera | passou | 21 |  |
| janela-exporta | passou | 40 |  |
| janela-milho | passou | 51 |  |
| janela-fazenda-completa | passou | 29 |  |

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
Tempo: 32:33
Vendido: $ 49.016
Potes: 580
Potes por minuto: Leite 60, Ovos 63, Misturador 90, Caminhonete 97
[robo-fabrica]
Tempo: 36:07
Vendido: $ 55.785
Potes: 678
Potes por minuto: Leite 60, Ovos 63, Misturador 90, Caminhonete 97
[robo-exporta]
Tempo: 60:15
Vendido: $ 494.608
Potes: 4638
Potes por minuto: Leite 172, Ovos 173, Misturador 195, Caminhonete 193
[janela-espera]
CAMINHONETE motor true 41.4
CAMINHONETE cliente true 48.3
CAMINHONETE caminhonete2 true 96.6
CAMINHONETE caminhonete3 true 193.2
DOBRO true em 19.1 s, saindo 132 por minuto. Leite 16 ovos 2 palete 36
[janela-exporta]
PRONTO true
[janela-milho]
PRONTO true em 37 s, vale 21708 taxas { "Leite": 181.863561245748, "Ovos": 189.469185129179, "Misturador": 195.0, "Caminhonete": 193.170731707317 }
[janela-fazenda-completa]
CAMINHÕES bateram {  }
MUDOU (-31.3, 0.0, 9.5) para (-30.5, 0.0, 10.0) linhas 64 64 falta '' aviso Pronto, com as ligações junto
COM A ESTEIRA NA MÃO, ms por quadro 13.6013333333333
SEM, ms por quadro 11.4137666666667
```
