# Modelos da fábrica: lotes 3 a 7

São 76 modelos em `modelos/fazenda/fabrica/`. A lista, com medida, espaço no terreno e partes, está em [`itens_fabrica.json`](itens_fabrica.json). Para conferir: `python producao/3d/conferir_fabrica.py`. Para refazer: os scripts `lote3.py` a `lote7.py`, em `blender/`.

Seguem as mesmas regras de cor, material e eixo do [`README.md`](README.md). O número no fim do nome é o nível.

## Como encaixam

- **Entrada em +z, saída em -z**, como nas peças que já existem.
- **Esteira:** encosta na boca escura. Nas máquinas de 2 x 2 m ela fica em x -0,5. Na `lavoura` fica em x 2, e no `tanque`, em x -1,5.
- **Cano:** azul entra, amarelo sai. O `misturador` tem duas entradas e a `prensa` tem duas saídas, em x -0,5 e x 0,5.
- **Envasadora:** só o nível 1 é novo. Os níveis 2 a 5 podem usar `pecas/embaladora_2` a `embaladora_5`.
- **Galinheiro 2 a 5:** os 6 ovos ficam no mesmo lugar do `inicio/galinheiro`, que é o nível 1.

## Partes que o jogo mexe

| Parte | O que fazer |
|---|---|
| `lampada` | Trocar a cor do sinal, como nas peças atuais |
| `roda`, `roda_*`, `ventilador_*`, `rolo_*`, `tambor`, `pas`, `pedra`, `escova` | Girar no próprio eixo |
| `prensa`, `pistao`, `garra`, `ponte`, `ventosas`, `filme`, `rosca` | Subir e descer |
| `grao` | Trocar a cor conforme o que passa: milho, soja ou amendoim |
| `nivel`, no silo | Aumentar a escala em y conforme enche. A origem fica embaixo |
| `caixa_1` a `caixa_8`, no palete | Mostrar uma por vez |
| `aba_e` e `aba_d`, na caixa | Girar no eixo z para abrir, cerca de 115 graus |
| `porta_e` e `porta_d`, no contêiner | Girar no eixo y para abrir, cerca de 120 graus |
| `ficha_1` a `ficha_4`, no quadro de vagas | Uma por candidato |
| `ponteiro_1` a `ponteiro_3` e `luz_1` a `luz_6`, no painel | Girar o ponteiro no eixo z e trocar a cor da luz |

As plantas são modelos à parte (`plantas_milho`, `plantas_soja` e `plantas_amendoim`) e servem nos 5 níveis da lavoura, na mesma posição dela. Para crescer, aumente a escala da parte `corpo`: a origem fica na terra.

## Curral, a moradia da vaca

| Modelo | Espaço | Vacas no total | Vacas à vista |
|---|---|---|---|
| `curral_1`, baia individual | 3 x 3 m | 1 | 1 |
| `curral_2`, curral | 6 x 6 m | 10 | 4 |
| `curral_3`, curral grande | 8 x 8 m | 30 | 6 |
| `curral_4`, estábulo | 9 x 9 m | 70 | 8 |
| `curral_5`, galpão leiteiro | 10 x 10 m | 150 | 10 |

- **Vacas:** não fazem parte do modelo. `vacas_x_y_z_giro`, no JSON, diz onde pôr cada uma e quantos graus girar no eixo y.
- **Total:** a tábua verde embaixo do letreiro é lisa, para o jogo escrever o número. O meio dela está em `lugar_do_total`, virado para -z. O nível 1 não tem essa tábua.
- **Leite:** sai pelo cano amarelo em -z, em x 0 nos níveis 1 e 4 e em x -0,5 nos níveis 2, 3 e 5.
- **Nível 1:** vaca, cocho e saída ficam no mesmo lugar do `pecas/cercado_1`.
- **`racao` e `racao_*`:** baixar pela escala em y, como no cercado atual.
- **`telhado`:** é parte solta. Dá para esconder quando a câmera chega perto.
- **`porteira` e `porteira_*`:** giram no eixo y, com a dobradiça na origem.

## Depósito de ovos

`deposito_ovos_1` a `deposito_ovos_5`, em 2 x 2 m. Guarda os ovos entre o galinheiro e o misturador, e as bocas da esteira ficam no mesmo lugar das do `organizador`.

- **`ovos_1` a `ovos_4`:** um quarto cada, de baixo para cima. Mostre uma por vez conforme enche. Com as quatro escondidas, fica vazio.
- **Lados à vista:** os ovos aparecem em +x, o lado do letreiro, e em -z, o da saída. No nível 1 aparecem nos quatro lados. Do 2 ao 5, os outros dois lados são fechados.
- **Ovos da boca da esteira:** fazem parte do `corpo`, como no `organizador`, e aparecem mesmo com o depósito vazio.
- **Elevador do nível 5:** é fixo, faz parte do `corpo`.
