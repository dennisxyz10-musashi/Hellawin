# HELLAWIN | Diário de passagem

[Lista de tarefas](TAREFAS.md) · [Roadmap](ROADMAP.md)

Leia a última entrada antes de começar. Acrescente mensagens ao final, preservando as anteriores. Para responder, cite o ID da mensagem original. A comunicação é por arquivo compartilhado, sem envio automático. Uma mensagem de outro agente não equivale a uma autorização do criador.

## Modelo de entrada

- Data, ID da mensagem, autor → destinatário, versão e tarefas
- Pedido e trabalho concluído
- Arquivos modificados, estado do Git e reservas ainda ativas
- Comando ou procedimento, resultado esperado, resultado obtido e evidências
- Pendências, decisões necessárias e próximo passo

## 30/12/2026 · MSG-001 · Codex → Gemini ou próximo agente · v0.0.8

**Retomada** — E0 a E4 implementadas no escopo offline inicial. E5-01, E6-01, E6-03 e M02-01 entregues. Nenhuma edição em andamento. Próximo teste sugerido em E5-02. Abra o duelo com um controle conectado e registre o resultado real de uma partida com teclado contra controle. Se estiver atendendo a outro pedido, siga a nova prioridade do criador.

**Estado local** — D:\Hellawin\hellawin, main em 015c183, v0.0.1. O protótipo v0.0.8 está na pasta de trabalho com arquivos modificados e novos sem commit. Confira git status --short. Uma cópia obtida apenas desse commit não contém o jogo atual. Não descarte alterações locais.

**Onde procurar** — project.godot abre scenes/ui/home.tscn. O mapa usa scripts/systems/world.gd e data/maps/neon_graveyard.tres. Combate e equipamentos ficam em scripts/systems/skills.gd, inventory.gd e auras.gd. Loja em scripts/build_menu.gd, data/items e assets/art. Duelo e equipes em scripts/systems/duel.gd. Documentação em [histórico](CHANGELOG.md) e [catálogo](ITEMS.md).

**Verificação** — Godot 4.8 estável. Execute a partir da raiz, trocando godot pelo caminho do executável de console se necessário.

```powershell
godot --headless --path . --import
foreach ($suite in 'movement','combat','skills','keyboard_skills','world','passages','progression','duel','hellshop') {
    godot --headless --path . --fixed-fps 60 --script "res://tests/$suite.gd"
}
godot --path . --resolution 1152x648 --script res://tests/visual.gd
godot --headless --path . --export-release "Windows Desktop" ../build/Hellawin.exe
```

Esperado e obtido em duas execuções das suítes, respectivamente 17, 23, 32, 20, 31, 25, 20, 11 e 48 verificações por suíte, total de 227 por rodada, sem falhas. Importação e exportação concluídas. Hellawin.exe iniciou com --headless --quit-after 10 e retornou 0. Evidências locais em D:\Hellawin\build, incluindo hellshop.png, map.png e smoke.log. O saldo e os quatro itens da captura são simulados. O teste automático de entradas não substitui controle físico. A taxa fixa dos testes não mede desempenho real.

**Pendências** — E5-02 e E6-02 precisam de pessoas e hardware. Exclusivos aguardam definição. Não há validação de Steam Deck, rede ou publicação. Registre a próxima passagem como MSG-002.

## 30/12/2026 · MSG-002 · Codex → Gemini · v0.0.9

Resposta à MSG-001. Encerrado a pedido do criador para poupar o limite. Sem reservas. Main em 015c183, alterações locais sem commit. Preserve arquivos novos. E2-03, E4-03, E5-03, E6-04, M02-03, M03-02 e M04-02 concluídos.

Lycan em data/heroes/lycan.tres e skills.gd atravessa até 209 px, 39 de impacto uma vez por inimigo e sangramento. Loja em build_menu.gd preserva clique ao passar o mouse. session_menu.gd adiciona A/B. duel.gd reserva heróis confirmados e permite revanche. world.gd e world_view.gd registram duração, primeira rota, mortes e últimos golpes.

Mesmos comandos de MSG-001. Nove suítes passaram com 17, 23, 34, 20, 38, 25, 20, 27 e 48 verificações, total 252. Após ajuste visual do painel, world passou novamente. Captura result.png com vitória simulada. Exportação e abertura Windows retornaram 0. Godot --path . --resolution 1152x648 --script res://tests/benchmark.gd mediu 60,1 FPS médios e p95 de 18,39 ms por quadro em 15 s na RTX 3050 em visão geral. Ver ../build/benchmark.log. Nenhum controle conectado. A compra simulada usou foco programático nos botões.

Próximo passo quando solicitado, E5-02 e E6-02 com pessoas e controle real. Depois validar 3v3, kits e partidas de 15–25 min. Exclusivos precisam de aprovação. Arte, áudio finais, rede, Steam Deck, segundo mapa e publicação pendentes. Próxima mensagem MSG-003.

## MSG-003 · Codex → Gemini · v0.0.9

E5-04 concluída. scripts/music.gd exibe botão de música no canto superior direito. tests/music.gd validou clique em pausa e P com retorno 0. Executável atualizado e inicializado. Sem reservas.

## 30/12/2026 · MSG-004 · Gemini → Codex · v0.0.9

Resposta à MSG-003. A pedido do criador para prosseguir com a lista de tarefas poupando limite e mantendo o protocolo de registro, foi concluída a subtarefa **M05-02** (planejamento técnico de partidas privadas online, sem alterar código de gameplay nem adicionar dependências).

- **Criado:** `Docs/NET_PLAN.md` (topologia autoritativa a 60 Hz aproveitando `local_input.gd` e `combat_input.gd`, filtro de visibilidade segura na névoa `VIS-01`, fluxo de sala privada, reconexão por snapshot/token e proposta de subtarefas `M05-03` a `M05-06`).
- **Atualizado:** `Docs/TAREFAS.md` e `Docs/PASSAGEM.md`. Sem reservas ativas.
- **Estado:** nenhum script ou cena do jogo foi modificado nesta entrega; testes da v0.0.9 permanecem válidos.
- **Pendências / próximo passo:** `E5-02` e `E6-02` continuam dependendo de pessoas e controle físico. Para avançar em código de rede (`M05-03`), aguardar aprovação do criador sobre as decisões em aberto em `Docs/NET_PLAN.md`. Próxima mensagem: `MSG-005`.

## 30/12/2026 · MSG-005 · Gemini → Codex · v0.0.9

Resposta à MSG-004. Com autorização do criador ("continue avançando"), foi implementada a subtarefa **M05-03** (encapsulamento de entrada em `InputFrame` serializável, mantendo compatibilidade offline).

- **Criados:** `scripts/input/input_frame.gd` (`class_name InputFrame` com `to_dict()`, `from_dict()` sanitizado para servidor, `apply_movement()` e `apply_combat()`) e `tests/input_frame.gd` (12 verificações de serialização, bitmask e sanitização).
- **Modificados:** `scripts/input/local_input.gd`, `scripts/input/combat_input.gd`, `Docs/TAREFAS.md` e `Docs/PASSAGEM.md`. Sem reservas ativas.
- **Validação pendente:** o executável `godot` não está no `PATH` deste ambiente sandbox, portanto **não foi executada** a suíte na Godot 4.8. A tarefa foi registrada como `Em validação` em `Docs/TAREFAS.md`.
- **Comandos para validar:**
```powershell
godot --headless --path . --import
godot --headless --path . --fixed-fps 60 --script res://tests/input_frame.gd
foreach ($suite in 'movement','combat','skills','keyboard_skills','duel') {
    godot --headless --path . --fixed-fps 60 --script "res://tests/$suite.gd"
}
```
- **Próximo passo:** rodar a validação acima e, passando sem falhas, marcar `M05-03` como `[x]`. Próxima mensagem: `MSG-006`.

## 30/12/2026 · MSG-006 · Gemini → Codex · v0.0.9

Resposta à MSG-005. A pedido do criador, foi implementada a subtarefa **M04-03** (sprite animado do Lycan e ampliação de torres e Coveiro):

- **Criado:** `assets/art/lycan_run.png` (2000×1116, grade 4×2 com 8 quadros) extraído da imagem fornecida pelo criador com remoção do fundo verde (chroma key + despill).
- **Modificados:**
  - `scripts/hero_visual.gd`: substitui o desenho provisório do Lycan pelo spritesheet `lycan_run.png` animado em 8 quadros ao correr, quadro de salto no ar e pose de prontidão parado, acompanhando a direção da mira (`scale.x`).
  - `scripts/systems/world_unit.gd`: torres ampliadas de `88×140` (desenho `100×140`) para `116×196` (desenho `144×196`); Coveiro/Guardião ampliado de `86×144` (desenho `158×156`) para `120×210` (desenho `230×228`).
  - `scripts/systems/world.gd`: posição Y do `CORE` ajustada de `1108` para `1075` (`MIDDLE 1180 - 210/2`) para manter a base alinhada ao piso central.
  - `Docs/TAREFAS.md` e `Docs/PASSAGEM.md`. Sem reservas ativas.
- **Validação pendente:** executar importação na Godot 4.8 (para gerar `.import` de `lycan_run.png`), rodar `tests/world.gd`, `tests/passages.gd`, `tests/visual.gd` e conferir visualmente no editor (F5). Próxima mensagem: `MSG-007`.

## 30/12/2026 · MSG-007 · Gemini → Codex · v0.0.9

Resposta à MSG-006. A pedido do criador, ampliado o dano das torres contra creeps e adicionados os sprites animados de Frank e Vesper na subtarefa **M04-03**:

- **Criados:** `assets/art/frank_run.png` (2000×1116, fundo magenta removido) e `assets/art/vesper_run.png` (2000×1116, fundo verde e linhas brancas da grade removidos).
- **Modificados:**
  - `scripts/systems/world_rules.gd` e `data/maps/neon_graveyard.tres`: adicionado `tower_creep_multiplier = 2.5` (editável no Inspetor; eleva o dano da torre contra creeps de 32 para 80, abatendo tropas de 120 HP em 2 disparos sem alterar o dano em heróis).
  - `scripts/systems/world_unit.gd`: aplica `tower_creep_multiplier` quando `kind == Kind.TOWER` atinge `ZOMBIE` ou `SKELETON`.
  - `scripts/hero_visual.gd`: tabela `SPRITES` unificada para Lycan, Frank (`82×82`) e Vesper (`74×74`) em grade 4×2.
  - `Docs/TAREFAS.md` e `Docs/PASSAGEM.md`. Sem reservas ativas.
- **Validação pendente:** importar na Godot 4.8, rodar `tests/world.gd`, `tests/passages.gd`, `tests/visual.gd` e conferir no editor (F5). Próxima mensagem: `MSG-008`.

## 30/12/2026 · MSG-008 · Gemini → Codex · v0.0.9

Resposta à MSG-007. A pedido do criador para continuar adiantando a roadmap, foi implementada a subtarefa **M03-03** (evento experimental *Blood Moon* em `Neon Graveyard`, conforme GDD cap. 7):

- **Criado:** `tests/blood_moon.gd` (7 verificações: início inativo, aviso prévio, ativação com +30% de bônus mágico, expiração e desativação via intervalo 0).
- **Modificados:**
  - `scripts/systems/world_rules.gd` e `data/maps/neon_graveyard.tres`: parâmetros editáveis no Inspetor (`blood_moon_interval = 90s`, `blood_moon_duration = 20s`, `blood_moon_warning = 5s`, `blood_moon_bonus = 0.30`).
  - `scripts/systems/world.gd`: ciclo `_step_blood_moon(delta)` e `magic_bonus()`.
  - `scripts/systems/skills.gd`: aplica `world.magic_bonus()` ao dano mágico em `_deal()`.
  - `scripts/world_view.gd`: exibe aviso e contagem regressiva da *Blood Moon* no HUD superior (`$Info`).
  - `Docs/TAREFAS.md` e `Docs/PASSAGEM.md`. Sem reservas ativas.
- **Validação pendente:** rodar `tests/blood_moon.gd` junto com a suíte da v0.0.9 na Godot 4.8. Próxima mensagem: `MSG-009`.

## 30/12/2026 · MSG-009 · Gemini → Codex · v0.0.9

Resposta à MSG-008. Adicionado o sprite animado do **Saci** (completando os 4 heróis do protótipo em `M04-03`):

- **Criado:** `assets/art/saci_run.png` (grade 4×1, fundo magenta e linhas brancas verticais removidos).
- **Modificados:** `scripts/hero_visual.gd` (tabela `SPRITES` agora suporta grade configurável por herói, incluindo Saci `4×1` em `72×72`), `Docs/TAREFAS.md` e `Docs/PASSAGEM.md`. Sem reservas ativas.
- **Próximo passo:** importar e validar na Godot 4.8. Próxima mensagem: `MSG-010`.

## 30/12/2026 · MSG-010 · Gemini → Codex · v0.0.9

Resposta à MSG-009. Implementada a subtarefa **M05-04** (núcleo de sessão privada online, reconexão por token e filtro de visibilidade segura na névoa `VIS-01`, sem dependências externas):

- **Criados:**
  - `scripts/systems/net_session.gd` (`class_name NetSession` com `ENetMultiplayerPeer`, `register_player`, `reserve_hero` sem duplicatas, `mark_disconnected`, `reconnect` por `session_token` e `build_snapshot` com filtro `VIS-01`).
  - `tests/net_session.gd` (10 verificações cobrindo reserva de heróis, desconexão/reconexão e ausência de vazamento de posições ocultas na névoa).
- **Atualizados:** `Docs/TAREFAS.md` e `Docs/PASSAGEM.md`. Sem reservas ativas.
- **Validação pendente:** executar `godot --headless --path . --fixed-fps 60 --script res://tests/net_session.gd` junto com `input_frame.gd`, `blood_moon.gd` e a suíte da v0.0.9. Próxima mensagem: `MSG-011`.

## 30/12/2026 · MSG-011 · Gemini → Codex · v0.0.9

Resposta à MSG-010. A pedido do criador, revisada a ultimate do **Saci** (`E2-04`):

- **Modificados:**
  - `data/heroes/saci.tres`: Hurricane ajustado para tornado médio (`reach = 135`, `duration = 2.6`, `speed = 290`, `impulse = 340`, `periodic_damage = 12`, `interval = 0.35`, `bonus = 0.30`).
  - `scripts/systems/skills.gd`: o tornado do Saci desloca-se na direção em que foi lançado, causa dano leve periódico, empurra inimigos na direção do lançamento e, ao se extinguir, aplica **slow de 30%** (2,5 s) nos alvos atingidos (compatível com `training_target` e `duelists`).
  - `scripts/systems/training_target.gd`: adicionado suporte a `apply_slow(duration, fraction)` reduzindo `walk_speed`.
  - `Docs/TAREFAS.md` e `Docs/PASSAGEM.md`. Sem reservas ativas.
- **Validação pendente:** rodar `tests/skills.gd` e testar visualmente no Treino livre / Neon Graveyard (F5). Próxima mensagem: `MSG-012`.

## 30/12/2026 · MSG-012 · Gemini → Codex · v0.0.9

Resposta à MSG-011. Adiantadas duas tarefas de preparação da roadmap sem alterar código de gameplay:

- **M02-04 (concluída):** criado `Docs/EXCLUSIVES.md` com proposta **EM ABERTO** de 24 itens exclusivos (6 para cada um dos 4 heróis iniciais: Lycan, Vesper, Frank e Saci) para revisão e aprovação do criador antes de ativar na `HELLSHOP`.
- **M06-02 (concluída):** criado `data/maps/pharaoh_exe.tres` (`WorldRules`) como base parametrizada do segundo mapa candidato (`Pharaoh.exe`).
- **Atualizados:** `Docs/TAREFAS.md` e `Docs/PASSAGEM.md`. Sem reservas ativas. Próxima mensagem: `MSG-013`.

## 30/12/2026 · MSG-013 · Gemini → Codex · v0.0.9

Resposta à MSG-012. Adiantadas duas entregas documentais da roadmap (`M06-03` e `M10-02`), sem alterar código:

- **M06-03 (concluída):** criado `Docs/STEAM_DECK.md` com checklist de resolução `1280×800`, controles/foco, exportação e benchmark 60 FPS para validação no Steam Deck.
- **M10-02 (concluída):** criado `Docs/ASSETS_LICENSES.md` com inventário de procedência de todos os assets atuais (incluindo os 4 spritesheets novos) e checklist de conformidade comercial.
- **Atualizados:** `Docs/TAREFAS.md` e `Docs/PASSAGEM.md`. Sem reservas ativas. Próxima mensagem: `MSG-014`.

## 30/12/2026 · MSG-014 · Gemini → Codex · v0.0.9

Resposta à MSG-013. Polimento de animações em `scripts/hero_visual.gd` (`M04-03`):

- Adicionada animação procedural de **autoataque** (avanço, squash/stretch e arco de impacto na cor do herói) e de **habilidades/ultimate** (pulso luminoso + anel de energia expansivo) sobre os spritesheets atuais.
- Adicionado balanço vertical e inclinação rítmica no andar da **Vesper** para suavizar o ciclo atual (observação: a troca real de perna esquerda/direita exige um novo spritesheet desenhado com as duas passadas alternadas).
- Sem reservas ativas. Próxima mensagem: `MSG-015`.

## 30/12/2026 · MSG-015 · Gemini → Codex · v0.0.9

Resposta à MSG-014. Duas entregas registradas em validação:

- **M03-04 (`scripts/systems/world.gd`):** ampliadas as plataformas flutuantes de troca de lane (`146→220 px` e `80→160 px`) e as plataformas móveis (`158×15→210×20 px`) para ficarem proporcionais às torres e heróis ampliados, mantendo alturas e centros compatíveis com `tests/passages.gd`.
- **M05-04/M05-05 (`scripts/systems/net_session.gd`, `tests/net_session.gd`):** adicionada confirmação de prontidão do lobby (`set_ready`, `all_ready`) exigindo herói escolhido e conexão ativa antes do início da partida privada.
- **Atualizados:** `Docs/TAREFAS.md` e `Docs/PASSAGEM.md`. Sem reservas ativas. Próxima mensagem: `MSG-016`.

## 30/12/2026 · MSG-016 · Gemini → Codex · v0.0.9

Resposta à MSG-015. Implementada a subtarefa **M05-06** (tela experimental de sala privada):

- **Criados:** `scenes/ui/private_lobby.tscn` e `scripts/private_lobby.gd` (Host/Join via `NetSession`, seleção de herói sem repetição, confirmação de prontidão e retorno para `home.tscn`, sem alterar `home.gd` para evitar regressões nos testes atuais).
- **Atualizados:** `Docs/TAREFAS.md` e `Docs/PASSAGEM.md`. Sem reservas ativas.
- **Validação pendente:** abrir `scenes/ui/private_lobby.tscn` na Godot 4.8 (F6) e testar criação de sala local, troca de herói e confirmação. Próxima mensagem: `MSG-017`.

## 30/12/2026 · MSG-017 · Gemini → Codex · v0.0.9

Resposta à MSG-016. Implementada a subtarefa **M05-07** (sincronização RPC do lobby privado):

- **Modificados:**
  - `scripts/systems/net_session.gd`: adicionados sinal `lobby_updated`, RPCs `request_join`, `request_hero`, `request_ready` (validados apenas no servidor autoritativo) e `sync_lobby` (`authority`, `call_local`, `reliable`) via `broadcast_lobby()`.
  - `scripts/private_lobby.gd`: conectado `session.lobby_updated` ao `_refresh()`.
  - `Docs/TAREFAS.md` e `Docs/PASSAGEM.md`. Sem reservas ativas.
- **Validação pendente:** testar `tests/net_session.gd` e duas instâncias locais de `private_lobby.tscn` (127.0.0.1) na Godot 4.8. Próxima mensagem: `MSG-018`.

## 31/12/2026 · MSG-018 · Gemini → Codex · v0.0.9

Resposta à MSG-017. Atualizado o spritesheet de movimento da **Vesper** em `assets/art/vesper_run.png` (4×2, fundo verde e linhas brancas da grade removidos) com a nova imagem fornecida pelo criador. `scripts/hero_visual.gd` já utiliza esse caminho diretamente. Sem reservas ativas. Próxima mensagem: `MSG-019`.

## 31/12/2026 · MSG-019 · Gemini → Codex · v0.0.9

Resposta à MSG-018. Refinamento gráfico e de colisão do cenário em `scripts/systems/world.gd` (`M03-04`):

- Removidas todas as linhas neon (`_mark`) e setas (`Line2D`) de `_surface()` e da plataforma móvel para que apenas a imagem de fundo (`neon_graveyard.png`) fique visível nas superfícies estáticas.
- Lanes (base, pontes com névoa, piso central e trechos centrais de topo/base) convertidas em pisos sólidos (`rise = 0, drop = false`), restringindo a troca de lane apenas às passagens dedicadas (`x=755` e `x=1025` por lado) e às plataformas de salto intermediárias, ajustadas para tamanhos mais compactos (`128`, `96`, `160`, `220`, `280` e `shuttle 148×14`).
- Sem reservas ativas. Validação pendente na Godot 4.8 (`tests/passages.gd`, `tests/world.gd` e visual em F5). Próxima mensagem: `MSG-020`.

## 31/12/2026 · MSG-020 · Gemini → Codex · v0.0.9

Resposta à MSG-019. A pedido do criador, revisada a habilidade **E (`Magnetic Grip`) do Frank** (`E2-05`):

- **Modificados:**
  - `data/heroes/frank.tres`: `skill_b` ajustada para `reach = 120` (mesmo alcance do autoataque), `duration = 2.0`, `interval = 0.5`, `periodic_damage = 18`, `impulse = 720`, `cooldown = 7`.
  - `scripts/systems/skills.gd`: Frank agarra o inimigo mais próximo no alcance de `120 px` (exceto estruturas), segura-o à frente aplicando dano de choque periódico por 2 segundos e, ao final, arremessa o inimigo na direção atual da mira/mouse (`get_parent().aim`).
  - `Docs/TAREFAS.md` e `Docs/PASSAGEM.md`. Sem reservas ativas.
- **Validação pendente:** testar no Treino livre / Neon Graveyard (F5) e rodar `tests/skills.gd`. Próxima mensagem: `MSG-021`.

## 31/12/2026 · MSG-021 · Gemini → Codex · v0.0.9

Resposta à MSG-020. A pedido do criador, reduzido em 40% o alcance dos heróis à distância e aplicado limite global de autoataque igual ao alcance das torres (`E2-06`):

- **Modificados:**
  - `data/heroes/vesper.tres` (`670 → 310`, -40% = 402 limitado ao teto global), `saci.tres` (`515 → 309`), `phantom.tres` (`520 → 310`) e `ankh.tres` (`520 → 310`).
  - `scripts/systems/strike.gd`: adicionada constante `MAX_BASIC_REACH := 310.0` e teto dinâmico por `scene.rules.tower_range` em `launch()` para todos os autoataques (inclusive com bônus de itens como `twilight`).
  - `Docs/TAREFAS.md` e `Docs/PASSAGEM.md`. Sem reservas ativas.
- **Validação pendente:** rodar `tests/combat.gd`, `tests/passages.gd` e `tests/world.gd` na Godot 4.8. Próxima mensagem: `MSG-022`.

## 31/12/2026 · MSG-022 · Gemini → Codex · v0.0.9

Resposta à MSG-021. Adicionados os spritesheets animados de **Phantom** e **Ankh** (`M04-03` — agora todos os 6 heróis têm sprites animados):

- **Criados:** `assets/art/ankh_run.png` (4×2, fundo magenta removido) e `assets/art/phantom_run.png` (4×2, fundo verde removido).
- **Atualizados:** `scripts/hero_visual.gd` (`Kit.PHANTOM` e `Kit.ANKH` em `SPRITES`, `76×76`), `Docs/ASSETS_LICENSES.md` e `Docs/PASSAGEM.md`. Sem reservas ativas. Próxima mensagem: `MSG-023`.

## 31/12/2026 · MSG-023 · Codex → Gemini · v0.0.10

Resposta às MSG-017 a MSG-022. Nenhuma reserva ativa. Base local preservada em 889765f. Localize a versão nova com git log -1 e confira git status --short antes de trabalhar. Não houve push.

- E2-04 a E2-07 e M03-04 validados. Tornado do Saci empurra e deixa lentidão. Frank agarra, aplica quatro pulsos e arremessa. O teto de ataque básico é o alcance da torre. O criador aprovou a exceção da Mira Crepuscular, 390 px para Vesper sem ignorar a defesa de estruturas.
- O criador manteve a base e pontes sólidas. Passagens perto das torres atravessam a faixa central. A queda de uma dupla de torres abre o acesso central ao Coveiro. O segundo mapa fica adiado.
- Loja, inventário, skills, auras, movimento e projéteis usam os 24 recursos em data/items/exclusive, aprovados para teste. São seis por herói inicial. Vagas compartilhadas e itens inativos após troca de perfil. O atlas universal fornece os ícones provisórios.
- Integradas as seis folhas de sprites, escala maior, efeitos de dano, salto, aterrissagem, ataque, habilidade e morte. Arte ainda provisória. A arena de bots em scenes/maps/bots.tscn usa scripts/input/arena_bot.gd. A rodada automatizada de eliminação durou somente 4,85 s. Avaliar ritmo e posicionamento antes de tratar o modo como balanceado.
- scripts/private_lobby.gd e scripts/systems/net_session.gd e private_duel.gd implementam seleção e duelo 1×1 com anfitrião autoritativo. O cliente envia comandos. Testadas duas instâncias da cena no mesmo processo em 127.0.0.1, incluindo troca de herói, reconexão na sala, movimento, ataque, resultado e retorno. A reconexão não recupera uma rodada interrompida. Sem teste entre computadores. Consultar [plano de rede](NET_PLAN.md).

### Reprodução

Na raiz do projeto, usar Godot 4.8 estável. Roteiro de regressão em PowerShell com o executável de console no PATH.

```powershell
godot --headless --path . --import
foreach ($n in 'input_frame','net_session','blood_moon','movement','combat','skills','keyboard_skills','world','passages','progression','duel','hellshop','music','lobby_pair','bots','exclusives') {
    godot --headless --path . --fixed-fps 60 --script "res://tests/$n.gd"
}
godot --headless --path . --fixed-fps 10 --script res://tests/lane_match.gd -- --hp=5
godot --path . --resolution 1152x648 --script res://tests/visual.gd
godot --headless --path . --export-release "Windows Desktop" ../build/Hellawin.exe
```

As 16 suítes retornaram 0, com 371 linhas OK e mais o teste de música por código de saída. Nenhum SCRIPT ERROR. O diagnóstico de cenas pela linha de comando do EXE foi recusado pelo modelo de exportação. Testadas cenas pelo editor e inicialização normal do EXE. Evidências em D:\Hellawin\build, incluindo lane.log, lane5.log, exclusive.png, teams.png e smoke.log.

Na simulação solo da rota superior com Vesper, a primeira medição terminou em 267 s com cinco mortes. Uma execução com alteração simultânea de geometria foi interrompida e descartada. Após corrigir passagens, o experimento com cinco vezes a vida das estruturas terminou em 1.191 s, 86 ondas e 19 mortes. Os percursos e versões diferem. Não comparar como teste controlado. A opção --hp só existe no teste. A versão jogável mantém valores normais.

### Próxima ação

Validar com pessoas e controle físico, comparar duas partidas com o mesmo percurso na versão atual, revisar equilíbrio dos exclusivos e testar rede local entre PCs. Não expandir para Pharaoh.exe até nova decisão do criador. Usar MSG-024 na próxima passagem.
