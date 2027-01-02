# Auditoria de Balanceamento — Elenco Completo (13 Heróis)

- **Data:** 01/01/2027 · **Commit de referência:** `56ef420` (`v0.0.23`)
- **Método:** leitura direta dos 13 arquivos `data/heroes/*.tres`. Nenhum número foi alterado; documento de apoio para os playtests presenciais (`M02-02` e `M06-01`).

## Tabela comparativa (Nível 1, sem itens ou talentos)

| Herói | Estilo | HP | Dano básico | Recarga (s) | DPS básico | Alcance (px) | Vel. (px/s) | Salto (px/s) | TTK vs 300 HP |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **Lycan** | Melee | 320 | 32 | 0,36 | **88,9** | 105 | 405 | 820 | 3,4 s |
| **Frank** | Melee | 460 | 64 | 0,82 | **78,0** | 120 | 250 | 825 | 3,8 s |
| **Jack** | Melee | 295 | 42 | 0,55 | **76,4** | 130 | **415** | 830 | 3,9 s |
| **Vesper** | Ranged | 250 | 18 | 0,24 | **75,0** | 217 | 315 | 810 | 4,0 s |
| **Cerberus** | Melee | 385 | 36 | 0,49 | **73,5** | 115 | 390 | 845 | 4,1 s |
| **Saci** | Ranged | 270 | 26 | 0,42 | 61,9 | 216 | 365 | 880 | 4,8 s |
| **Ankh** | Ranged | 290 | 27 | 0,46 | 58,7 | 217 | 310 | **910** | 5,1 s |
| **Phantom** | Ranged | 245 | 27 | 0,46 | 58,7 | 217 | 310 | 760 | 5,1 s |
| **Banshee** | Ranged | 245 | 21 | 0,44 | 47,7 | 217 | 325 | 800 | 6,3 s |
| **Yeti** | Melee | 435 | 34 | 0,72 | 47,2 | **78** | 340 | 800 | 6,4 s |
| **Boitatá** | Médio | 290 | 21 | 0,45 | 46,7 | 170 | 388 | 890 | 6,4 s |
| **Taurus** | Melee | **465** | 36 | 0,79 | 45,6 | 86 | 330 | **745** | 6,6 s |
| **Medusa** | Ranged | 265 | 23 | 0,58 | **39,7** | 217 | 370 | 885 | **7,6 s** |

## Pontos de atenção para o playtest (`M02-02` / `M06-01`)

1. **Medusa (Ranged Carry com menor DPS básico — `39,7`):** quase metade da Vesper (`75,0`). Validar em partida se o kit de veneno/petrificação compensa ou se a cadência (`0,58 s`) precisa baixar para ~`0,42–0,46 s`.
2. **Taurus vs Frank (Tanques/Bruisers):** ambos têm `~460 HP`, mas Frank entrega `78,0 DPS` com `120 px` de alcance enquanto Taurus tem `45,6 DPS` com `86 px` e o menor salto do elenco (`745 px/s`). Observar se Taurus sofre para acessar plataformas e trocar dano no início.
3. **Yeti (`78 px` de alcance melee):** menor alcance do jogo; verificar se consegue acertar creeps e rivais móveis sem ser *kited* facilmente.
4. **Lycan (`88,9 DPS` + `405 px/s`):** lidera em DPS puro antes mesmo dos buffs de E/Ult; monitorar risco de *snowball* em duelos 1×1.
5. **Teto global de alcance:** todos os 6 atiradores/magos longos respeitam exatamente o teto de `217 px` (`saci = 216 px`).
6. **Observação de pasta:** existe um arquivo `data/heroes/boitata_face.tres` (provável recurso de expressão/rosto) misturado na pasta de definições de heróis — apenas sinalizado para ciência do Codex.
