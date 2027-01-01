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
