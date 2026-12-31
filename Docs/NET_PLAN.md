# HELLAWIN | Plano técnico de partidas privadas online (M05)

Documento de planejamento (**EXPERIMENTAL**) para a etapa **M05 — Partidas privadas online**, sem introdução de servidores, APIs ou dependências pagas nesta fase. Referências: [GDD](GDD.md), [Decisões](DECISIONS.md) e [Tarefas](TAREFAS.md).

## Neon Graveyard na v0.0.13

O padrão da sala privada é 3v3 com seis pessoas. A opção de mapa flexível aceita 2, 4 ou 6 participantes com heróis diferentes. A tela OnlineSelect reutiliza o elenco, atributos e mapas de BotsSelect. Ao confirmar, cada jogador bloqueia sua escolha. O anfitrião sorteia um único mapa e anuncia o índice antes do carregamento. Só Neon Graveyard está habilitado. A ordem de entrada alterna azul e vermelho. Todos confirmam antes de começar. Não há preenchimento automático com bots.

O anfitrião executa a física, combate, progressão, loja e objetivos. MapSession associa cada sessão à vaga e distribui até 20 atualizações por segundo a 60 ciclos de física. NetworkWorld filtra a visão por equipe antes de comprimir cada envio. Cada quadro grande é dividido em partes de até 1.050 bytes. O convidado aplica somente quadros completos e descarta partes antigas. O cliente envia comandos e recebe o estado da partida. Após 350 ms sem novos comandos, o anfitrião solta movimento, ataque e retorno à base daquele jogador.

Se um convidado cair, a partida pausa por até 30 s por padrão. Todos precisam estar presentes e ter carregado o mapa para continuar. Esc encerra a rodada para todos. Após a vitória, a sala retorna em oito segundos. Não há migração do anfitrião.

## Duelo da v0.0.12

Em uma rede local de confiança, um jogador abre Sala privada e escolhe Criar sala. O outro informa o IP local desse computador, mantém a mesma porta e escolhe Entrar. Para duas instâncias no mesmo PC, use 127.0.0.1. Após as duas confirmações, o anfitrião inicia o duelo. O resultado volta à sala. Esc durante o duelo sai da partida.

O anfitrião simula a arena 1×1 e o convidado envia comandos. Ao detectar a perda do convidado, o anfitrião pausa a arena. O prazo padrão de 30 s pode ser ajustado em Recovery Seconds na cena PrivateLobby. O convidado deve manter o jogo e a sala abertos para preservar sua identificação temporária. A primeira tentativa automática ocorre após um segundo. As seguintes usam o mesmo endereço e porta.

A vaga permanece reservada à sessão original. O anfitrião reenvia os dois personagens, a rodada, as recargas e os efeitos em curso. A simulação continua quando chega o primeiro comando válido da nova conexão. Se o prazo vencer ou o anfitrião cancelar, a rodada termina. Fechar a sala do anfitrião perde o estado em memória.

Os efeitos do convidado usam os mesmos desenhos do anfitrião, com simulação local desativada. Cada atualização substitui o conjunto visível, incluindo projéteis, ondas, bombas, números de dano e efeitos de Q. O resultado final usa entrega confiável. Perdas de pacotes podem omitir quadros intermediários.

Os testes locais cobrem duas instâncias ENet no mesmo processo e duas instâncias independentes no mesmo PC. O mapa também foi exercitado com até seis participantes simulados no mesmo PC. Faltam máquinas distintas e medições em rede real. As seções seguintes descrevem o plano futuro.

## 1. Escopo da fase M05

- **Objetivo:** permitir partidas privadas 1v1 até 3v3 em `Neon Graveyard` entre amigos (host dedicado local ou *listen server* via `ENetMultiplayerPeer` nativo da Godot 4.8), sem matchmaking público nem backend pago.
- **Restrição:** manter o modo offline atual (`Neon Graveyard`, `Treino livre`, `Duelo local` e `Arena 3v3`) funcionando sem regressões.

## 2. Topologia e autoridade do servidor

- **Modelo:** cliente-servidor autoritativo em `60 Hz` fixos (`_physics_process`), reaproveitando a separação já existente entre entrada (`scripts/input/local_input.gd`, `scripts/input/combat_input.gd`) e simulação (`scripts/systems/`).
- **O cliente envia apenas intenções (inputs) com número de tick:**
  - `move_x`, `jump_pressed`, `jump_held`, `drop_pressed` (equivalentes aos argumentos de `step_movement`).
  - `aim_dir`, `attack_held`, `cast_slot` (`skill_a`, `skill_b`, `ultimate`), `recall_held`.
  - Comandos discretos de interface via RPC confiável: compra/venda na `HELLSHOP` (`Progression.buy` / `sell`), escolha de talento (`Progression.choose`) e seleção/confirmação de herói no lobby.
- **O servidor decide e replica o estado canônico:**
  - Física e colisão de heróis (`movement.gd`), plataformas móveis (`shuttle.gd`), projéteis e habilidades (`skills.gd`, `basic_attack.gd`, `strike.gd`, `shockwave.gd`).
  - Estado do mundo (`world.gd`): ondas de tropas, neutros, torres, barreiras, Coveiro, relógio e vitória.
  - Economia e progressão (`progression.gd`, `inventory.gd`): XP coletivo, Gold, drops físicos, talentos, inventário e revenda.
- **Validações obrigatórias no servidor:** rejeitar compra/venda fora da base segura, talento fora do marco, ultimate antes do nível 12, ataque básico a torre fora do alcance defensivo e dano de ultimate em estruturas sem permissão.

## 3. Visibilidade segura (névoa / stealth — VIS-01)

Conforme regra **APROVADA** no GDD (capítulo 8): quem está fora da zona de névoa (`world.gd::FOG`) não pode ver ocupantes internos; quem está dentro vê o exterior e todos na mesma zona.

- **Regra de rede:** o servidor **não envia** posição, animação, barra de vida nem eventos visuais de um herói oculto na névoa para clientes sem visão sobre aquela zona (evita *maphack* por inspeção de pacotes).
- **Implementação prevista:**
  1. Em vez de replicação global cega por `MultiplayerSynchronizer`, filtrar snapshots por equipe/jogador (ou usar `set_visibility_for(peer_id, visible)` por entidade).
  2. Quando um herói entra em uma zona `FOG[i]`, o servidor calcula a visibilidade para cada `peer_id` adversário: só fica visível se algum aliado do `peer_id` estiver na mesma `FOG[i]`.
  3. Ao sair da névoa (ou quando um adversário entra na mesma zona), o servidor envia o snapshot imediato da posição atual para evitar salto visual de posições antigas.
  4. Não adicionar revelação por ataque ou sensores sem aprovação do criador.

## 4. Fluxo de sala privada e reconexão

- **Sala privada:**
  - Host cria sala (porta UDP configurável, código/IP local ou LAN/VPN privada) e escolhe modo (`Duelo` ou `3v3`).
  - Lobby replica escolhas de equipe e herói sem repetição (reaproveitando a regra de reserva de `duel.gd` / `teams.tscn`).
  - Partida só inicia quando todos os jogadores conectados confirmarem.
- **Reconexão:**
  - Cada jogador recebe um `session_token` temporário gerado pelo host ao entrar no lobby.
  - Em queda de conexão: o herói permanece controlado pelo servidor (parado ou recuando para base, comportamento **EM ABERTO** para decisão do criador), sem perder Gold, inventário ou talentos.
  - Ao reconectar com o mesmo `session_token`, o servidor reenvia um **snapshot completo** do estado atual (mapa, torres derrubadas, barreiras abertas, `Progression`, `Inventory`, tempo de partida e posições visíveis) e devolve o controle do herói ao `peer_id`.

## 5. Etapas sugeridas para implementação futura (M05)

1. **M05-03 (Protocolo de entrada):** encapsular `local_input.gd` e `combat_input.gd` em uma estrutura `InputFrame` serializável, mantendo 100% de compatibilidade offline.
2. **M05-04 (Host/Cliente local em loopback):** subir 1 servidor + 2 clientes headless em `tests/network.gd` validando movimentação, ataque e fim de duelo autoritativos.
3. **M05-05 (Filtro de névoa VIS-01 em rede):** teste automatizado confirmando que o cliente fora da névoa não recebe coordenadas do adversário oculto.
4. **M05-06 (Reconexão e snapshot):** teste desconectando um cliente no meio da partida e verificando restauração de nível, Gold, itens, torres e controle.

## 6. Decisões em aberto para o criador antes de codificar M05

- Comportamento do herói desconectado (fica parado na posição, tenta retornar à base ou pausa a partida privada?).
- Modelo de conexão inicial: apenas IP/porta direta (LAN/Radmin/Tailscale) ou algum relay gratuito no futuro?
- Limite de ping / interpolação visual aceitável para o combate de plataforma.
