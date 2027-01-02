# HELLAWIN | Tarefas compartilhadas

[Roadmap](ROADMAP.md) · [Diário e mensagens](PASSAGEM.md) · [Histórico](CHANGELOG.md)

**Retomada da v0.0.32** — Consulte MSG-083-Codex e a [fila exclusiva do Gemini](gemini/FILA.md). Prioridades E5-02, E6-02, M02-02, M03-01 e M05-01. Testar dois computadores e partidas com pessoas. Pharaoh.exe experimental em Solo pelo menu.

## Como atualizar

1. Confira o pedido atual, o diário e o Git. Use o ID existente ou crie o próximo número da etapa. Se houver outro agente trabalhando nos mesmos arquivos, coordene a divisão pelo diário antes de editar.
2. Ao assumir, mantenha [ ] e escreva na linha o estado, agente, data e arquivos em uso. Estados possíveis incluem pendente, em andamento, em validação e bloqueada. Em caso de bloqueio, registre o motivo e o que falta.
3. Marque [x] quando o resultado atender ao critério e houver evidência no diário. Libere os arquivos ao parar. Só marque a etapa no roadmap se todas as suas tarefas estiverem concluídas. Se houver regressão, reabra a tarefa e a etapa.
4. Atualize a retomada e acrescente uma mensagem no diário. A lista é a referência do estado de cada tarefa. O roadmap resume as etapas. Os arquivos precisam estar na mesma pasta de trabalho ou sincronizados entre cópias.

## Protótipo local

- [x] E2-03 · Codex · Q perfurante do Lycan com limite de alcance.
- [x] E2-04 · Gemini e Codex · Ult do Saci revisada: tornado médio direcional com dano leve, empurrão na direção lançada e slow de 30% ao se extinguir (`saci.tres`, `skills.gd`, `training_target.gd`). MSG-011.
- [x] E2-05 · Gemini e Codex · Habilidade E do Frank revisada (`Magnetic Grip`): agarrão no alcance do autoataque (`120 px`), choque periódico por 2 s segurando o alvo e arremesso na direção da mira/mouse (`frank.tres`, `skills.gd`). MSG-020.
- [x] E2-06 · Gemini e Codex · Alcance dos heróis à distância reduzido em 40% e teto global de autoataque limitado ao alcance das torres (`310 px` / `rules.tower_range`) em `strike.gd`, `vesper.tres`, `saci.tres`, `phantom.tres` e `ankh.tres`. MSG-021.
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

- [x] E2-07 · Codex · Mira Crepuscular estende o alcance da Vesper para 390 px, sem anular a defesa das torres.
- [x] E6-06 · Codex · Integridade dos recursos, licenças, medição e exportação isolada v0.0.24.
- [x] E6-05 · Codex · Importação, capturas e exportação Windows v0.0.10.

## Evolução

- [x] M02-05 · Codex · 3v3 local com cinco bots de arena e seleção sem repetição.
- [x] M02-07 · Codex · Banshee, Cerberus e Jack jogáveis com sprites do Gemini. Ver MSG-025.
- [x] M02-06 · Codex · 24 itens exclusivos experimentais aprovados pelo criador, com troca e venda.
- [x] M03-05 · Codex · Teste automatizado de partida até a vitória e abertura central do Coveiro. Ver MSG-023.
- [x] M04-04 · Codex · Escala visual de 125% e reações de ataque, dano, salto, aterrissagem, habilidade e morte.
- [x] M05-08 · Codex · Duelo 1×1 de teste com autoridade do anfitrião, verificado em loopback.
- [ ] M05-09 · Em validação · Retomada e efeitos testados em duas instâncias no mesmo PC. Repetir com dois PCs, medir latência e validar o mapa com jogadores reais.

- [x] M02-03 · Codex · Escolha de heróis sem repetição no laboratório 3v3.
- [x] M03-02 · Codex · Resumo e duração de Neon Graveyard.
- [x] M04-02 · Codex · Medição gráfica local reproduzível.

- [x] M02-01 · Codex · Phantom e Ankh experimentais e arena local com seis confirmações simuladas.
- [ ] M02-02 · Pendente · Validar kits e balancear os 24 exclusivos em partidas com jogadores. Testar 3v3 presencial.
- [x] M02-04 · Gemini · Proposta de 24 itens exclusivos (6 por herói inicial) em [EXCLUSIVES.md](EXCLUSIVES.md) para aprovação do criador. MSG-012.
- [ ] M03-01 · Em validação · Medir a duração com jogador humano ativo. Comparar com a meta de 15 a 25 minutos e com M03-08 antes de novos ajustes.
- [x] M03-03 · Gemini e Codex · Evento experimental *Blood Moon* configurável em `Neon Graveyard` (`world_rules.gd`, `neon_graveyard.tres`, `world.gd`, `skills.gd`, `world_view.gd`, `tests/blood_moon.gd`). MSG-008.
- [x] M03-04 · Gemini e Codex · Refinamento visual do cenário em `world.gd`: removidas linhas e setas de guia das plataformas (somente arte de fundo visível), lanes tornadas sólidas fora das passagens dedicadas (`PASSAGES` e plataformas de salto compactas). MSG-015/MSG-019.
- [ ] M04-01 · Pendente · Revisar arte e áudio definitivos e medir desempenho.
- [x] M04-03 · Gemini e Codex · Sprites animados de Lycan, Frank, Vesper (4x2) e Saci (4x1) (`assets/art/*_run.png`, `scripts/hero_visual.gd`), escala ampliada de torres (`116x196`) e Coveiro (`120x210`), e multiplicador `2.5x` de dano de torres contra creeps (`world_rules.gd`, `neon_graveyard.tres`, `world_unit.gd`). MSG-006 a MSG-009.
- [ ] M05-01 · Pendente · Validar a partida em rede entre máquinas, visibilidade por equipe e reconexão durante o combate.
- [x] M05-02 · Gemini · Plano técnico de partidas privadas online em [NET_PLAN.md](NET_PLAN.md). MSG-004.
- [x] M05-03 · Gemini e Codex · `InputFrame` serializável em `scripts/input/` e teste `tests/input_frame.gd` aprovado na Godot 4.8. MSG-005.
- [x] M05-04 · Gemini e Codex · `NetSession` (`scripts/systems/net_session.gd`) com `ENetMultiplayerPeer`, reserva sem repetição, confirmação de lobby (`set_ready`/`all_ready`), reconexão por `session_token` e filtro de snapshot `VIS-01` + `tests/net_session.gd`. MSG-010/MSG-015.
- [x] M05-06 · Gemini e Codex · Tela experimental de sala privada (`scenes/ui/private_lobby.tscn` e `scripts/private_lobby.gd`) integrada ao `NetSession`. MSG-016.
- [x] M05-07 · Gemini e Codex · RPCs de sincronização do lobby (`request_join`, `request_hero`, `request_lobby_ready`, `sync_lobby` e sinal `lobby_updated`) em `net_session.gd` e `private_lobby.gd`. MSG-017.
- [ ] M06-01 · Pendente · Testar Steam Deck e balancear com jogadores.
- [x] M06-02 · Gemini · Recurso base de regras do segundo mapa candidato (`data/maps/pharaoh_exe.tres`). MSG-012.
- [x] M06-03 · Gemini · Checklist técnico de preparação para Steam Deck em [STEAM_DECK.md](STEAM_DECK.md). MSG-013.
- [ ] M10-01 · Pendente · Validar licenças, custos, público e qualidade com o criador antes da publicação.
- [x] M10-02 · Gemini · Inventário de procedência e checklist de licenças de assets em [ASSETS_LICENSES.md](ASSETS_LICENSES.md). MSG-013.

- [x] E5-04 · Codex · Botão de música sincronizado com P. MSG-003.

- [x] M02-08 · Codex · Dano acumulado por sequência no treino. MSG-026.

- [x] M04-02 · Codex · Medição inicial do Neon Graveyard. Ver MSG-027.
- [x] M04-03 · Codex · Teste gráfico libera o áudio antes de encerrar. MSG-028.

- [x] M02-09 · Codex · Seleção do jogador e bots por identificador e testes de combate com o balanceamento do Gemini. MSG-028.

- [x] M05-10 · Codex · Revanche na sala privada no mesmo PC, com nova confirmação e placar invertido. MSG-040.

- [x] M05-11 · Codex · Saída antecipada, isolamento entre rodadas, vida final, efeitos e ping no duelo. Duas instâncias locais, MSG-041.

- [x] M05-12 · Codex · Reconexão automática do convidado, pausa e restauração do duelo, sincronização de efeitos e testes de expiração. Ver MSG-045.

- [x] M05-13 · Codex · Neon Graveyard privado 1v1 a 3v3 com reconexão e visão por equipe. Animações de combate e painel 3v3. Testes locais em MSG-050-Codex.
- [x] M05-14 · Codex · Sala privada 3v3 para seis pessoas, tela de heróis, reservas sincronizadas e sorteio pelo anfitrião. MSG-050-Codex.
- [x] M02-10 · Codex · Estabilidade 3v3 offline. Rotas, combate, névoa, renascimento, reinício e finalização no Neon Graveyard. MSG-051-Codex.
- [x] M02-11 · Codex · Estratégia dos bots, gestão de ouro e talentos, retorno e defesa da base. MSG-052-Codex.
- [x] M03-07 · Codex · Teste de duração com duas escalações automatizadas. Roteiro em PLAYTEST_GUIDE.md, seção 7.
- [x] M03-06 · Gemini e Codex · Minimapa integrado ao HUD. Visão compartilhada, marcador local, câmera, vida de objetivos e testes em rede.
- [x] M03-08 · Codex · Balanceamento experimental do 3v3 com quatro medições completas. Ver MSG-053-Codex e PLAYTEST_GUIDE.md, seção 8.
- [x] M04-05 · Codex · Menus, retratos, HUD, acessibilidade, animação e áudio. Ver MSG-054-Codex.
- [x] M04-06 · Codex · Medição local do duelo com duas instâncias gráficas, carga de texturas em paralelo e painel F3. MSG-055.
- [x] M04-08 · Codex · Salto físico a 25% em Neon Graveyard, câmera original, passagens e pontes atravessáveis.
- [ ] M04-07 · Pendente · Repetir em dois computadores com renderização ativa e investigar a pausa na montagem da sala.
- [x] M03-09 · Codex · Bots por alcance, proteção contra torres e retratos no minimapa. MSG-056.
- [x] M03-10 · Codex · MSG-060 · 31/12/2026 · Balanceamento 3v3, bot_duration.gd, regras de Neon Graveyard, testes, Docs e executável.
- [x] M04-09 · Codex · MSG-060 · match_hud.gd, world_view.gd, resumo e testes de apresentação.
- [x] M03-11 · Codex · MSG-060 · Histórico local (home, match_telemetry, world_view), talentos em rede e testes.
- [x] M04-11 · MSG-065 · Codex · 01/01/2027 · Recursos livres, menu, áudio, névoa, impactos, testes e distribuição.
- [x] M04-10 · Codex · MSG-060 · Mira, custo e indicadores em basic_attack, strike, skills, training_view, damage_number e match_hud.
- [x] M03-12 · Codex · MSG-060 · Tab para builds em tempo real, talentos em G, rede e validação da névoa.
- [x] M02-12 · Codex · Decisões dos nove kits, mira, esquiva da base, salto a 43,75%, tolerância de recarga e arremesso do Frank. MSG-061.
- [x] M03-13 · Codex · MSG-062 · Duração média e proporção na meta no Histórico do 3v3 com bots.

- [x] M02-13 · Codex · MSG-063 · Defesa na retirada, fila de habilidades, marcadores, efeitos e ensaio Solo.

- [x] M02-14 · Codex · MSG-064 · Fenda, posse, agarrão, bênção e recuo sob fogo de torre.
- [x] M02-15 · Codex · MSG-064 · Taurus, Boitatá, Medusa e Yeti jogáveis com perfis experimentais.
- [x] M06-04 · Codex · MSG-064 · Prévia interativa do Egito no menu.
- [ ] M06-09 · Codex MSG-080 · Selos, acessos, relógios de acampamento e minimapa do Egito. Conferir queda da segunda torre por rota e reaparecimento.
- [ ] M02-18 · Codex MSG-080 · Tolerância de descida antes do pouso. Conferir salto, queda, atordoamento e entradas de controle.
- [ ] M04-22 · Codex MSG-080 · Recuperação do golpe, efeitos de gelo e fogo, números de dano e barra de evento. Aguardar revisão visual.
- [ ] M03-41 · Codex MSG-080 · Prioridade de proteção a aliados ameaçados. Avaliar trocas de alvo e sobrevivência no 3v3.
- [ ] M06-08 · Codex MSG-079 · Ritual Solar, plataformas aladas e três variações de escaravelhos em Solo. Pendente conferir contraste e custo.
- [ ] M02-17 · Codex MSG-079 · Descida em emendas, retorno à base e animações de corrida e golpe. Pendente conferir teclado, controle e rede.
- [ ] M03-40 · Codex MSG-079 · Foco compartilhado e disparo ao recuar. Medir sobrevivência, mortes sob torre e duração.
- [ ] M06-07 · Codex MSG-078 · Arte integrada, passagens da Esfinge, torres, sinalização e minimapa. Aguardar avaliação Solo nos dois lados.
- [ ] M02-16 · Codex MSG-078 · Tolerância na borda, resposta ao inverter direção e transições de corrida e queda. Aguardar rodada de movimento e rede.
- [ ] M06-05 · Pendente · Validar o Solo experimental do Egito com jogadores antes de incluí-lo no sorteio.

## Trabalho paralelo

A [fila do Gemini](gemini/FILA.md) é a extensão desta lista e do diário para revisões paralelas. Gemini registra reservas e evidências nessa fila. Codex integra os resultados nos documentos centrais depois da entrega.
- [x] G01–G03 · Gemini · MSG-063 · Revisões entregues. Conferir [itens](gemini/EXCLUSIVOS.md), [rede](gemini/REDE.md) e [licenças](gemini/PENDENCIAS_LICENCAS.md). Validações presenciais e comerciais permanecem abertas.
- [ ] G04 · Gemini · Pendente · [Revisão das 39 habilidades](gemini/FILA.md) em Docs/gemini/HABILIDADES.md.
- [ ] G05 · Gemini · Pendente · Revisão dos controles e dicas em Docs/gemini/CONTROLE.md.
- [ ] G06 · Gemini · Pendente · Ficha de duração do 3v3 em Docs/gemini/RITMO_3V3.md.
- [ ] G07 · Gemini · Pendente · Estudo de colisões e objetivos do Egito em Docs/gemini/EGITO.md.
- [x] M03-25 · Codex · MSG-066 · tests/bot_duration.gd e medição com novos heróis.
- [x] M04-12 · Codex · MSG-066 · match_hud, world_view, home e feedback de eventos.
- [x] M06-06 · Codex · MSG-066 · pharaoh_solo, world_unit e testes · Protótipo Solo em Pharaoh.exe, atalhos de menu, objetivo e testes.
- [x] M04-13 · Codex · MSG-067 · Minimap, match_hud, bot_combat e testes de defesa e esquiva.
- [x] M03-26 · Codex · MSG-067 · tests/bot_duration.gd · Comparar nova composição e lados invertidos, medir janelas de dano ao núcleo após abertura.
- [x] M03-28 · Codex MSG-068 · match_summary, match_telemetry, match_history e testes. Identificar mapa e tempo de cerco.
- [x] M03-27 · Codex MSG-068 · 4/4 entre 15 e 25 min · lane_bot, bot_world, bot_duration e bot_strategy. Repetir com a esquiva nova, outras sementes e elencos. Medir aproximação, retirada e morte dos atacantes antes de alterar atributos.
- [x] M03-31 · Codex MSG-069 · bots_select e bots_selection. Escolha manual de cinco bots com troca de posições.
- [x] M03-30 · Codex MSG-069 · match_history, match_telemetry e testes. Registrar as duas composições no histórico.
- [x] M03-29 · Codex MSG-069 · tests/bot_duration.gd, IA e dados de heróis · Quatro referências e dez confrontos com ajustes. Oito na faixa de duração.
- [x] M03-32 · Codex MSG-071 · Duas sementes, dois adversários, dois lados e uma mudança de alcance. Comparação humana em M03-01, sem amostra local com escalação.
- [x] M03-33 · Codex MSG-070 · scripts/systems/world.gd, scripts/world_view.gd e tests/passages.gd · Travessia da jungle no Neon.
- [x] M03-34 · Codex MSG-071 · Recuperar última escalação e calcular vitórias, derrotas e duração por trio.
- [x] M03-35 · Codex MSG-072 · Medição de presença simultânea, defesa, mudanças de rota e duração. Sementes adicionais repetiram resultados.
- [ ] M03-39 · Codex MSG-077 · Apoio do Ankh sem alvo e esquiva no cerco implementados. Medir cobertura, reentrada na área e duração das partidas.
- [ ] M04-21 · Codex MSG-077 · Leitura de escudo, alerta de saída e da Medusa, impactos de estruturas. Conferir com movimento reduzido e em rede.
- [ ] M03-38 · Codex MSG-076 · Foco, antecipação, cobertura de rota e reação à Medusa implementados. Comparar com M03-37, inclusive duração e defesa em cerco.
- [ ] M04-20 · Codex MSG-076 · Prévia local do E de Frank e Phantom, fila e efeitos de Q no código. Pendente conferir visibilidade, precisão e legibilidade.
- [ ] M03-37 · Codex MSG-074 · Medição preparada em bot_duration, sem execução. Separar troca após morte de indecisão na mesma vida. Medir tempo em trânsito, cobertura da primeira torre contra Ankh e testar com pessoas (M03-01).
- [x] M03-36 · Codex MSG-072 · lane_bot, bot_world, bot_strategy, bot_duration · cobertura e coordenação do cerco.
- [x] M04-14 · Codex MSG-072 · scripts/build_board.gd e bot_world · Ordens dos aliados no Tab.
- [x] M04-15 · Codex MSG-073 · Efeitos de combate, tropas, jungle, estruturas, confirmação de dano e galeria de testes.
- [ ] M04-19 · Codex MSG-075 · Ataques, indicadores de área, inventário e tempos do HUD implementados. Aguardar avaliação visual geral e com movimento reduzido.
- [ ] M05-15 · Codex MSG-075 · Sincronização visual das abóboras e direção da machadada. Conferir no convidado com a mesma versão e com névoa de guerra.
- [ ] M04-16 · Validar legibilidade em 3v3 com jogadores e HUD em desenvolvimento. Conferir efeitos simultâneos no Steam Deck e em duas máquinas.
- [ ] M04-17 · Codex MSG-074 · Código pronto para validação futura · Animações de ataque e vento do Saci, novos heróis e licença REEBOO.
- [ ] M04-18 · Codex MSG-074 · Código pronto para validação futura · refinamento do HUD em match_hud e validação de ability_icons.
- [ ] M04-23 · Codex MSG-081 · hero_visual, bridge_mist, egypt_sky, match_hud, world_view e input/combat_input. Conferir ataques antecipados, contraste, retorno e renascimento após liberação dos testes.
- [x] M04-25 · Rodada automatizada local da v0.0.32, incluindo reconexão e galeria. Manter verificações manuais em aberto.
- [ ] M04-24 · Codex MSG-082 · Mira, pousos, torres, relógios da selva e placas de vida implementados. Pendente validar nas duas arenas, em rede e com movimento reduzido.

- [ ] M04-26 · Repetir o 3v3 myths com times invertidos e comparar cercos. Sem vencedor aos 25 min na MSG-083.
