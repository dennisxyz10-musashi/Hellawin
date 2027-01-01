# G01 · Auditoria dos 24 Itens Exclusivos Experimentais (M02-02)

- **Data:** 01/01/2027 · **Commit de referência:** `ceaa687`
- **Aviso de edição local:** `scripts/systems/skills.gd` e `scripts/input/bot_combat.gd` tinham alterações locais sem commit no `git status` durante a leitura; os números de linha refletem o estado atual do workspace.
- **Escopo:** levantamento estático por leitura de código e `.tres` (não substitui validação em partida presencial). Nenhum valor foi alterado.
- **Leva 2 (`Docs/EXCLUSIVES_WAVE2.md`):** os 30 itens de Phantom, Ankh, Banshee, Jack e Cerberus permanecem apenas conceituais (**não implementados** em `data/items/exclusive/`).

## Tabela dos 24 exclusivos implementados (`data/items/exclusive/*.tres`)

| Herói | Nome | Preço | Efeito anunciado (`.tres`) | Referência no código | Cenário de compra e resultado esperado |
| --- | --- | ---: | --- | --- | --- |
| Lycan | Instinto Alfa | 600 | +15% de resistência a controle durante a ultimate. | `scripts/systems/skills.gd:L262` (`alpha`) | Comprar na base, ativar Ult (Nv.12) e sofrer CC; duração do controle reduzida em 15% adicional. |
| Lycan | Garras de Prata Negra | 550 | Savage Rush (Q) aplica +1 pulso extra de sangramento. | `scripts/systems/skills.gd:L168` (`black_claws`) | Comprar, acertar Q em alvo; sangramento aplica 1 tick adicional. |
| Lycan | Presas Sanguinárias | 550 | +10% de dreno extra contra alvos sangrando. | `scripts/systems/skills.gd:L296` (`bloody_fangs`) | Comprar, aplicar sangramento (Q) e causar dano; recupera +10% do dano efetivo. |
| Lycan | Coleira de Néon | 500 | Aumenta o raio da passiva de perseguição em +120 px. | `scripts/systems/skills.gd:L650` (`neon_collar`) | Comprar, ferir alvo e recuar além de 400 px; passiva ativa até +120 px mais longe. |
| Lycan | Fúria da Alcateia | 600 | Aura de velocidade de ataque da ultimate sobe de +10% para +18%. | `scripts/systems/auras.gd:L43` (`pack_fury`) | Comprar, ativar Ult perto de aliado; aliado recebe +18% AS em vez de +10%. |
| Lycan | Passo Lupino | 450 | Reduz recarga de Savage Rush (Q) em 1,2 s ao atingir herói. | `scripts/systems/skills.gd:L170` (`wolf_step`) | Comprar, acertar Q em herói/bot; recarga do Q reduz imediatamente em 1,2 s. |
| Vesper | Lança Carmesim | 550 | Q ganha +15% de dano por alvo perfurado além do primeiro. | `scripts/systems/skills.gd:L501` (`crimson_spear`) | Comprar, alinhar 2+ alvos e lançar Q; 2º alvo sofre +15% e 3º +30% de dano. |
| Vesper | Enxame Noturno | 600 | Ultimate amplia o raio de dreno em +45 px. | `scripts/systems/skills.gd:L541,L682,L736`; `bot_combat.gd:L90` (`night_swarm`) | Comprar, ativar Ult (Nv.12); área de dreno e VFX crescem +45 px. |
| Vesper | Asas de Polímero | 450 | Planeio 15% mais lento e +15% de controle aéreo. | `scripts/systems/skills.gd:L555` (`polymer_wings`) | Comprar, saltar e segurar salto; queda desacelera 15% e resposta aérea aumenta 15%. |
| Vesper | Pacto Estável | 500 | Reduz o custo de vida de Blood Pact (E) em 35%. | `scripts/systems/skills.gd:L337` (`stable_pact`) | Comprar e ativar E; custo cai de 35 HP para ~23 HP. |
| Vesper | Mira Crepuscular | 500 | +80 px além do limite dos ataques básicos. Torres ainda exigem entrar no alcance delas. | `scripts/systems/strike.gd:L30` (`twilight`) | Comprar e disparar autoataque; alcance estende +80 px, mas torre continua exigindo estar dentro de `tower_range`. |
| Vesper | Munição Vampírica | 550 | Abaixo de 50% de vida, drena mais 4% do dano básico. | `scripts/systems/skills.gd:L298` (`vamp_ammo`) | Comprar, ficar <50% HP e acertar autoataque; dreno aumenta +4%. |
| Frank | Chassi Blindado | 550 | +20% de vida máxima e +10% de resistência física. | `scripts/systems/skills.gd:L67,L96` (`chassis`) | Comprar; HP máximo sobe +20% e dano físico recebido cai 10%. |
| Frank | Impacto Pesado | 500 | Q reduz a armadura dos inimigos lançados em 15% por 3 s. | `scripts/systems/skills.gd:L482-L484` (`heavy_impact`) | Comprar, acertar Q e seguir com ataque; alvo sofre dano ampliado por 3 s. |
| Frank | Gancho Eletromagnético | 500 | E puxa alvos com +90 px de alcance. | `scripts/systems/skills.gd:L370`; `bot_combat.gd:L59` (`magnet`) | Comprar e usar E; alcance do agarrão sobe de 120 px para 210 px. |
| Frank | Manoplas Sísmicas | 600 | Ruptura Sísmica (Ult) aumenta a duração do snare em +0,7 s. | `scripts/systems/skills.gd:L445` (`seismic`) | Comprar e acertar Ult (Nv.12); snare passa de 2,0 s para 2,7 s. |
| Frank | Sobrecarga Estática | 600 | Receber dano causa 12 de dano mágico a inimigos em até 100 px. | `scripts/systems/skills.gd:L118-L122` (`static_charge`) | Comprar e sofrer dano perto de inimigo (≤100 px); inimigo recebe 12 de dano mágico. |
| Frank | Bobina de Tesla | 550 | Passiva carrega 30% mais rápido ao receber dano. | `scripts/systems/skills.gd:L115-L116` (`tesla`) | Comprar e receber dano; carga da passiva escala +30% mais rápido. |
| Saci | Ciclone Cortante | 600 | Hurricane (Ult) aumenta o slow final de 30% para 45%. | `scripts/systems/skills.gd:L593,L597` (`cutting_wind`) | Comprar, acertar Ult e aguardar extinguir; slow final aplicado sobe para 45%. |
| Saci | Gorro Cibernético | 550 | Twister (Q) ganha +0,4 s de atordoamento. | `scripts/systems/skills.gd:L325` (`cyber_cap`) | Comprar e acertar Q; atordoamento aumenta +0,4 s. |
| Saci | Rajada Dupla | 550 | Ataque carregado pela passiva ignora 20% da resistência física. | `scripts/systems/skills.gd:L248` (`double_gust`) | Comprar, carregar passiva andando e acertar alvo com armadura; ignora 20% da resistência física. |
| Saci | Fuga do Vento | 500 | Reduz recarga de Q e E em 15%. | `scripts/systems/skills.gd:L419` (`escape`) | Comprar e usar Q/E; recarga reduz em 15% (respeitando `cooldown_cap`). |
| Saci | Sopro Veloz | 450 | Passiva carrega em 200 px percorridos (em vez de 300 px). | `scripts/systems/skills.gd:L634` (`fast_breath`) | Comprar e caminhar; passiva completa em 200 px. |
| Saci | Redemoinho Turbo | 500 | Wind Rider (E) dura +1 s e concede +15% de velocidade extra. | `scripts/systems/skills.gd:L510,L637` (`turbo`) | Comprar e ativar E; duração passa de 3 s para 4 s e bônus de velocidade sobe +15%. |

## Divergências, acúmulo e venda

1. **Descrição desatualizada (`magnet.tres`):** o `.tres` ainda diz *"E puxa alvos com +90 px de alcance"*, mas o `E` do Frank foi alterado para agarrão + choque de 2 s + arremesso (`E2-05`). Sugestão para o Codex: atualizar o texto para *"Magnetic Grip (E) ganha +90 px de alcance"*.
2. **Diferenças entre `EXCLUSIVES.md` e `.tres`:**
   - `twilight.tres`: `EXCLUSIVES.md` diz apenas *"+80 px de alcance nos ataques básicos"*; o `.tres` detalha a exceção `E2-07` e a restrição contra torres.
   - `static_charge.tres`: `EXCLUSIVES.md` diz *"muito próximos"*; o `.tres` fixa `100 px`.
   - `polymer_wings.tres`: `EXCLUSIVES.md` não especifica percentual do planeio; o `.tres` fixa `15%`.
   - `vamp_ammo.tres`: ortografia corrigida no `.tres` (*Vampírica* vs *Vampirica* no doc).
3. **Preços:** todos os 24 preços nos `.tres` coincidem 100% com `Docs/EXCLUSIVES.md`.
4. **Acúmulo e venda:** exclusivos ocupam os mesmos 6 espaços compartilhados sem duplicatas; ficam inativos ao trocar de herói; revenda segue a regra global de `50% / 25% / 15%` (arredondado para baixo) sem zerar o contador ao recomprar.

## Separação de validação

- **Verificado por leitura estática:** existência dos 24 `.tres`, preços, fórmulas e pontos de chamada no código.
- **Pendente de validação em partida real (`M02-02`):** sensação de equilíbrio, impacto no TTK, sinergia com itens universais e testes presenciais 3v3.
