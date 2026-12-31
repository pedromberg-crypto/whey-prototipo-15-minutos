# Resultado dos testes

- **Versão:** 8ae554a da branch etapa-2, com mudanças ainda não guardadas
- **Quando:** 31/12/2026 14:29
- **Máquina:** 16 núcleos, 8 testes ao mesmo tempo
- **Resultado:** o código compila, e 16 de 16 testes passaram
- **Rodaram todos os pedidos**

| Teste | Resultado | Segundos | Observação |
|---|---|---|---|
| regras-fazenda-completa | passou | 22 |  |
| regras-fabrica | passou | 5 |  |
| regras-cento | passou | 6 |  |
| regras-exporta | passou | 7 |  |
| robo-ordenhadeira | passou | 76 |  |
| robo-fabrica | passou | 35 |  |
| robo-exporta | passou | 21 |  |
| janela-mouse | passou | 7 |  |
| janela-junta | passou | 28 |  |
| janela-cresce | passou | 15 |  |
| janela-espera | passou | 23 |  |
| janela-exporta | passou | 47 |  |
| janela-milho | passou | 55 |  |
| janela-loja | passou | 18 |  |
| janela-loja-completa | passou | 18 |  |
| janela-fazenda-completa | passou | 31 |  |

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
Tempo: 32:25
Vendido: $ 49.450
Potes: 595
Potes por minuto: Leite 60, Ovos 63, Misturador 90, Caminhonete 97
[robo-fabrica]
Tempo: 36:07
Vendido: $ 55.402
Potes: 678
Potes por minuto: Leite 60, Ovos 63, Misturador 90, Caminhonete 97
[robo-exporta]
Tempo: 60:15
Vendido: $ 493.576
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
[janela-loja]
a conta da prévia aos poucos: 25 imagens, no máximo 10.108 ms em cada uma
PRÉVIA deposito em (-10.0, 0.0, -21.5) cabe true A esteira do depósito até o misturador não tem caminho daqui
PRÉVIA receptor em (-2.0, 0.0, -19.5) cabe true custo 1040.0 ["Leite +7 m $ 0 ", "Leite +19 m $ 0 ", "Leite +5 m $ 40 ", "Leite +7 m $ 1040 ", "Leite +0 m $ 400 ", "Leite -11 m $ -440 "]
a conta da prévia levou até 133.323 ms
PRÉVIA deposito em (-7.0, 0.0, -29.5) cabe false custo -400.0 ["Ovos +3 m $ 0 ", "Ovos +9 m $ 0 ", "Ovos -5 m $ -200 ", "Ovos +0 m $ -80 ", "Ovos -5 m $ -120 "]
PRÉVIA deposito em (-6.0, 0.0, -25.5) cabe false custo -680.0 ["Ovos +0 m $ 0 O depósito fecha o caminho", "Ovos +14 m $ 0 ", "Ovos -12 m $ -200 ", "Ovos +9 m $ -480 ", "Ovos +0 m $ 0 O depósito fecha o caminho"]
PRÉVIA deposito em (-12.0, 0.0, -29.5) cabe false custo -1760.0 ["Ovos -10 m $ 0 ", "Ovos +10 m $ 0 ", "Ovos -4 m $ -200 ", "Ovos -9 m $ -480 ", "Ovos -18 m $ -1080 "]
PRÉVIA deposito em (-9.0, 0.0, -33.5) cabe true custo -1440.0 ["Ovos -3 m $ 0 ", "Ovos +3 m $ 0 ", "Ovos -3 m $ -200 ", "Ovos -7 m $ -480 ", "Ovos -11 m $ -760 "]
a conta da prévia levou até 1486.307 ms
[janela-loja-completa]
PRÉVIA misturador#5 em (-33.0, 0.0, 3.0) cabe true custo 0.0 ["Leite +1 m $ 0 ", "Ovos -2 m $ 0 ", "Whey +2 m $ 0 "]
PRÉVIA misturador#5 em (-37.0, 0.0, 3.0) cabe true custo 0.0 ["Leite -3 m $ 0 ", "Ovos +2 m $ 0 ", "Whey +3 m $ 0 "]
PRÉVIA misturador#5 em (-34.0, 0.0, 2.0) cabe true custo 0.0 ["Leite +1 m $ 0 ", "Ovos +0 m $ 0 ", "Whey +0 m $ 0 "]
a conta da prévia levou até 71.113 ms
[janela-fazenda-completa]
CAMINHÕES bateram {  }
MUDOU (-31.3, 0.0, 9.5) para (-30.5, 0.0, 10.0) linhas 64 64 falta '' aviso Pronto: agora fica aqui, com as ligações junto
COM A ESTEIRA NA MÃO, ms por quadro 14.5384833333333
SEM, ms por quadro 12.3077166666667
```
