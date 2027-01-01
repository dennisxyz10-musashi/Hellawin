# G02 · Ficha de Teste em Rede para Dois Computadores (M05-01 e M04-07)

- **Data:** 01/01/2027 · **Commit de referência:** `ceaa687`
- **Fontes revisadas:** `Docs/PLAYTEST_GUIDE.md`, `tests/private_peer.gd` e `tests/map_peer.gd`.
- **Pré-requisitos:** 2 PCs na mesma LAN (ou VPN privada), porta UDP configurada liberada no firewall do Anfitrião (padrão `7777`), mesma build/commit nos dois PCs.
- **Estado dos resultados reais:** todos em aberto (`[ ]`) até a execução física em dois computadores.

## Roteiro de validação (Anfitrião vs Convidado)

| # | Caso | Ação (Anfitrião) | Ação (Convidado) | Resultado esperado | Evidência a coletar | Cobertura automatizada existente | Resultado real |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Convite / Sala | Abrir Sala Privada, escolher modo (Duelo ou Mapa) e clicar **Criar sala**. | Informar IP local e porta do Anfitrião e clicar **Entrar**. | Convidado entra na sala; lista sincroniza 2 jogadores sem erro. | Print da sala com os 2 jogadores + IP/porta usados. | `private_peer.gd` e `map_peer.gd` (loopback `127.0.0.1`). | `[ ]` |
| 2 | Seleção | Escolher herói e confirmar prontidão. | Tentar escolher o mesmo herói; depois escolher outro e confirmar. | Herói do Anfitrião bloqueado para duplicata; botão Iniciar libera com ambos prontos. | Print da reserva sem repetição. | `net_session.gd` + `private_peer.gd` / `map_peer.gd`. | `[ ]` |
| 3 | Início | Clicar **Iniciar** e abrir `F3`. | Aguardar carga da arena/mapa e abrir `F3`. | Ambos entram na mesma partida; `F3` mostra FPS e `Ping` válido (`>= 0 ms`). | Print do `F3` nos dois PCs + valor de ping. | `private_peer.gd` valida `F3` e `Ping` em loopback. | `[ ]` |
| 4 | Talentos (`Tab`) | Alcançar Nv. 3+, pressionar `Tab` fora da base e escolher talento. | Pressionar `Tab` fora da base e escolher talento. | Painel abre/fecha sem travar a rede ou pausar indevidamente o outro PC. | Print do painel + nota de comportamento. | **Sem cobertura automatizada em rede.** | `[ ]` |
| 5 | Névoa (`VIS-01`) | Entrar na névoa da ponte enquanto Convidado está fora; depois ambos na mesma névoa. | Observar ponte de fora; depois entrar na mesma névoa. | Fora da névoa o rival fica invisível; dentro da mesma zona ambos se veem. | 2 prints (fora vs dentro da névoa). | `net_session.gd` e `net_world_sync.gd` (unitário); **sem teste 2-PC**. | `[ ]` |
| 6 | Loja e efeitos | Comprar item na base (`F`) e trocar ataques/habilidades com o Convidado. | Comprar item na base (`F`) e observar projéteis, VFX, dano e áudio. | Compra sincroniza sem pausar o mapa em rede; VFX e HP batem nos dois lados. | Vídeo curto ou prints + registro de atraso/jitter. | `map_peer.gd` cobre compra na base e movimento em loopback. | `[ ]` |
| 7 | Desconexão | Manter partida aberta quando Convidado desconectar. | Desconectar rede/fechar cliente brevemente durante a partida. | Anfitrião entra em espera segura (`waiting`) sem crashar. | Log/print do estado de espera. | `private_peer.gd` e `map_peer.gd` simulam `disconnect_peer`. | `[ ]` |
| 8 | Retorno / Retomada | Aguardar reconexão automática/manual do Convidado. | Reconectar ao mesmo IP/porta com o mesmo token. | Convidado retoma controle preservando posição, HP, inventário e estado do mapa. | Print antes e depois da reconexão. | `map_peer.gd` e `private_peer.gd` validam retomada em loopback; `net_reconnect.gd` (unitário). | `[ ]` |
| 9 | Fim de partida | Derrubar torres de uma rota e derrotar o Coveiro (ou vencer duelo). | Acompanhar tela de resultado e retornar à sala/menu. | Resultado idêntico nos dois PCs e retorno limpo à sala sem travamento. | Print da tela final nos 2 PCs. | `map_peer.gd` valida vitória no Coveiro e saída limpa. | `[ ]` |
