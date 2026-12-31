# HELLAWIN | Tarefas compartilhadas

[Roadmap](ROADMAP.md) · [Diário e mensagens](PASSAGEM.md) · [Histórico](CHANGELOG.md)

**Retomada da v0.0.9** — E5-02 e E6-02 aguardam teste presencial/controle físico. M03-03 (Blood Moon), M04-03 (sprites de Lycan/Frank/Vesper/Saci + escala de torres/Coveiro + dano contra creeps), M05-03 (InputFrame) e M05-04 (NetSession + filtro VIS-01 + reconexão) implementadas por Gemini e aguardando validação na Godot 4.8. Codex em andamento em E2-04, M03-04, M05-03 a M05-07, scripts de apresentação e bots, testes, Docs e exportação.

## Como atualizar

1. Confira o pedido atual, o diário e o Git. Use o ID existente ou crie o próximo número da etapa. Se houver outro agente trabalhando nos mesmos arquivos, coordene a divisão pelo diário antes de editar.
2. Ao assumir, mantenha [ ] e escreva na linha o estado, agente, data e arquivos em uso. Estados possíveis incluem pendente, em andamento, em validação e bloqueada. Em caso de bloqueio, registre o motivo e o que falta.
3. Marque [x] quando o resultado atender ao critério e houver evidência no diário. Libere os arquivos ao parar. Só marque a etapa no roadmap se todas as suas tarefas estiverem concluídas. Se houver regressão, reabra a tarefa e a etapa.
4. Atualize a retomada e acrescente uma mensagem no diário. A lista é a referência do estado de cada tarefa. O roadmap resume as etapas. Os arquivos precisam estar na mesma pasta de trabalho ou sincronizados entre cópias.

## Protótipo local

- [x] E2-03 · Codex · Q perfurante do Lycan com limite de alcance.
- [ ] E2-04 · Em validação · Gemini · Ult do Saci revisada: tornado médio direcional com dano leve, empurrão na direção lançada e slow de 30% ao se extinguir (`saci.tres`, `skills.gd`, `training_target.gd`). MSG-011.
- [x] E4-03 · Codex · Seleção da loja preservada ao passar o mouse.

- [x] E0-01 · Codex · Godot 4.8 abre o projeto e o histórico identifica 015c183.
- [x] E1-01 · Codex · W/↑ sobe e S/↓ desce nas passagens. Plataformas móveis transportam o herói.
- [x] E2-01 · Codex · Lycan, Vesper, Frank e Saci têm ataques, habilidades, recargas e ultimate.
- [x] E2-02 · Codex · Resistência, dreno e aura do Lycan. Dano de ultimate bloqueado por padrão em estruturas.
- [x] E3-01 · Codex · Duas rotas com oito torres, proteção por alcance, ondas, barreiras e vitória contra o Coveiro.
- [x] E3-02 · Codex · Pontes com névoa e três neutros com recompensas e retorno próprios.
- [x] E4-01 · Codex · XP, Gold, talentos e progressão até nível 15.
- [x] E4-02 · Codex · Retorno por F, cura progressiva, loja restrita à base e [20 itens](ITEMS.md) com compra e revenda.
- [x] E5-01 · Codex · Menu, nome e vida, F3, loja ilustrada e duelo com entradas separadas.
- [ ] E5-02 · Em validação · Duas pessoas devem escolher heróis, confirmar com W e A, jogar até o resultado e reiniciar sem interferência entre os comandos.
- [x] E6-01 · Codex · Capturas na Godot, exportação Windows e inicialização do executável.
- [ ] E6-02 · Pendente · Testar no executável com controle físico. Conferir mira, descida, View, navegação, cancelamento de venda e retorno ao jogo.
- [x] E6-03 · Codex · Roadmap, tarefas e diário ligados aos arquivos de instruções dos dois agentes.

- [x] E5-03 · Codex · Reinício e confirmação simulados.
- [x] E6-04 · Codex · Verificar fluxo da loja com controle simulado.

## Evolução

- [x] M02-03 · Codex · Escolha de heróis sem repetição no laboratório 3v3.
- [x] M03-02 · Codex · Resumo e duração de Neon Graveyard.
- [x] M04-02 · Codex · Medição gráfica local reproduzível.

- [x] M02-01 · Codex · Phantom e Ankh experimentais e arena local com seis confirmações simuladas.
- [ ] M02-02 · Pendente · Validar kits e 3v3 presencial. Definir efeitos e preços dos exclusivos com o criador antes de ativar ofertas.
- [x] M02-04 · Gemini · Proposta de 24 itens exclusivos (6 por herói inicial) em [EXCLUSIVES.md](EXCLUSIVES.md) para aprovação do criador. MSG-012.
- [ ] M03-01 · Pendente · Validar objetivos, duração de partida e leitura do mapa em partidas completas.
- [ ] M03-03 · Em validação · Gemini · Evento experimental *Blood Moon* configurável em `Neon Graveyard` (`world_rules.gd`, `neon_graveyard.tres`, `world.gd`, `skills.gd`, `world_view.gd`, `tests/blood_moon.gd`). MSG-008.
- [ ] M03-04 · Em validação · Gemini · Plataformas intermediárias de troca de lane (`146→220`, `80→160`) e plataformas móveis (`158×15→210×20`) ampliadas em `world.gd`. MSG-015.
- [ ] M04-01 · Pendente · Revisar arte e áudio definitivos e medir desempenho.
- [ ] M04-03 · Em validação · Gemini · Sprites animados de Lycan, Frank, Vesper (4x2) e Saci (4x1) (`assets/art/*_run.png`, `scripts/hero_visual.gd`), escala ampliada de torres (`116x196`) e Coveiro (`120x210`), e multiplicador `2.5x` de dano de torres contra creeps (`world_rules.gd`, `neon_graveyard.tres`, `world_unit.gd`). MSG-006 a MSG-009.
- [ ] M05-01 · Pendente · Planejar e validar partidas privadas, autoridade do servidor, visibilidade e reconexão.
- [x] M05-02 · Gemini · Plano técnico de partidas privadas online em [NET_PLAN.md](NET_PLAN.md). MSG-004.
- [ ] M05-03 · Em validação · Gemini · `InputFrame` serializável em `scripts/input/` e teste `tests/input_frame.gd` aguardando execução na Godot 4.8. MSG-005.
- [ ] M05-04 · Em validação · Gemini · `NetSession` (`scripts/systems/net_session.gd`) com `ENetMultiplayerPeer`, reserva sem repetição, confirmação de lobby (`set_ready`/`all_ready`), reconexão por `session_token` e filtro de snapshot `VIS-01` + `tests/net_session.gd`. MSG-010/MSG-015.
- [ ] M05-06 · Em validação · Gemini · Tela experimental de sala privada (`scenes/ui/private_lobby.tscn` e `scripts/private_lobby.gd`) integrada ao `NetSession`. MSG-016.
- [ ] M05-07 · Em validação · Gemini · RPCs de sincronização do lobby (`request_join`, `request_hero`, `request_ready`, `sync_lobby` e sinal `lobby_updated`) em `net_session.gd` e `private_lobby.gd`. MSG-017.
- [ ] M06-01 · Pendente · Testar Steam Deck, balancear com jogadores e definir o segundo mapa.
- [x] M06-02 · Gemini · Recurso base de regras do segundo mapa candidato (`data/maps/pharaoh_exe.tres`). MSG-012.
- [x] M06-03 · Gemini · Checklist técnico de preparação para Steam Deck em [STEAM_DECK.md](STEAM_DECK.md). MSG-013.
- [ ] M10-01 · Pendente · Validar licenças, custos, público e qualidade com o criador antes da publicação.
- [x] M10-02 · Gemini · Inventário de procedência e checklist de licenças de assets em [ASSETS_LICENSES.md](ASSETS_LICENSES.md). MSG-013.

- [x] E5-04 · Codex · Botão de música sincronizado com P. MSG-003.
