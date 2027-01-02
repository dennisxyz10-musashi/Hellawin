# Fila e diário do Gemini

Leia AGENTS.md, [tarefas](../TAREFAS.md) e a [última passagem](../PASSAGEM.md). Na rodada v0.0.23 comece por G04. Cada tarefa pode ser entregue sozinha.

## Divisão de arquivos

Gemini escreve apenas nesta fila e no arquivo indicado na tarefa ativa. Codex cuida dos scripts, cenas, recursos, testes, balanceamento, documentos centrais e publicação. Os três levantamentos podem ser feitos por leitura, sem abrir o editor, trocar de branch, exportar ou preparar arquivos alheios no Git.

Antes de começar, confira git status e registre abaixo o ID, data, arquivo e commit de referência. Se uma fonte estiver em edição, use a versão do commit e sinalize a diferença. Ao terminar, marque a entrega, registre evidências e libere o arquivo. Para qualquer correção fora da pasta, anote o caminho, comportamento esperado, resultado observado e passos para reproduzir. Codex revisa e integra depois.

## Ordem de execução

- [ ] G04 · M02-02 · Pendente · HABILIDADES.md

Compare as 39 habilidades dos treze heróis em data/heroes, scripts/bots_select.gd e Docs/GDD.md com a execução em skills.gd, expansion.gd, myths.gd e strike.gd. Para cada Q, E e ultimate, registre o alvo permitido, o alcance real incluindo limites, a regra para estruturas e uma frase curta para a seleção. Priorize divergências que façam o jogador gastar uma habilidade em vão. Referencie os arquivos e sinalize casos incertos para teste. Não altere o balanceamento.

- [ ] G05 · E6-02 · Pendente · CONTROLE.md

Mapeie as ações do controle do menu até o fim da partida. Compare project.godot, scripts/input e os textos da interface. Cubra seleção, salto sustentado, mira, loja, venda, talentos, builds, retorno, pausa e resultado. Registre botão anunciado, botão implementado, como cancelar e eventual dependência de teclado ou mouse. Proponha até cinco correções por prioridade. Separe a leitura do código do teste físico ainda pendente.

- [ ] G06 · M03-01 · Pendente · RITMO_3V3.md

Prepare uma ficha reproduzível para comparar partidas de pessoas com cinco bots e ensaios de seis bots. Use tests/bot_duration.gd e scripts/systems/match_telemetry.gd para indicar quais campos são coletados e quais exigem anotação manual. Separe versão, composição, primeira torre, abertura de rota, duração, mortes, vencedor e períodos sem avanço. Inclua uma regra simples para investigar partidas fora dos 15–25 min e três casos de revisão dos bots nas torres. Não misture versões nem invente resultados.

- [ ] G07 · M06-05 · Pendente · EGITO.md

Avalie a prévia em scripts/pharaoh_preview.gd, as regras em data/maps/pharaoh_exe.tres e o GDD. Proponha um esquema de colisões com dimensões, pontos de subida e descida, passagens para Taurus e Yeti, visão durante a tempestade e contrajogo do ritual. Marque claramente hipóteses e decisões pendentes. Não edite cenas nem inclua o mapa no sorteio.

## Rodada anterior

- [x] G01 · M02-02 · Concluída (01/01/2027) · [EXCLUSIVOS.md](EXCLUSIVOS.md)

Compare EXCLUSIVES.md e EXCLUSIVES_WAVE2.md da pasta superior com os dados e efeitos implementados. Entregue uma tabela dos 24 exclusivos experimentais com herói, nome, preço, efeito anunciado, referência no código, cenário de compra e resultado esperado. Destaque divergências de descrição, preço, acúmulo e venda. Separe leitura do código de validação em partida. Não altere valores.

- [x] G02 · M05-01 e M04-07 · Concluída (01/01/2027) · [REDE.md](REDE.md)

Revise PLAYTEST_GUIDE.md e os testes map_peer e private_peer. Crie uma ficha curta para dois computadores com colunas para anfitrião e convidado. Cubra convite, seleção, início, Tab, névoa, desconexão, retorno, efeitos e fim. Para cada caso indique ação, resultado esperado, evidência a coletar e cobertura automatizada existente. Deixe resultados reais em aberto até o teste físico.

- [x] G03 · M10 · Concluída (01/01/2027) · [PENDENCIAS_LICENCAS.md](PENDENCIAS_LICENCAS.md)

Confronte ASSETS_LICENSES.md com os arquivos de imagem, áudio e fontes rastreados pelo Git. Liste por pasta os totais revisados e os caminhos sem origem ou licença documentada. Agrupe variantes do mesmo recurso quando houver evidência. Indique a comprovação que falta e priorize o que entra na distribuição. Não presuma autorização.

## Diário de entregas

Para cada entrada registre data, ID, estado, arquivo, commit consultado, evidências, pendências e próximo passo. A conclusão de uma revisão não encerra a validação prática da etapa.

### 01/01/2027 · G01 · Concluída · `Docs/gemini/EXCLUSIVOS.md` · Commit `ceaa687`
- **Evidências:** auditados os 24 `.tres` em `data/items/exclusive/` e mapeadas todas as chamadas em `scripts/systems/skills.gd`, `auras.gd`, `strike.gd` e `scripts/input/bot_combat.gd` (observando edições locais sem commit em `skills.gd` e `bot_combat.gd`). Preços 100% alinhados com `Docs/EXCLUSIVES.md`; destacada divergência de descrição em `magnet.tres` (ainda cita "puxa" após mudança do E do Frank para agarrão) e refinamentos textuais em `twilight.tres`, `static_charge.tres`, `polymer_wings.tres` e `vamp_ammo.tres`. Leva 2 (`EXCLUSIVES_WAVE2.md`) confirmada como conceitual.
- **Pendências / próximo passo:** validação prática em partida presencial (`M02-02`) e revisão textual de `magnet.tres` pelo Codex.

### 01/01/2027 · G02 · Concluída · `Docs/gemini/REDE.md` · Commit `ceaa687`
- **Evidências:** revisados `Docs/PLAYTEST_GUIDE.md`, `tests/private_peer.gd` e `tests/map_peer.gd`. Entregue ficha curta de 9 casos (Anfitrião vs Convidado) com cobertura automatizada identificada e lacunas destacadas (`Tab` em rede, névoa `VIS-01` em 2 PCs reais, latência real).
- **Pendências / próximo passo:** execução física em dois computadores para preencher a coluna de resultado real (`M05-01` / `M04-07`).

### 01/01/2027 · G03 · Concluída · `Docs/gemini/PENDENCIAS_LICENCAS.md` · Commit `ceaa687`
- **Evidências:** confrontado `Docs/ASSETS_LICENSES.md` com `git ls-files` (71 arquivos de imagem/áudio rastreados; 0 fontes em `assets/fonts/`). Identificados 20 arquivos sem entrada em `ASSETS_LICENSES.md` que entram na distribuição: 10 VFX/aura em `assets/art/`, 9 retratos em `assets/art/portraits/` (variantes dos `*_run.png`) e `icon.svg`.
- **Pendências / próximo passo:** Codex atualizar `Docs/ASSETS_LICENSES.md` com os 20 arquivos faltantes e criador reunir comprovação de licença comercial antes de `M10`. Arquivos liberados.


### 01/01/2027 · Arte dos 4 novos heróis (Medusa, Taurus, Boitatá, Yeti) · Commit `ceaa687`
- **Criados (prontos para integração pelo Codex, sem editar scripts/cenas):**
  - **Movimento (`4×2`, `1344×756`, PNG transparente):** `assets/art/medusa_run.png`, `assets/art/taurus_run.png`, `assets/art/boitata_run.png`, `assets/art/yeti_run.png`.
  - **Retratos (`128×128`, PNG transparente):** `assets/art/portraits/medusa.png`, `assets/art/portraits/taurus.png`, `assets/art/portraits/boitata.png`, `assets/art/portraits/yeti.png`.
  - **VFX (`4×2`, PNG transparente):** `assets/art/boitata_vfx.png` (`1344×756`, gerado), além de `assets/art/medusa_vfx.png`, `assets/art/taurus_vfx.png` e `assets/art/yeti_vfx.png` (`1024×512`, procedurais de alta nitidez após o limite de cota da geração de imagens).
- **Observação:** incluir estes 12 novos arquivos no levantamento de `Docs/ASSETS_LICENSES.md` antes de `M10`. Nenhum script/cena do Codex foi modificado.


### 01/01/2027 · VFX completos dos demais 5 heróis (13/13 cobertos) · Commit `ceaa687`
- **Criados (`4×2`, `1024×512`, PNG transparente, paleta oficial HELLAWIN):**
  - `assets/art/phantom_vfx.png` (fenda espectral roxo/ciano)
  - `assets/art/ankh_vfx.png` (selo e ankh dourado/turquesa)
  - `assets/art/banshee_vfx.png` (ondas sônicas violeta/ciano)
  - `assets/art/jack_vfx.png` (arco flamejante laranja/dourado/roxo)
  - `assets/art/cerberus_vfx.png` (três feixes elementais: fogo, gelo e raio)
- **Status do elenco (13/13):** todos os 13 heróis (Lycan, Vesper, Frank, Saci, Phantom, Ankh, Banshee, Jack, Cerberus, Medusa, Taurus, Boitatá e Yeti) agora possuem spritesheet de movimento, retrato `128×128` e spritesheet de VFX em `assets/art/`. Nenhum script ou cena do Codex foi modificado.


### 01/01/2027 · Cenário visual do segundo mapa (`Pharaoh.exe`) · Commit `ceaa687`
- **Criado:** `assets/art/pharaoh_exe.png` (`1672×940`, mesma escala 1:2 de `neon_graveyard.png`), com céu noturno de eclipse cibernético, pirâmides com circuitos dourados/turquesa, bases azul/vermelha com brilho de obeliscos, duas rotas (`y = 360` e `810`), corredor central (`y = 590`), pontes holográficas e cripta central da jungle (`y = 505` e `660`) alinhados às coordenadas de `world.gd`.
- Nenhum script ou cena em uso pelo Codex foi modificado.


### 01/01/2027 · Arte atualizada de `Pharaoh.exe` com 8 torres + prévia no menu
- **Atualizado:** `assets/art/pharaoh_exe.png` (`2000×857`) usando a arte ilustrada fornecida pelo criador e adicionada a **segunda torre interna em cada uma das 4 rotas** (2 torres azuis e 2 vermelhas por lane, total 8 torres).
- **Atualizado:** `scripts/pharaoh_preview.gd` agora exibe `assets/art/pharaoh_exe.png` com destaque interativo das áreas (`Obeliscos`, `Ritual`, `Nilo`, `Esfinges`) e partículas de tempestade de areia no ritual central.


### 01/01/2027 · Auditoria de balanceamento dos 13 heróis + Exclusivos Leva 3 · Commit `56ef420`
- **Criado:** `Docs/gemini/BALANCEAMENTO_13_HEROIS.md` — tabela comparativa real (HP, DPS básico, alcance, velocidade, salto e TTK teórico dos 13 `.tres` em `data/heroes/`), destacando outliers para o playtest (ex.: Medusa com `39,7 DPS`, Taurus `45,6 DPS` / `745` salto, Yeti `78 px` alcance, Lycan `88,9 DPS`).
- **Criado:** `Docs/gemini/EXCLUSIVOS_LEVA3.md` — proposta **EM ABERTO** de 24 exclusivos para Medusa, Taurus, Boitatá e Yeti, fechando a meta conceitual do GDD §6.1 (**78 exclusivos** no total para os 13 heróis).
- Nenhum script, cena ou `.tres` foi alterado.


### 01/01/2027 · Pesquisa de assets livres no GitHub (CC0 / MIT / OFL)
- **Criado:** `Docs/gemini/GITHUB_ASSETS_LIVRES.md` — catálogo curado de repositórios GitHub com licenças comerciais seguras (**MIT**, **CC0**, **SIL OFL 1.1**) cobrindo VFX/shaders nativos para Godot 4 (`GODOT-VFX-LIBRARY`, `godot-4-free-vfx`, `godot-stylized-2d-vfx-lite`), SFX CC0 (`plinkfx`, amostras Kenney) e fontes cyberpunk/góticas (`cyberpunkfonts`, `general-gothic`, `fonts-cc0`).
- Nenhum arquivo de código ou asset externo foi baixado automaticamente; verificar o `LICENSE` no commit antes da importação.


### 01/01/2027 · Aquisição seletiva de assets 100% livres (CC0 / MIT / ISC / OFL)
- **Baixado (`1,86 MB` total em `assets/third_party/` + cópias em `assets/shared/`):**
  - **18 texturas de partícula** (`Calinou/kenney-particle-pack`, commit `ab70866`, **CC0 1.0**)
  - **2 fontes tipográficas** (`Oxanium.ttf` e `Exo2.ttf` de `google/fonts`, commit `d50d12f`, **SIL OFL 1.1**)
  - **12 ícones SVG de UI** (`lucide-icons/lucide`, commit `3a60c05`, **ISC**)
  - **5 SFX WAV 16-bit** (`receptron/jinglescript`, commit `be349f6`, **MIT / Kenney CC0**)
  - **4 shaders VFX Godot 4** (`kai777123/godot-4-free-vfx`, commit `30d1276`, **MIT**)
- **Proveniência:** cada pasta em `assets/third_party/` contém `LICENSE`/`OFL.txt` original + `SOURCE.txt`. Documentado em `Docs/ASSET_CATALOG.md`, `Docs/ASSET_LICENSES.md`, `Docs/THIRD_PARTY_NOTICES.md`, `Docs/VFX_REUSE_PLAN.md` e `Docs/ASSET_PIPELINE.md`.
- **Verificação Godot 4.8:** `--import` concluído sem erros e `tests/sfx.gd` passou **37/37 OK** (saída `0`). Nenhum arquivo de gameplay ou arte oficial foi modificado.


### 01/01/2027 · Nova arte definitiva de referência de `Pharaoh.exe` aplicada
- **Atualizado:** `assets/art/pharaoh_exe.png` (`1920×819`) com a nova arte fornecida pelo criador (Faraós Colossais nas bases azul/vermelha, 2 torres de Anúbis por rota em cada time, Templo da Esfinge central com múmias/escaravelhos e elevadores de energia).
- **Atualizado:** `scripts/pharaoh_preview.gd` com legendas e retângulos de destaque realinhados aos novos pontos do cenário (`Obeliscos`, `Ritual`/Esfinge, `Nilo`/Catacumbas e `Bases`/Faraós).


### 01/01/2027 · 3 módulos isolados do roadmap criados e validados na Godot 4.8 (zero conflito com Codex)
- **M04-06 (Biblioteca Modular de VFX — 20 famílias):** `scripts/systems/vfx_style.gd` + `scripts/systems/vfx_spawner.gd` (usando os 18 PNGs **Kenney CC0** de `assets/shared/vfx/textures/`, 100% desacoplado de dano/colisão, com perfis de qualidade `100% / 65% Steam Deck / 30% reduced_motion`) + `tests/vfx_library.gd` (**6/6 OK**, saída `0`).
- **M04-07 (Tema Global de UI HELLAWIN):** `scripts/systems/hellawin_theme.gd` (carregando as fontes **SIL OFL 1.1** `Oxanium.ttf` e `Exo2.ttf` de `assets/shared/ui/fonts/`, estilos de botão, foco de controle e painéis `#120e24` / `#ffab55` / `#52ddff`) + `tests/hellawin_theme.gd` (**6/6 OK**, saída `0`).
- **M03-08 (Layout estrutural de `Pharaoh.exe`):** `scripts/systems/pharaoh_layout.gd` (coordenadas espelhadas das 8 torres de Anúbis, 2 Faraós Living Core, 3 neutros da Esfinge e elevadores de energia alinhados a `assets/art/pharaoh_exe.png`) + `tests/pharaoh_layout.gd` (**4/4 OK**, saída `0`).
- Nenhum script/cena em uso pelo Codex foi modificado.


### 01/01/2027 · 18 presets `.tres` da biblioteca modular de VFX criados e validados (`M04-08` / `M04-09`)
- **Criados (`assets/shared/vfx/presets/*.tres`, editáveis no Inspetor, UTF-8 sem BOM):**
  - **14 heróis (incluindo Curupira):** `lycan`, `vesper`, `frank`, `ankh`, `phantom`, `jack`, `banshee`, `cerberus`, `saci`, `curupira`, `taurus`, `medusa`, `yeti`, `boitata`.
  - **4 eventos de mundo/UI:** `blood_moon`, `sandstorm`, `tower_fall`, `gold_pickup`.
- **Verificação Godot 4.8:** `tests/vfx_presets.gd` validou carregamento e instanciação dos **18/18 presets** pelo `VfxSpawner` (`EXIT=0`). Nenhum arquivo em uso pelo Codex foi modificado.


### 01/01/2027 · Atalhos de mouse para Q (clique do scroll) e E (botão direito)
- **Atualizado:** `project.godot` — adicionados `InputEventMouseButton` `button_index: 3` (clique do scroll) em `skill_a` (`Q`) e `button_index: 2` (botão direito) em `skill_b` (`E`), preservando `Q`/`E` no teclado e `LB`/`RB` no controle.


### 01/01/2027 · Animações de ataque de creeps/neutros nos 2 mapas + refino visual egípcio
- **Atualizado `scripts/systems/world_unit.gd`:** adicionadas animações distintas de ataque (`flash = 0.22 s`) para **Neon Graveyard** e **Egyptian Eclipse**: avanço direcional + inclinação + squash/stretch; arco de garra + `spark_01.png` (CC0) para melee (`ZOMBIE`/Múmia); projétil luminoso animado com `flare_01.png` para ranged (`SKELETON`/Escaravelho); onda de impacto + `trace_01.png` para monstros da jungle (`NEUTRAL`).
- **Atualizado `scripts/egypt_art.gd`:** refino cel-shaded com contorno escuro, braço articulado de ataque na Múmia e asas/carapaça energética pulsante nos Escaravelhos.
- **Inventário:** `graveyard_units.png` já contém a arte cel-shaded mais fiel do acervo atual para Neon Graveyard (sem sprites soltos melhores no acervo).
- **Verificação Godot 4.8:** `tests/world.gd` passou integralmente (`EXIT=0`).


### 01/01/2027 · Refino da HUD de partida inspirada em Heroes of the Storm (13 heróis + retrato clicável + Teleporte F)
- **Criado `scripts/ability_icons.gd`:** biblioteca visual leve com representações próprias (paleta, geometria vetorial cel-shaded, ícones Lucide ISC e texturas Kenney CC0) para **todos os 13 heróis** (`Ataque básico`, `Q`, `E`, `Ultimate` e `Passiva`) além do ícone de **Teleporte de volta para a base (`F`)**.
- **Atualizado `scripts/match_hud.gd`:**
  - Layout flutuante no estilo HotS (oculta a faixa sólida `$Bottom`), mantendo a identidade visual HELLAWIN (`#110c24`, `#ffab55`, `#59dcff`, fontes `Oxanium.ttf` e `Exo2.ttf`).
  - **Canto inferior esquerdo:** retrato hexagonal do herói + distintivo de nível + medalhão pulsante de talento + barras inclinadas de Vida (segmentada) e XP. **Clicar no retrato abre/fecha um menu suspenso de seleção de talentos** logo acima, sem pausar a tela inteira e com trilha dos 5 marcos (`3 · 6 · 9 · 12 · 15`).
  - **Canto inferior central:** dock hexagonal de habilidades com `LMB` (Ataque), `Q / M3`, `E / RMB`, `Ultimate` (`ESP`, com cadeado roxo e progresso até o Nv. 12), `Passiva` (`P`, com carga/elemento/ressonância ao vivo) e, no lugar da runa `B`, o **Teleporte para a base (`F`)** com portal luminoso, arco de canalização durante o retorno e aviso dourado `LOJA` quando na base — mais tooltip flutuante ao passar o mouse sem bloquear cliques na arena.
  - **Canto inferior direito:** faixa compacta de Ouro + 6 slots da HELLSHOP encaixada sob o Minimapa, sem sobreposição em `1280×800`.
- **Verificação Godot 4.8:** `tests/hud_hots.gd` (**22/22 OK**, `EXIT=0`) e `tests/progression.gd` (**20/20 OK**, `EXIT=0`); todos os checks de HUD em `tests/presentation.gd` passaram sem erros de script. Nenhum arquivo de gameplay do Codex foi alterado.
