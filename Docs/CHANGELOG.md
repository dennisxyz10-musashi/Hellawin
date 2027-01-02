# HELLAWIN | Histórico de alterações

## v0.0.32

- Correção da descrição da Esfinge, compactação dos estados do duelo privado e restauração do primeiro estado na reconexão. Usar a mesma versão nos dois lados.

- Mira mantém a direção ao cruzar o centro do herói e sinaliza ataque antecipado. Barras sobre os heróis destacam dano recente e pouca vida. Pousos variam conforme o herói e o terreno.
- Marcas de alcance nas torres e aviso no HUD. Contadores de retorno das criaturas no Neon e no minimapa das partidas locais.

- O ataque básico aceita um toque nos últimos 75 ms da recarga. O HUD diferencia renascimento de retorno voluntário à base.
- Lanternas e partículas nas pontes do Neon, raios de sol no Egito e cores da névoa separadas dos sinais de cura. Contorno e sombra dos heróis, frenagem, rastros em voo e transformação gradual de Boitatá.

- Pharaoh.exe mostra selos de defesa, acessos abertos e tempo de retorno dos escaravelhos. O HUD indica o bônus de magia e a duração do evento.
- Descida antecipada em até 90 ms, apoio dos pés ao atacar, transição no ápice do salto e efeitos distintos nas ultimates de Yeti e Boitatá.
- Bots podem priorizar inimigos que miram em aliados feridos. A intenção aparece no Tab. Números de dano distribuídos em cinco posições.

- Pharaoh.exe ganhou sinais de preparação do Ritual Solar, plataformas aladas e três variantes visuais de escaravelho na selva.
- Descidas consideram emendas de plataformas atravessáveis. O retorno à base limpa o estado de passagem. A corrida e o início do golpe acompanham o deslocamento e a direção do disparo.
- Bots priorizam inimigos visíveis sob pressão de aliados próximos. Heróis de ataque à distância podem disparar em recuo fora da cobertura de torres inimigas.

- Pharaoh.exe Solo incorpora recortes da arte de apresentação, torres de Anúbis, sinais de passagem e trajetos da selva no minimapa. A área da Esfinge tem piso atravessável contínuo e dois vãos na galeria acima.
- Tolerância de 75 ms para salto após sair da borda andando, aceleração 25% maior ao inverter o sentido no chão e animações de corrida e aterrissagem graduais.

- Ankh pode proteger aliados mesmo sem selecionar um inimigo. Bots consideram o próximo movimento ao evitar o golpe da base.
- HUD com escudo ao lado da vida, direção de saída do golpe da base e aviso da mira contra Medusa. Escudos, torres e impactos do guardião receberam efeitos adicionais.

- Bots priorizam finalizações, mantêm o foco em alcance e antecipam deslocamentos. Defesa de rota sem cobertura antes do cerco decisivo. Reação à Medusa fora do alvo principal.
- Marca do E de Frank e Phantom no HUD de partidas locais. Indicação de comando na fila e correção de confirmação prematura da possessão. Novos efeitos de Lycan, Frank, Banshee e Cerberus.

- Ataques distintos para Banshee, Phantom, Ankh, Cerberus e Jack. Fragmentos na onda do Frank e atração do Taurus. Temporizadores para minas, áreas e olhar da Medusa.
- Consultar bônus e revenda passando o mouse sobre o inventário. Dicas acima dos estados e indicação do último segundo. Dados visuais extras das abóboras na rede.

- Saci ganhou um disparo espiral, tornado vertical, vento nos pés e furacão ampliado. Taurus e Yeti receberam cortes animados. Boitatá e Medusa ganharam rastros e o Q de Yeti ganhou facetas de gelo.
- O HUD mostra o nível de cada equipe, progresso de XP, torres por rota e duração ativa separada da recarga. Passe o mouse nas habilidades para consultar custo e impedimentos.
- O relatório de duração passa a distinguir mudanças de rota na mesma vida e após renascimento.

## 01/01/2027 — v0.0.31 experimental local

- Marcas douradas na mira após dano visível, números com contraste maior e indicação do alcance do golpe do Taurus.
- Golpes, magias e ultimates com efeitos por elemento, faixa real do Q do Cerberus, aviso de petrificação, gelo facetado e onda sísmica do Frank.
- Tropas com faixas de equipe, disparos sincronizados ao contato, asas do morcego animadas e ataques diferentes para os três monstros da jungle.
- Torres com disparos a partir do canhão e núcleo com sinalização da área e rachaduras após o impacto.
- Sprites dos heróis preservados. Use a mesma versão em todos os computadores para sincronizar os efeitos.

## 01/01/2027 — v0.0.30 experimental

- No 3v3 local, o apoio considera quais aliados já cobrem as rotas e dá mais peso à presença de heróis rivais.
- Se o apoio cair, o bot vivo mais perto da base pode substituí-lo na defesa. Tropas sozinhas em uma rota aberta não convocam a guarda da base.
- Ao sair da base, bots podem se juntar a um cerco em andamento quando sua rota está segura.
- Tab mostra a rota ou a ação atual de cada bot aliado. Ordens inimigas permanecem ocultas.

## 01/01/2027 — v0.0.29 experimental

- O botão Última escalação recupera o jogador e os cinco bots da partida local mais recente com composição válida.
- A seleção mostra vitórias, derrotas e tempo médio dos três aliados escolhidos, em qualquer posição, entre os últimos 50 registros locais.
- O alcance básico experimental do Boitatá passou de 170 a 210 px para acompanhar o alcance do Q. Lycan e Yeti mantêm os atributos anteriores.

- Neon Graveyard ganhou dois pisos contínuos de 824 px na jungle, plataformas laterais maiores e passagem livre até a rota superior.

## 01/01/2027 — v0.0.28 experimental

- Escolha os cinco bots no 3v3 local. Selecionar um herói ocupado troca as posições. A sala online segue sem bots.
- O histórico mostra os retratos das equipes e destaca o jogador nas novas partidas compatíveis.
- Lycan passa de 32 para 31 de dano básico. Yeti alcança 88 px e aplica lentidão por 0,65 s. Boitatá controlado pela IA evita gastar E cedo demais.
- Dez confrontos após ajustes, oito na meta de duração. Veja PLAYTEST_GUIDE.md.

## 01/01/2027 — v0.0.27 experimental

- Os bots se reagrupam para atacar o chefe pela rota aberta. A defesa da própria base tem prioridade para o bot que faz a cobertura. Um aviso mostra ao jogador a rota dos aliados em cerco.
- As novas entradas no histórico mostram a versão do jogo e o tempo entre abrir a rota inimiga e encerrar a partida. Registros antigos continuam disponíveis.
- A tela de resultado de Pharaoh.exe usa o nome do mapa, os obeliscos e as pirâmides.
- O ensaio de duração aceita seed=N e mede presença, recuos e mortes na área do chefe.

## 01/01/2027 — v0.0.26 experimental

- Cadeado no minimapa enquanto a base está selada. Um anel dourado destaca a base vulnerável. A ultimate exibe o cadeado antes do nível 12.
- Bots evitam desviar do golpe do chefe na direção de uma barreira que os prenderia dentro da área de dano.
- Teste de duração espelhado com contagem de janelas de dano. Testes de navegação e sobreposição no menu de 1280×800.

## 01/01/2027 — v0.0.25 experimental

- Novo botão Pharaoh.exe · Solo β. Múmias e escaravelhos avançam por duas rotas. Destrua os dois obeliscos de uma rota e derrote a Esfinge Eterna.
- O ritual solar agita a areia e reforça a magia. O minimapa, a pausa e o histórico identificam o Egito.
- O retorno à base ganhou contagem regressiva e um círculo sob o herói. A cura mostra pequenas cruzes. Novos ícones para avisos de progressão e torres.
- Medição de desempenho com a opção egypt e de duração do 3v3 com a opção myths.

## 01/01/2027 — v0.0.24 experimental

- Menu com ícones, fontes novas e créditos. Três níveis de efeitos nas opções.
- Pontes com névoa em camadas, impactos, torres, escudos e fendas com novos detalhes.
- Cinco famílias de sons de habilidades, resposta ao navegar e variação nos ataques. Sprites preservados.
- Testes de licenças, importação e amplitude dos efeitos sonoros.

## 01/01/2027 — v0.0.23 experimental

- Quatro heróis jogáveis com animações, retratos, efeitos e parâmetros editáveis. Taurus investe e atrai inimigos. Boitatá controla o terreno com fogo. Medusa envenena e petrifica. Yeti cria uma parede de gelo e uma tempestade.
- A seleção agora reúne 13 heróis. Use a mesma versão em todos os participantes da sala privada.
- Egito · Prévia no menu apresenta o estudo de Pharaoh.exe com obeliscos, ritual, Nilo e esfinges. Neon Graveyard segue como único mapa de partida.

- Phantom abre Soul Rift no primeiro inimigo visível alinhado à mira, ignorando aliados nas duas equipes. O arco interno mostra quanto falta para a fenda fechar. Possession prioriza a tropa na direção escolhida.
- A névoa impede que o E de Frank e o de Phantom selecionem alvos ocultos. Um aliado na mesma névoa pode revelar o alvo.
- A bênção de Ankh preserva escudos mais fortes. O bot protege aliados feridos até durante o combate contra tropas. Phantom procura uma tropa para possuir enquanto luta contra heróis.
- Bots feridos tentam escapar do foco de uma torre ainda resistente e continuam atacando enquanto estão ao alcance. Podem voltar ao cerco quando a onda aliada absorve os tiros.

## 01/01/2027 — v0.0.22 experimental

- Ao recuar, Banshee empurra o perseguidor, Lycan reduz seu dano e Ankh pode usar o escudo. Os bots verificam alcance, silêncio, vida e recarga.
- Um comando rejeitado preserva a habilidade antecipada. A interface indica a janela de antecipação, a fila, o custo em vida e a carga das passivas.
- Nome e marcador dourados identificam o jogador no mapa. As barras mostram a proteção adicional. Escudos e o pulso da Banshee ganharam novos efeitos.
- Gancho Eletromagnético descreve os 90 px adicionais do agarrão de Frank. Preço e efeito preservados.

- O Histórico mostra a duração média do 3v3 com bots e quantas partidas concluídas ficaram entre 15 e 25 minutos nos últimos 50 registros deste computador. Os dados anteriores continuam disponíveis e podem incluir versões diferentes.

## 31/12/2026 — v0.0.21 experimental

- Neon Graveyard recupera 25% da altura perdida no ajuste anterior. O salto curto passa de 25% para 43,75% do original. Segurar continua acionando a subida entre rotas.
- Os bots escolhem habilidades conforme o alcance, a vida, a recarga e o alvo. Atiradores antecipam o movimento, Phantom pode possuir tropas e o time tenta escapar do golpe marcado da base.
- Q, E e ultimate aceitam o último toque nos 100 ms finais da recarga. A mira fica registrada e o lançamento continua sujeito às regras da habilidade.
- O E de Frank só entra em recarga ao encontrar alvo válido. Uma seta indica a direção do arremesso. O painel avisa sobre a área de impacto da base e mostra controles e recargas em rede.

## 31/12/2026 — v0.0.20 experimental

- 3v3 com 7.200 de vida por torre e 24.750 por base. Seis simulações documentadas no guia de testes.
- Tab compara equipamentos e talentos das equipes em tempo real. G abre talentos. Em rede o anfitrião valida as escolhas sem pausar a sala.
- Seleção com descrições das habilidades dos nove heróis. Nova mira, indicador de alcance do ataque básico, custo de vida efetivo, efeitos de impacto, avisos de controle, ouro e recargas. Salto aceita o toque até 100 ms antes de pousar.
- Resumo com retrato, inventário e estatísticas. Histórico local das 50 partidas mais recentes de Neon Graveyard.

## 31/12/2026 — v0.0.19 experimental

- Salto físico 75% mais baixo em Neon Graveyard. Câmera original restaurada. Toque para pular, segure W, ↑ ou A do controle nas passagens para subir. S ou ↓ permite descer nas pontes e passagens. Bases sólidas.
- Bots de ataque à distância recuam atirando, mantêm espaço e avançam com o alvo. Lutadores corpo a corpo priorizam heróis próximos e pressionam dentro do alcance. Ambos evitam perseguir inimigos sob uma torre sem cobertura.
- Retratos no minimapa com contorno da equipe e destaque dourado local. A visão compartilhada continua respeitando a névoa.

## 31/12/2026 — v0.0.18 experimental

- A câmera acompanha 25% da altura do salto em Neon Graveyard, limitada a 215 px de distância vertical do herói. A física não mudou.
- A sala privada prepara texturas em paralelo, mostra o progresso e bloqueia cliques repetidos. F3 calcula FPS com os quadros recentes e reinicia a medição ao mudar de rodada.
- O teste de duelo agora passa pelo menu e mede a abertura e os primeiros comandos de cada rodada separadamente.

## 31/12/2026 — v0.0.17 experimental

- Menu animado de Neon Graveyard, controles e opções antes da partida. Música inicial a 30%, com preferência salva respeitada. Nova opção de reduzir movimento e flashes.
- Nove retratos na seleção e no HUD. Vida, experiência, habilidades, ouro, inventário e eventos da equipe no mapa. Placas de vida separadas no combate próximo e botões no resultado local.
- Passos, golpes, conjuração, projéteis, impactos, unidades e tiros de defesa com novas animações e sinais sonoros. Névoa, plataformas móveis, treino e arena local revisados. Regras de combate preservadas.

## 31/12/2026 — v0.0.16 experimental

- Neon Graveyard 3v3 com bots ou em rede inicia com 7.200 de vida por torre e 22.000 no Guardião e no Coveiro. Modos menores preservam 2.400 e 5.500.
- Minimapa integrado ao HUD do mapa. Mostra equipes, jogador, tropas, criaturas neutras, estruturas, danos, pontes e enquadramento da câmera. Respeita a visão compartilhada.
- Quatro simulações completas, novas verificações de névoa no cliente vermelho e testes do minimapa. Resultados na seção 8 de PLAYTEST_GUIDE.md.

## 31/12/2026 — v0.0.15 experimental

- Bots priorizam alvos vulneráveis, ignoram torres bloqueadas, avaliam ameaças e retornam para proteger a base. Feridos, recuam e usam o mesmo retorno canalizado dos jogadores.
- Compras e talentos na base usam os recursos de cada bot e o nível da equipe. O parâmetro Retreat Ratio no Inspetor de bot_graveyard define o recuo inicial, com padrão de 22% da vida.
- Correção do movimento após morte por sangramento. Testes de estratégia e duração em tests/bot_strategy.gd e tests/bot_duration.gd.
- Sem alteração de dano, vida das estruturas ou preços. O roteiro de medição e os resultados estão em PLAYTEST_GUIDE.md.

## 31/12/2026 — v0.0.14 experimental

- O 3v3 offline agora usa a mesma simulação de equipes do mapa em rede. O jogador e os bots podem se enfrentar e receber ataques das defesas. A loja local continua pausando a partida.
- Cinco bots usam as passagens das torres, seguem rotas, respeitam a névoa e avançam sobre o objetivo após a abertura da base. Os níveis seguem o XP de cada equipe.
- Morrer suspende as colisões e encerra agarrões e investidas. O reinício mantém os seis personagens escolhidos. Sem alteração nos valores de balanceamento.
- Testes de partida, ciclos de morte, golpe final e reinício em tests/bot_match.gd e tests/bot_stability.gd.

## 31/12/2026 — v0.0.13 experimental

- Sala privada 3v3 com seis pessoas, escolha entre nove heróis, sorteio compartilhado e retorno à seleção. Apenas Neon Graveyard está habilitado. Duelo e partidas de mapa com dois ou quatro participantes continuam disponíveis.
- Anfitrião controla objetivos, tropas, combate, loja, progressão, visão das pontes e retomada de convidados. Pacotes grandes são divididos e comandos antigos expiram.
- Painel da equipe, novo cenário da arena 3v3, golpes de curta distância, recuo de disparos, impactos e pousos. Sprites e ajustes de balanceamento preservados.
- Incluídos os ajustes do Gemini nos bots e a biblioteca experimental de efeitos sonoros, ainda sem ligação com o combate.

## 31/12/2026 — Teste de rede da v0.0.12

- O anfitrião pausa o duelo se o convidado cair. O jogo tenta recuperar a mesma rodada automaticamente por até 30 segundos, com a sala e as duas instâncias abertas.
- O convidado vê os efeitos de Q, projéteis, bombas, minas, ondas e números de dano a partir do estado do anfitrião. A onda de Frank desaparece após o alcance efetivo.
- Esc encerra o duelo privado e mantém os dois jogadores na sala. A revanche ignora mensagens de partidas anteriores.
- F3 exibe a rodada e o ping. O convidado recebe a vida final no placar, a fenda de Phantom, a investida do Lycan e a carga de passivas.
- Os dois jogadores precisam usar a mesma versão do teste de rede.

## 31/12/2026 — v0.0.12 experimental

- Seleção de Jack, Cerberus e bots usa os identificadores dos personagens ao entrar em Neon Graveyard.
- Testes de alcance, perfuração, auras, queimadura e descida central adaptados aos ajustes do Gemini. O teste de desempenho aguarda a liberação do MP3.

## 31/12/2026 — v0.0.11 experimental

- Banshee, Cerberus e Jack entram na seleção com os sprites 4×2 do Gemini. A sala privada permite escolher entre nove heróis e mantém seis vagas.
- T alterna o herói no treino. Q e E usam habilidades e Espaço ativa a ultimate a partir do nível 12.

## 31/12/2026 — v0.0.10 experimental

- Passagens de rota nas torres, base e pontes sólidas, acesso ao Coveiro após abrir uma rota. Testes de queda e pouso atualizados para a geometria real.
- Novos testes de Hurricane, Magnetic Grip, alcance básico de 310 px e Mira Crepuscular com exceção de +80 px. Saci tem 309 px.
- 24 exclusivos ativados para os quatro heróis iniciais, seis heróis animados, arena contra bots, sala e duelo experimental em rede local.
- Testes reproduzíveis e limitações em [MSG-023](PASSAGEM.md). A v0.0.9 foi registrada no commit 889765f.

## 30/12/2026 — v0.0.9

Q perfurante, loja mantém seleção, controle A/B, revanche, escolha 3v3, resumo da partida e medição gráfica. Ver MSG-002.

## 30/12/2026 — v0.0.8 em validação

- Neon Graveyard adaptado, névoa nas pontes, três neutros, passagens verticais, torres e Coveiro ajustados.
- Base protegida, retorno por F e [HELLSHOP](ITEMS.md) com 20 ícones, inventário e revenda. Música contínua entre menu e fase.
- Lycan revisado, restrição de ultimates contra estruturas, Phantom e Ankh experimentais e arena de equipes.
- Exportação Windows e 227 verificações automáticas aprovadas. [Diário de testes e retomada](PASSAGEM.md) e [tarefas compartilhadas](TAREFAS.md).

## 30/12/2026 — v0.0.7 local

- Descida com um toque, nome e vida sobre o herói, menu, diagnóstico e duelo local com teclado e controle.

## 30/12/2026 — v0.0.6 em validação

Travessias móveis e passagens junto às torres, proteção contra autoataques distantes, progressão da equipe, moedas, talentos e painel de compras. [Roteiro de teste](ROADMAP.md).

Repetidos os sete comandos da v0.0.5 e acrescentados os seguintes testes na Godot 4.8 para Windows.

~~~text
godot --headless --path . --fixed-fps 60 --script res://tests/passages.gd
godot --headless --path . --fixed-fps 60 --script res://tests/progression.gd
~~~

Todos retornaram 0, sem erros ou avisos na validação final. Passaram 147 verificações (111 anteriores, 16 de travessias e alcance, 20 de progressão). Os quatro perfis subiram e desceram pelos pisos. A plataforma em movimento aceitou subida e descida. A torre só perdeu 18 HP quando Vesper estava dentro no disparo e no impacto. A lança de fora causou 68. XP por presença, 105 + 30 + 30, coleta única de 40 + 12 + 12, preservação de Gold, talentos, nível 12 e compra única passaram em simulação. Testes sem janela, com aliados virtuais. Faltam avaliação visual, controle físico e partida com amigos.

## 30/12/2026 — v0.0.5 em validação

F5 abre Neon Graveyard com duas rotas, ondas, neutros, névoa, torres, barreiras, retorno, chefes defensivos e resultado. O treino continua em scenes/main.tscn por F6. [Roteiro](ROADMAP.md).

~~~text
godot --headless --path . --import
godot --headless --path . --quit-after 5
godot --headless --path . --fixed-fps 60 --script res://tests/movement.gd
godot --headless --path . --fixed-fps 60 --script res://tests/combat.gd
godot --headless --path . --fixed-fps 60 --script res://tests/skills.gd
godot --headless --path . --fixed-fps 60 --script res://tests/keyboard_skills.gd
godot --headless --path . --fixed-fps 60 --script res://tests/world.gd
~~~

Godot 4.8 no Windows. Após a falha de gravação segura no ambiente restrito, a execução final externa retornou 0 nos sete comandos. Passaram 17 + 21 + 29 + 16 + 28 verificações. VIS-01 confirmou visão de dentro e ocultação de fora. TWR-01 verificou prioridade das tropas, retaliação por evento simulado, ausência de regeneração e reforço da torre interna. CORE-01 manteve o chefe selado após uma queda em cada rota. Uma rota limpa liberou o chefe e apenas a barreira correspondente. Com uma torre restante, 100 pontos causaram 80 de dano. A derrota do chefe registrou vitória.

O teste usa posições e dano controlados para isolar regras. Sem partida completa manual, duelo real, medição de FPS, validação gráfica ou Steam Deck.

## 30/12/2026 — Revisão de Frank e Q na v0.0.4

Ruptura Sísmica substitui Overload. Adicionados efeitos próprios aos quatro Q, mensagens de ativação e recarga e indicador de snare. Antes da alteração, os quatro Q já causavam dano no teste de teclado simulado com alvo ao alcance. O golpe de Frank não possuía desenho próprio e a lança da Vesper usava o desenho do ataque básico.

Além dos comandos abaixo, executar `godot --headless --path . --fixed-fps 60 --script res://tests/keyboard_skills.gd`. Com Q simulado, vida inicial de 400 passou para 361, 332, 335 e 358 com Lycan, Vesper, Frank e Saci, respectivamente, antes dos pulsos de sangramento. A onda reduziu a vida para 220 e o alvo caminhou até o limite de 24 px, voltando a andar livremente após o efeito. A avaliação visual e o teclado físico continuam pendentes.

## 30/12/2026 — v0.0.4 em validação

Quatro passivas, oito habilidades e quatro ultimates no treino solo. Vida, recargas e efeitos visíveis. O alvo permite deslocamento, sangramento, enfraquecimento e atordoamento. Comandos e roteiro no [plano](ROADMAP.md).

~~~text
godot --headless --path . --import
godot --headless --path . --quit-after 5
godot --headless --path . --fixed-fps 60 --script res://tests/movement.gd
godot --headless --path . --fixed-fps 60 --script res://tests/combat.gd
godot --headless --path . --fixed-fps 60 --script res://tests/skills.gd
~~~

Godot 4.8 no Windows. Após erro de gravação segura no ambiente restrito, repetição externa sem erros. Os cinco comandos retornaram 0. Passaram 17 verificações de movimento, 21 de combate e 29 de habilidades. Como esperado, nível 11 bloqueou a ultimate e nível 12 permitiu ativação. A lança reduziu dois alvos de 400 para 332 cada. O tornado suspendeu o golpe simulado durante o atordoamento e o golpe voltou após a expiração. Trocar de perfil em pleno disparo preservou o dano sem curar o novo herói.

Testes sem janela. Faltam avaliação visual, dispositivos físicos, equilíbrio e validação entre heróis. COM-02 parcial, sem root, freeze ou blind nos quatro kits. O treino não simula uma partida completa.

## 30/12/2026 — v0.0.3 em validação

Treino em F5 com quatro perfis, mira livre, ataques físicos, projéteis, recarga, dano visível e alvo reutilizável. TestArena original acessível por F6. Sem artes definitivas.

~~~text
godot --headless --path . --import
godot --headless --path . --quit-after 5
godot --headless --path . --fixed-fps 60 --script res://tests/combat.gd
godot --headless --path . --fixed-fps 60 --script res://tests/movement.gd
~~~

Godot 4.8 no Windows. Após falha de gravação segura no ambiente restrito, a execução final fora dele terminou sem erros, código 0 nos quatro comandos. Passaram 21 verificações de treino e 17 de movimento. O teste de mouse passou após converter as coordenadas simuladas para a escala da janela. Como esperado, o alvo caiu de 400 para 368, 350, 286 e 260 pontos após um acerto de cada perfil. Recarga bloqueou repetição e parede de 2 px interceptou o disparo. Os quatro perfis alcançaram a plataforma inferior. Vesper limitou a queda a 115 px/s. Faltam testes físicos desta versão, rotas alternativas de Frank, avaliação visual, balanceamento e efeitos de controle.

## 30/12/2026 — v0.0.2 sobre 015c183

Main instancia TestArena com dois níveis elevados, sólidos, plataformas atravessáveis e transporte móvel. Personagem provisório com entrada local separada da física, perfil editável e câmera lateral. Sem combate, inimigos ou arte final.

Na raiz do projeto, com Godot 4.8 estável para Windows, os três comandos terminaram com código 0 na validação final.

~~~text
godot --headless --path . --import
godot --headless --path . --quit-after 3
godot --headless --path . --fixed-fps 60 --script res://tests/movement.gd
~~~

Importação repetida fora do ambiente restrito após erro de gravação segura, sem erro na repetição. Inicialização por três iterações. Após a troca de controles, as 17 verificações passaram. W e seta para cima saltam. Espaço aciona apenas a ação reservada para a futura ultimate. Eventos simulados de teclado e controle moveram o corpo nos dois sentidos, subiram do chão (centro em y≈506) ao apoio (y≈366) e desceram de volta. Gravidade dobrada resultou em y≈411 após 14 passos, dentro da faixa esperada de 400–430. Chão e teto sólidos bloquearam o corpo.

MOV-02 passou. O boneco manteve apoio em 250 passos com percurso superior a 290 px. A tolerância inicial de 6 px falhou ao mudar a fase de embarque. A variação relativa medida foi 7,1333 px, dentro do limite de 7,854 px calculado pelo deslocamento máximo de um passo em cada sentido. Conferir suavidade na janela. Sem medição de desempenho ou teste físico de dispositivos, exportação ou Steam Deck. [Roteiro manual](ROADMAP.md).

## 30/12/2026 — Preparação local sobre a8df013

- Convertido o GDD v1.0 em Markdown com 32 tabelas e 18 imagens. Preservado o DOCX original.
- Criados AGENTS.md, plano, registro de decisões e histórico. Organizadas pastas de cenas, sistemas, entrada, dados, recursos visuais e sonoros e testes.
- Definida a cena principal vazia scenes/main.tscn. Nenhum script, controle ou sistema de gameplay implementado.

### Validação na cópia

Com Godot 4.8 estável no Windows, usando uma pasta temporária para preferências do editor, os comandos abaixo terminaram com código 0, como esperado.

~~~text
godot --headless --path . --import
godot --headless --path . --quit-after 3
~~~

O nome godot representa o executável local. O teste confirma importação e três iterações sem interface gráfica. Janela, renderização, dispositivos, exportação e Steam Deck ainda não foram avaliados. Nenhum caso de gameplay do capítulo 16 foi executado.
