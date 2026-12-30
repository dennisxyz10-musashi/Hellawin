# HELLAWIN | Registro de decisões

Base de 30/12/2026 conforme [GDD v1.0](GDD.md). Este índice destaca decisões que afetam o protótipo. O GDD integral conserva as ressalvas de cada regra.

| Estado | Regra ou hipótese | Impacto e verificação |
| --- | --- | --- |
| Aprovado | Alvo 3v3, duas rotas, colisão total e saltos distintos | MOV-01, MOV-02 e COL-01. O protótipo com quatro heróis ainda não valida 3v3. |
| Aprovado | Mira livre, sem mana, duas habilidades, passiva, ataque e salto independente | COM-01. Os dois tornados do Saci são ideias aprovadas. |
| Aprovado | Nível coletivo, escolhas em 3/6/9/15 e uma ultimate automática no 12 | XP-01 e LVL-01 |
| Aprovado | Contribuição, 30% para cada outro aliado e bônus individual de 5% pelo último golpe certeiro | GOLD-01 a GOLD-03. Preservar condições do capítulo 6. |
| Aprovado | Visão por zona, prioridade das torres e acesso ao boss após limpar uma rota | VIS-01, TWR-01 e CORE-01 |
| Experimental | Kits propostos, crescimento linear de 2%, tempo de combate de 3–8 s e fórmula defensiva do boss | Medir separadamente e permitir ajustes. |
| Experimental | Excluir bônus de último golpe da divisão e priorizar contribuição próxima em conflito com torre | Conferir exemplos do capítulo 6 antes de fechar GOLD-01 e GOLD-02. |

## Escolhas técnicas reversíveis desta preparação

Em 30/12/2026 foi preservada a grafia Docs do disco. O arquivo .gdignore evita importar as ilustrações como recursos do jogo. Uma cena Main vazia permite testar F5 sem criar regras. Nenhuma decisão de design mudou.

## Pendências do capítulo 16.1

| Área | Questão a resolver antes de fechar implementação |
| --- | --- |
| Combate | TTK por classe, dano/defesa, ataque básico especial, CC consecutivos, diferenças root/snare, freeze, blind, projétil/terreno, friendly fire, imunidades. |
| Física / input | Parâmetros reais de salto e velocidade, mira assistida, câmera/split-screen, colisão com creeps, empurrões, hitboxes, acesso de pesados. |
| XP / Gold | Raio, janela, mérito, empate, suporte, último golpe distante, drop por torre com participação próxima, expiração/pickup, bônus 5% e arredondamento, XP por fonte, renda passiva. |
| Comeback / nível | Critério de déficit, teto e momento de aplicação, linear/composto, atributos escaláveis, pontos/talentos reversíveis, respawn teto. |
| Loja | Slots, preços, upgrades, venda e local de compra. Definir 20 universais + 6 por herói sem fixar catálogo hipotético. |
| Torres / boss | Contagem final, buffs da segunda torre, direção e duração de aggro, barreira/projétil aliado, fórmula de defesa do boss, regen, fases, invocações. |
| Mapas | Tamanho, intervalo de onda, objetivo do mapa, evento Blood Moon, aviso, duração e efeitos. |
| Elenco / comercial | Kit final/valores e talentos por herói, roster comercial, seleção/ban, lore, música, monetização, marca e licenças. |
| Produção | Co-op local/online, bots futuros, hardware-alvo, testes Steam Deck, versionamento, servidor e publicação. |

Cada resolução futura deve indicar data, aprovação do criador, regra anterior, nova regra, impacto e teste associado.
