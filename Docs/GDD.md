GAME DESIGN DOCUMENT

# HELLAWIN

MOBA de plataforma 2D, monstros clássicos e folclore em um futuro sobrenatural

![Referência visual de HELLAWIN](figuras/image1.jpg)

> Arte promocional fornecida pelo criador. Conceito visual, não captura do jogo.

VERSÃO 1.0  /  30 DE DEZEMBRO DE 2026

Documento-base de pré-produção. Destinado ao criador, aos agentes de desenvolvimento e aos futuros colaboradores.

One hell of a win.

## Como utilizar este documento

HELLAWIN começa como projeto pessoal, com arquitetura preparada para eventual lançamento comercial. A primeira entrega é um protótipo Godot offline, não um MOBA comercial completo.

**APROVADO**  —  Regras expressamente estabelecidas pelo criador, incluindo as 36 respostas da entrevista. Mudanças exigem confirmação.

**EXPERIMENTAL**  —  Propostas de design e valores de teste; implementar de modo configurável e validar com partidas.

**EM ABERTO**  —  Decisões não fechadas; não converter em regra definitiva por conveniência técnica.

### Mapa do documento

| Capítulos | Conteúdo |
| --- | --- |
| 1–3 / pp. 3–5 | Visão, estrutura de partida, combate e efeitos |
| 4–6 / pp. 6–9 | Movimentação, progressão, economia e equipamentos |
| 7–8 / pp. 10–12 | Mapas, torres, barreiras, stealth e Living Core |
| 9–10 / pp. 13–15 | Interface, arte, identidade e referências |
| 11 / pp. 16–29 | Catálogo de 13 heróis, fichas conceituais e prioridades |
| 12–15 / pp. 30–34 | Protótipo, arquitetura, fluxo com IA e roadmap |
| 16 / pp. 35–36 | Registro de pendências e testes de aceitação |

### Controle de versão

Fonte primária: histórico de criação de HELLAWIN, respostas do criador à entrevista de pré-produção e imagens fornecidas. As regras mais recentes prevalecem sobre sugestões anteriores. Uma ultimate por herói substitui os conceitos antigos de duas ultimates; os quatro heróis do protótipo substituem listas anteriores.

As artes são originais do projeto conforme fornecidas e servem como referência, não como sprites finalizados. Não copiar personagens, mapas ou interfaces de outros jogos. Confira direitos de uso comercial antes de publicar.

## 1. Visão e pilares

**APROVADO**  —  MOBA competitivo de plataforma 2D, com monstros clássicos e folclore mundial reinterpretados como guerreiros cyberpunk, capazes de usar tecnologia e magia.

**APROVADO**  —  Fácil de aprender, difícil de dominar. Equilibrar habilidade mecânica, estratégia de equipe, diversidade de builds e coordenação de habilidades. Público híbrido, casual e competitivo.

**APROVADO**  —  Tom divertido, irreverente, gótico estilizado, épico e competitivo. Lore e narrativa ficam para depois; não são requisitos do protótipo.

### Pilares de gameplay

| Pilar | Experiência desejada |
| --- | --- |
| Combate de plataforma | Mira precisa, mobilidade própria de cada monstro, controle vertical e reação rápida. |
| Estratégia coletiva | Rotas, jungles disputáveis, torres, proteção territorial, níveis compartilhados. |
| Identidade de builds | Talentos por nível e equipamentos individuais, sem obrigar composições de classes. |
| Economia territorial | Contribuição, presença, Gold físico disputável e compartilhamento. |
| Finalização | Boss defensivo temático, fortalecido pelas torres restantes. |

### Referências de gênero, não especificações a copiar

Awesomenauts: lateralidade, plataforma e economia. Heroes of the Storm: nível coletivo, talentos e diversidade de mapas. HELLAWIN diferencia-se pelo folclore cyberpunk, Gold físico, saltos exclusivos, Living Core e arte anime semi-Chibi própria.

**EM ABERTO**  —  Monetização, modelo de lançamento, nome comercial e direitos de distribuição, narrativa e trilha final. Possível música original de Monsters Within, misturando rock, eletrônica e motivos culturais.

## 2. Estrutura da partida

**APROVADO**  —  3v3; duração desejada de 15–25 min; duas rotas; seleção sem repetição de heróis na partida quando o elenco for suficientemente variado. Classes principais fixas, builds flexíveis, composição livre.

### Ciclo principal

| Etapa | Ação e recompensa |
| --- | --- |
| Preparação | Escolher herói, entrar na base e planejar rota. |
| Farm | Eliminar creeps e neutros; XP da equipe, Gold individual e compartilhado. |
| Confronto | Utilizar ataque, duas habilidades e salto; controlar zonas e recursos. |
| Progressão | Comprar itens, escolher talentos nos marcos e desbloquear ultimate no nível 12. |
| Cerco | Destruir torres da rota; segunda torre se fortalece; reduzir bônus do boss. |
| Finalização | Limpar uma lane para acessar o Living Core e derrotá-lo; vitória imediata como hipótese de implementação. |

**APROVADO**  —  Morte não causa perda de Gold ao jogador. Adversários ganham XP e Gold. Respawn cresce conforme nível coletivo e possui limite máximo a definir.

**EXPERIMENTAL**  —  Respawn inicial curto, crescimento gradual e teto configurável; registrar tempo real de retorno à luta. Base para recuperação e compras, se a loja for restrita à base.

**EM ABERTO**  —  Recompensas por abate e assistência, detalhes da proteção de respawn, distribuição de abates, respawn exato, empate/desconexões, renda passiva, retorno à base, regras de seleção antes de ter elenco suficiente. Não impor meta, mas monitorar composições dominantes.

## 3. Combate e efeitos

**APROVADO**  —  Ritmo rápido/intermediário; combates longos apenas por builds, suporte ou gameplay avançada. Mira livre 360° no mouse, equivalente no controle. Passiva, ataque básico, duas skills, ultimate única, salto independente. Sem mana; habilidades limitadas por cooldown.

**APROVADO**  —  Ataque básico de dano físico como regra; habilidades e magias com dano elemental. Sem reações elementais combinatórias entre habilidades: combos resultam de timing, posição e estratégia do time.

**EXPERIMENTAL**  —  TTK de teste de 3–8 s de combate efetivo; atributos básicos: HP, regen, ataque, poder elemental, velocidade de ataque, armadura, defesa elemental, movimento, penetração, cooldown, lifesteal e resistência a debuffs. Sem números definitivos.

| Efeito | Semântica de implementação proposta |
| --- | --- |
| Stun | Impede ação e deslocamento. |
| Root | Impede movimento; permite ações compatíveis. |
| Snare | Restrição de movimento; diferenciar de Root e Slow. |
| DoT / Burn | Dano periódico; Burn é queimadura elemental. |
| Freeze | Stun com redução de dano recebido enquanto congelado. |
| Fear | Fuga forçada; direção e duração configuráveis. |
| Armor reduction | Reduz armadura durante efeito. |
| Shield | Absorve dano até expirar ou esgotar capacidade. |
| Silence | Impede habilidades; definir interação com passiva. |
| Heal / Lifesteal | Recuperação direta / proporcional ao dano elegível. |
| Slow | Reduz velocidade de movimento. |
| Blind | Escurece a tela, com animação de olho central; ataques básicos erram. |

> A lista de efeitos é aprovada. Knockback/atração são deslocamentos forçados experimentais, usados nos kits de alguns personagens. Detalhes operacionais além dos explicitados pelo criador são experimentais: duração, empilhamento, imunidade, redução de dano do Freeze, tipo de dano elegível e resistência a controle.

## 4. Movimentação e geometria

**APROVADO**  —  Colisão total entre heróis de ambos os times. Salto é natural ao personagem, sem ocupar habilidade. Plataformas sólidas, one-way (atravessáveis por baixo e por comando de descida), móveis e barreiras são fundamentais.

| Herói do protótipo | Identidade de salto | Risco a testar |
| --- | --- | --- |
| Lycan | Explosivo, longo, horizontal. | Alcance excessivo e fuga gratuita. |
| Vesper | Salto com planeio e controle aéreo. | Atirar fora do alcance dos lutadores. |
| Frank | Baixo, curto e pesado. | Acesso a rotas e gargalos. |
| Saci | Impulso de vento, mobilidade e controle. | Aceleração e saltos dominantes. |

**EXPERIMENTAL**  —  Física por personagem: aceleração, velocidade máxima, força vertical, gravidade, controle aéreo, quantidade de impulsos, queda, inércia, tamanho de colisão. Ajustar separadamente, sem normalizar saltos por itens. Usar rotas alternativas para personagens pesados.

### Controles de referência

| Ação | Teclado e mouse (teste) | Controle (teste) |
| --- | --- | --- |
| Andar / mirar | A/D + mouse | Analógico esquerdo / direito |
| Salto / descer | W ou ↑ / S ou ↓ | A / baixo |
| Ataque básico | Clique esquerdo | Gatilho direito |
| Skill A / B | Q / E | LB / RB |
| Ultimate | Espaço | Y |
| Retorno / loja na base | F | View |

**EM ABERTO**  —  Precisão do analógico, assistência de mira, deadzone, rebind, colisão com tropas, empurrões e passagem em gargalos, alcance de câmera, coyote time, salto variável e regras de projéteis por geometria.

## 5. Progressão coletiva

**APROVADO**  —  Níveis 1–15 por equipe; atributos sobem aproximadamente 1–3% por nível, além dos talentos. XP exige presença de ao menos um jogador aliado próximo à criatura quando morre.

| Nível | Desbloqueio | Escolhas |
| --- | --- | --- |
| 1 | Kit básico: passiva, ataque, duas habilidades e salto. | — |
| 3 | Primeiro talento | Preferencialmente 3 |
| 6 | Segundo talento | Preferencialmente 3 |
| 9 | Terceiro talento | Preferencialmente 3 |
| 12 | Ultimate exclusiva do personagem | Automático; única |
| 15 | Ascensão: grande power spike ou melhoria da ultimate | Preferencialmente 3 |

São cinco marcos de progressão (3, 6, 9, 12 e 15), com quatro escolhas e uma ultimate automática. Três opções em cada escolha geram até 81 combinações teóricas, antes de itens. A quantidade pode variar conforme o personagem.

**EXPERIMENTAL**  —  Talentos alteram principalmente mecânicas; itens aumentam principalmente atributos, embora exclusivos possam alterar habilidades. Testar o crescimento de atributo em 2% linear por nível antes de decidir fórmula definitiva; 1.000 HP viraria 1.280 no nível 15.

**APROVADO**  —  Comeback: quando a diferença entre equipes for grande, o time atrás recebe levemente mais XP e Gold. Não deve apagar a vantagem conquistada.

**EM ABERTO**  —  XP por tipo de criatura/abate/torre/objetivo, raio de presença, ganho por torre, limiar e teto de comeback, multiplicadores por nível, se crescimento é linear ou composto, talentos reversíveis e atributos escaláveis. Avaliar níveis 12 e 15 como janelas de poder.

## 6. Economia — regras de Gold

**APROVADO**  —  Sem dependência de last hit. A recompensa principal considera contribuição relevante, dano, participação recente e proximidade. Cada outro aliado recebe 30% do Gold principal, mesmo se distante. Bônus individual de 5% para o last hit certeiro; não anula o método de contribuição.

**APROVADO**  —  Sem jogador elegível próximo, Gold sempre cai no chão, mesmo se um jogador distante causou todo o dano. Morte por neutro ou torre sem crédito de contribuição gera drop disputável por ambos os times, com redução de 60%. Coleta de drop também compartilha 30%.

| Exemplo (base 100 G) | Principal | Aliados (cada) | Total |
| --- | --- | --- | --- |
| Crédito direto, sem bônus | 100 | 30 | 160 |
| Crédito direto + last hit do mesmo jogador | 105 | 30 | 165 |
| Drop ambiental coletado | 40 | 12 | 64 |
| Drop não coletado | 0 | 0 | 0 |

> Valores de exemplo. Regra experimental: o bônus de last hit não entra no compartilhamento; se outro aliado der último golpe, ele recebe os 5 G e sua cota normal. Caso haja conflito entre drop por torre e crédito por contribuição, priorizar crédito elegível próximo; confirmar antes de congelar a regra.

### Algoritmo proposto para Codex

- Registrar dano e participação em cada criatura, com origem e time; registrar quem está vivo e dentro do raio no momento da morte.

- Selecionar candidato elegível pela contribuição; se existir, creditar uma vez ao jogador, distribuir 30% a cada aliado e avaliar bônus last hit.

- Sem candidato, criar um único pickup com 40% do valor-base. Permitir coleta por ambas as equipes, sem duplicação; compartilhar somente após coleta.

- Processar XP separadamente da economia. Aplicar multiplicador de comeback apenas conforme regra configurada; contabilizar eventos e arredondamento de forma consistente.

**EM ABERTO**  —  Raio, janela, desempate, suporte como contribuição, drop com presença sem contribuição, last hit distante/por invocação, duração do drop, coleta simultânea, arredondamento, aplicação do bônus de comeback e renda passiva.

## 6.1 Loja e especialização

**APROVADO**  —  20 itens universais e 6 exclusivos por personagem. Cada herói terá 26 opções. Com 13 heróis: 98 itens distintos potenciais (20 + 78 exclusivos). Entre os efeitos desejados: lifesteal no autoataque, movimento, defesas física/elemental e redução percentual da duração de debuffs.

### HELLSHOP

Consulte o [catálogo de 20 itens](ITEMS.md). Seis espaços, sem duplicatas, revenda progressiva de 50%, 25% e 15%. Loja somente na base invulnerável. Segurar F por três segundos sem dano retorna à base. Pressionar F na base abre a loja. Cura gradual de 30% por segundo em teste.

Os [24 exclusivos experimentais](EXCLUSIVES.md) dos quatro heróis iniciais usam as mesmas vagas. Equipamentos de outro perfil ficam inativos e podem ser vendidos. Preços e efeitos em balanceamento. Sem monetização.

## 7. Mapas — Neon Graveyard

![Referência visual de 7. Mapas — Neon Graveyard](figuras/image2.jpg)

> Neon Graveyard — referência do campo de batalha fornecida pelo criador. A versão alternativa é idêntica em conteúdo.

**APROVADO**  —  Duas rotas, jungles próximas às torres ou em posições comuns para incentivar confrontos coletivos; creeps temáticos; estruturas e boss de acordo com o cenário.

**APROVADO**  —  Ondas curtas aumentam até limite fixo de aproximadamente 3–5 criaturas por turno. Zumbis e esqueletos no cemitério; múmias e esfinges no Egito. Eventos simples e objetivos regulares coexistem.

**EXPERIMENTAL**  —  Blood Moon: durante janela anunciada, dano mágico aumenta 30% para ambas as equipes. Duração, periodicidade, afetação de estruturas e definição de dano mágico/elemental precisam de teste. Não introduzir minigames complexos.

Base e pontes sólidas. A troca de rota é feita nas passagens próximas às torres. A eliminação de uma dupla de torres libera o acesso central ao Coveiro. A Mira Crepuscular da Vesper permite 80 px extras além do teto de ataque básico de 310 px, sem dispensar a proteção defensiva da torre.

Ultimates não causam dano a estruturas, salvo autorização explícita na habilidade. Ataques básicos de herói exigem alcance defensivo da torre no disparo e no impacto.

Layout em teste com névoa nas pontes e três neutros na caverna, base esquerda/azul e direita/vermelha, rotas superior e inferior, uma conexão vertical central, áreas neutras contestadas e zonas de stealth. Plataformas atravessáveis e móveis, barreiras e alternativas de acesso para heróis de salto curto.

**EM ABERTO**  —  Dimensões, número e espaçamento de torres, duração das ondas, comportamento e recompensa dos neutros, avisos de eventos, geometria simétrica ou espelhada e escala final.

## 7.1 Biblioteca de mapas futuros

Os mapas abaixo são conceitos do histórico, não compromissos de lançamento. Reutilizar sistemas centrais e trocar geometria, arte, criaturas, objetivo e Living Core. Prioridade: apenas Neon Graveyard no protótipo; Egito como candidato a segundo mapa.

| Mapa | Tropas / tema | Evento ou objetivo sugerido | Boss conceitual |
| --- | --- | --- | --- |
| Neon Graveyard | Zumbis, esqueletos | Blood Moon / criptas | Gravekeeper |
| Pharaoh.exe | Múmias, escaravelhos, esfinges | Tempestade / ritual | Eternal Sphinx |
| Amazon.exe | Criaturas vegetais, onças espectrais | Wild Awakening / neutros | Anhangá |
| FrankenCorp | Mutantes, drones, autômatos | Overcharge / reatores | Project Omega |
| Blood District | Servos, morcegos, gárgulas | Altar / ciclo de iluminação | Crimson King |
| Nightmare Park | Marionetes, brinquedos | Atrações e mecanismos | Laughing King |
| Deadman’s Bay | Piratas, sereias, crustáceos | Marés / canhões | Kraken |
| Oni Protocol | Onis, tengus, espíritos | Santuários / portais | Demon Shogun |
| The Void | Cultistas, aberrações | Fendas e gravidade | Nameless One |
| Poltergeist Hotel | Fantasmas e armaduras | Elevadores / ectoplasma | A definir |
| Sector 51 | Alienígenas e drones | Campos antigravidade | A definir |
| Frozen Wasteland | Criaturas glaciais | Gelo / nevasca | Gigante de gelo |
| Olympus.exe | Criaturas mitológicas | A definir | Hidra |

**EXPERIMENTAL**  —  Eventos anunciados, simétricos ou com regras iguais entre equipes, de fácil compreensão. Evitar condições aleatórias que decidam partidas por sorte. Não conceder vantagem automática a heróis do mapa de origem.

## 8. Defesa, visão e Living Core

**APROVADO**  —  Torres priorizam creeps; se herói inimigo atacar herói aliado dentro da zona protegida, a torre redireciona ao agressor. Munição infinita, sem cura ou regeneração. A primeira torre destruída aumenta dano e HP da segunda da mesma lane. Bônus não definido; parametrizar separadamente do Living Core.

**APROVADO**  —  Barreiras mágicas protegem contra magias e ataques e deixam passar aliados; desaparecem quando as torres equivalentes da lane caem. Respawn possui proteção permanente.

**APROVADO**  —  Stealth ambiental: quem está fora não vê ocupantes; quem está dentro vê exterior e todos os personagens da mesma zona, inclusive adversários. Não acrescentar revelação por ataques ou sensores sem aprovação.

**EXPERIMENTAL**  —  Em teste offline usar visão por perspectiva, câmera individual/split-screen ou observador selecionável. Em rede, não enviar estado oculto a cliente não autorizado. Bloquear ataques através da barreira nos dois sentidos como hipótese para evitar abuso.

### Living Core

**APROVADO**  —  Cada mapa possui boss único no lugar de núcleo estático. Duas variantes temáticas, uma por time. Acesso somente após limpar uma lane inteira. Cada torre restante concede cerca de +25% defesa e ataque. Boss combate ativamente com kit semelhante a um personagem e crowd control.

| Torres de pé (exemplo 4) | Bônus aditivo de ataque | Defesa relativa* | Acesso |
| --- | --- | --- | --- |
| 4 | +100% | 2,00× | Bloqueado |
| 3 | +75% | 1,75× | Bloqueado |
| 2 | +50% | 1,50× | Só se mesma lane limpa |
| 1 | +25% | 1,25× | Liberado |
| 0 | 0% | 1,00× | Liberado |

> * Hipótese: multiplicador de vida efetiva, não redução direta de 25 pontos percentuais de dano por torre. Fórmula final pendente, nunca tornar boss invulnerável com bônus de defesa.

**EXPERIMENTAL**  —  Gravekeeper: golpe de pá, onda de choque terrestre sinalizada, mãos esqueléticas com root, invocação de esqueletos. Restrição à arena, habilidade de fim de vida e regen fora de combate em debate. Evitar ataques impossíveis de desviar por um herói pesado.

## 9. Interface e alvo visual de gameplay

![Referência visual de 9. Interface e alvo visual de gameplay](figuras/image3.jpg)

> Prancha de gameplay conceitual fornecida pelo criador; demonstração de intenção, não frame do protótipo.

### HUD: requisitos funcionais

- Topo: níveis e XP coletivos, placar, relógio e torres restantes; retratos/respawn conforme espaço.

- Heróis: vida, indicador de equipe e estados de controle; projéteis e efeitos legíveis, sem ocultar silhuetas. HUD inferior: ataque, skills A/B, cooldowns, ultimate bloqueada até 12, Gold individual, itens e talentos 3–6–9–12–15.

- Loja e talentos: telas independentes e navegáveis por mouse e controle. Tooltips objetivos; informar atributos, efeitos, custo e condições.

- Boss: barra de vida, telegraph de ataque e quantidade de torres vinculadas. Exibir Gold no chão como objeto físico.

**EXPERIMENTAL**  —  Câmera lateral acompanhando personagem; exibir setor do mapa, não comprimir todo cenário. Minimapa, contraste reduzido no fundo, distinção de plataforma sólida/one-way/móvel; equipe por contorno/indicador sem trocar paleta individual.

**EM ABERTO**  —  Escala de sprites e HUD, acessibilidade de cores, navegação Steam Deck, câmera de co-op local e restrição de informação por perspectiva, comportamento de janelas de compra.

## 10. Art Bible — identidade visual

![Referência visual de 10. Art Bible — identidade visual](figuras/image4.png)

> Logo de referência fornecida; grafia canônica no documento: HELLAWIN.

Monstros clássicos e lendas de múltiplas culturas, reimaginados em tecnologia integrada à anatomia e à magia. Estética 2D desenhada à mão, anime e semi-Chibi, com cabeças avantajadas, olhos expressivos, contornos limpos, cel shading e silhuetas fortes. Humor sem infantilização, terror sem realismo gráfico.

| Paleta institucional | Uso |
| --- | --- |
| Laranja infernal / ouro | Marca, foco, detalhes de energia. |
| Roxo arcano / midnight | Ambientes, sombras, magia. |
| Ciano / vermelho | Identificação funcional das equipes. |
| Paleta individual | Preservar a identidade de cada herói. |

> Referências de marca incluem “One Hell of a Win” e “Monsters never die. They respawn.”; slogan definitivo não foi fechado. Não substituir a logo apresentada por recriação automática.

## 10.1 Referências promocionais e produção de assets

![Referência visual de 10.1 Referências promocionais e produção de assets](figuras/image5.jpg)

> Arte coletiva promocional — campeões do Neon Graveyard.

### Pipeline visual

As fichas de conceito não são sprites prontos. Produzir vistas laterais, fundo transparente, escala consistente, pivô nos pés/centro, hitboxes e hurtboxes independentes da arte. Separar cenários em camadas de parallax e superfícies de colisão.

Animação híbrida: rig 2D para movimentos repetíveis e quadros/efeitos manuais para expressões e golpes especiais. Priorizar idle, corrida, salto, queda, aterrissagem, ataque, skills A/B, ultimate, hit, morte e respawn. Preservar anatomias específicas: uma perna do Saci, Cerberus com três cabeças, Boitatá sem membros, Curupira em mula sem cabeça, Jack em cavalo com cabeça.

**EXPERIMENTAL**  —  Começar com formas e sprites provisórios; refinar somente após validar física e combate. Som provisório opcional. Direção musical indefinida.

## 11. Catálogo de personagens

13 conceitos visuais selecionados, quatro no protótipo. Classes principais fixas, builds flexíveis. Os kits das fichas são propostas de implementação, salvo as ideias explicitamente aprovadas (Saci, salto individual, kit padrão e uma ultimate). Cada ficha escolhe uma única ultimate experimental dentre os conceitos anteriores, para evitar duplicação de trabalho.

| Herói | Arquétipo principal | Fase |
| --- | --- | --- |
| Lycan | Assassino corpo a corpo | Protótipo |
| Vesper | Atiradora | Protótipo |
| Frank | Tanque / iniciador | Protótipo |
| Saci | Controlador móvel | Protótipo |
| Phantom | Mago | Expansão |
| Ankh | Suporte | Expansão |
| Curupira | Lutador montado | Expansão |
| Boitatá | Mago territorial | Expansão |
| Cerberus | Lutador elemental | Jogável experimental v0.0.11 |
| Banshee | Controladora antimagia | Jogável experimental v0.0.11 |
| Jack | Artilheiro móvel | Jogável experimental v0.0.11 |
| Taurus | Lutador pesado | Expansão |
| Medusa | Atiradora / controle | Expansão |

Yeti é candidato adicional apoiado conceitualmente, mas sem referência individual disponível neste conjunto; kit sugerido: punhos frios, bola de neve crescente, parede de gelo, tempestade glacial; salto pesado de altura moderada. Outros candidatos do histórico: Zed, Hex, Iara, Cuca, Mapinguari, Boto, Corpo-Seco, Kitsune, Oni, Kappa, Reaper, Gargo, Gill, Null, Dolly, Mimic e demais criaturas mitológicas. Não pertencem ao escopo aprovado do protótipo.

## LYCAN — The Apex Predator

Assassino / lutador — ELENCO DO PROTÓTIPO

![Referência visual de LYCAN — The Apex Predator](figuras/image6.jpg)

> Ficha visual fornecida. Nomes, parâmetros e kit textual abaixo são experimentais; arte não constitui regra de habilidade.

Garras de plasma, pelagem cinza, lenço laranja; salto explosivo e horizontal.

| Slot | Proposta de habilidade |
| --- | --- |
| Ataque | Cyber Claws: golpes rápidos de garras. |
| Passiva | Blood Scent: aceleração na direção de inimigos feridos visíveis. |
| Skill A | Savage Rush atravessa inimigos até o alcance máximo, com um impacto e sangramento por alvo. Barreiras interrompem a investida. |
| Skill B | Primal Howl: reduz dano próximo e acelera ataques próprios. |
| Ultimate (12) | Blood Moon: 50% de resistência a todos os danos, 20% de dreno nos ataques e magias, +25% de velocidade de ataque e aura de +10% para aliados próximos. |

> Seis itens exclusivos — propostas (efeitos e preços a detalhar): Claws, Lunar Implant, Predator Sensors, Hydraulic Tendons, Rabies Injector, Beast Cortex.

> Objetivo de teste: Investida, perseguição e salto; testar alcance vs. Vesper.

## VESPER — The Crimson Heiress

Atiradora / duelista — ELENCO DO PROTÓTIPO

![Referência visual de VESPER — The Crimson Heiress](figuras/image7.jpg)

> Ficha visual fornecida. Nomes, parâmetros e kit textual abaixo são experimentais; arte não constitui regra de habilidade.

Vampira adulta, cabelo prateado, pistolas carmesim; salto com planeio, sem invulnerabilidade.

| Slot | Proposta de habilidade |
| --- | --- |
| Ataque | Blood Pistols: disparos com mira livre. |
| Passiva | Hemophagia: lifesteal em dano elegível. |
| Skill A | Crimson Lance: disparo perfurante. |
| Skill B | Blood Pact: sacrifica vida por bônus de ataque (validar sem recurso de mana). |
| Ultimate (12) | Scarlet Eclipse: enxame de morcegos drena vida. |

> Seis itens exclusivos — propostas (efeitos e preços a detalhar): Blood Chambers, Crimson Barrel, Bat Mantle, Vital Converter, Silver Trigger, Sanguine Seal.

> Objetivo de teste: Mira no controle, projéteis e planeio; testar sustentação.

## FRANK — The Living Reactor

Tanque / iniciador — ELENCO DO PROTÓTIPO

![Referência visual de FRANK — The Living Reactor](figuras/image8.jpg)

> Ficha visual fornecida. Nomes, parâmetros e kit textual abaixo são experimentais; arte não constitui regra de habilidade.

Corpo robusto, punhos hidráulicos e reator verde; salto curto e pesado.

| Slot | Proposta de habilidade |
| --- | --- |
| Ataque | Hydraulic Fists: golpes lentos e fortes. |
| Passiva | Living Battery: dano recebido fortalece efeito seguinte; não é custo de habilidade. |
| Skill A | Thunder Slam: impacto elétrico e lançamento para cima. |
| Skill B | Magnetic Grip agarra o inimigo mais próximo em 120 px, causa quatro choques em 2 s e arremessa na direção da mira. |
| Ultimate (12) | Soco no chão que gera uma onda de choque na direção do alvo, com dano alto e snare (aprovado pelo criador). Nome experimental: Ruptura Sísmica. |

> Seis itens exclusivos — propostas (efeitos e preços a detalhar): Tesla Coil, Hydraulic Plates, Core Capacitor, Magnet Driver, Reactor Shield, Heavy Bearings.

> Objetivo de teste: Colisão, resistência, defesa e controle; garantir acesso a plataformas.

## SACI — The Chaos Rider

Controlador móvel — ELENCO DO PROTÓTIPO

![Referência visual de SACI — The Chaos Rider](figuras/image9.jpg)

> Ficha visual fornecida. Nomes, parâmetros e kit textual abaixo são experimentais; arte não constitui regra de habilidade.

Uma perna, gorro vermelho, magia de vento; salto impulsionado e ótimo controle aéreo.

| Slot | Proposta de habilidade |
| --- | --- |
| Ataque | Wind Shot: projétil de ar comprimido. |
| Passiva | Mischief: movimento fortalece próximo ataque. |
| Skill A | Twister: tornado lançado que ergue e atordoa inimigos (ideia aprovada). |
| Skill B | Wind Rider: tornado em si mesmo aumenta velocidade (ideia aprovada; respeitar colisão total). |
| Ultimate (12) | Hurricane avança, empurra e causa dano periódico. Ao expirar, reduz em 30% a velocidade dos atingidos por 2,5 s. |

> Seis itens exclusivos — propostas (efeitos e preços a detalhar): Kinetic Boot, Red Cap Rune, Wind Conduit, Air Compressor, Leaf Charm, Cyclone Amplifier.

> Objetivo de teste: Duração do stun, ganho de velocidade, contra-ataque e coleta de Gold.

## PHANTOM — The Digital Haunting

Mago / controlador — ELENCO DE EXPANSÃO

![Referência visual de PHANTOM — The Digital Haunting](figuras/image10.jpg)

> Ficha visual fornecida. Nomes, parâmetros e kit textual abaixo são experimentais; arte não constitui regra de habilidade.

Capuz arredondado e olhos ciano; levitação, descida controlada.

| Slot | Proposta de habilidade |
| --- | --- |
| Ataque | Ectoplasmic Pulse: projétil espectral. |
| Passiva | Residual Haunting: marcas fortalecem ataque seguinte. |
| Skill A | Soul Rift: zona de dano periódico. |
| Skill B | Possession: controle temporário de creep. |
| Ultimate (12) | System Crash: interrompe canalizações e silencia em área. |

> Seis itens exclusivos — propostas (efeitos e preços a detalhar): Ectoplasm Core, Rift Lens, Ghost Circuit, Spectral Cloak, Possession Node, Void Charm.

> Objetivo de teste: Visão, controle aéreo e comportamento de tropas.

## ANKH — The Eternal Pharaoh

Suporte / controlador — ELENCO DE EXPANSÃO

![Referência visual de ANKH — The Eternal Pharaoh](figuras/image11.jpg)

> Ficha visual fornecida. Nomes, parâmetros e kit textual abaixo são experimentais; arte não constitui regra de habilidade.

Múmia dourada e turquesa; impulso vertical por bandagens.

| Slot | Proposta de habilidade |
| --- | --- |
| Ataque | Cursed Staff: projétil amaldiçoado. |
| Passiva | Eternal Curse: reduz recuperação de inimigos atingidos. |
| Skill A | Binding Wraps: root por bandagens. |
| Skill B | Pharaoh’s Blessing: escudo aliado. |
| Ultimate (12) | Eternal Prison: sarcófagos espectrais incapacitam. |

> Seis itens exclusivos — propostas (efeitos e preços a detalhar): Royal Ankh, Nano Wraps, Solar Jewel, Pharaoh Seal, Ancient Plate, Curse Amplifier.

> Objetivo de teste: Escudos, root, suporte e contribuição ao farm a definir.

## CURUPIRA — The Wild Hunt

Lutador / iniciador — ELENCO DE EXPANSÃO

![Referência visual de CURUPIRA — The Wild Hunt](figuras/image12.jpg)

> Ficha visual fornecida. Nomes, parâmetros e kit textual abaixo são experimentais; arte não constitui regra de habilidade.

Cabelos de fogo, pés invertidos, lança viva, montado na Mula sem Cabeça; arco horizontal.

| Slot | Proposta de habilidade |
| --- | --- |
| Ataque | Wild Spear: golpes de lança. |
| Passiva | False Tracks: pegadas invertidas após stealth (sem revelar posição). |
| Skill A | Headless Charge: investida e empurrão. |
| Skill B | Nature’s Trap: raízes que aprisionam. |
| Ultimate (12) | Forest’s Revenge: região de raízes hostis, dano e slow. |

> Seis itens exclusivos — propostas (efeitos e preços a detalhar): Living Spear, Root Weave, Ember Saddle, Wild Hooves, Forest Charm, Trail Module.

> Objetivo de teste: Leitura da montaria, colisão e armadilhas; distinguir de Jack.

## BOITATÁ — The Eternal Wildfire

Mago territorial — ELENCO DE EXPANSÃO

![Referência visual de BOITATÁ — The Eternal Wildfire](figuras/image13.jpg)

> Ficha visual fornecida. Nomes, parâmetros e kit textual abaixo são experimentais; arte não constitui regra de habilidade.

Serpente sem membros, escamas obsidianas, olhos místicos e fogo laranja-turquesa; salto de mola.

| Slot | Proposta de habilidade |
| --- | --- |
| Ataque | Ember Breath: rajadas curtas. |
| Passiva | Eternal Embers: acúmulos de queimadura. |
| Skill A | Wildfire: onda de fogo incendeia chão. |
| Skill B | Blazing Coil: espiral flamejante avança e causa dano por contato. |
| Ultimate (12) | Eternal Inferno: forma serpentina colossal temporária. |

> Seis itens exclusivos — propostas (efeitos e preços a detalhar): Obsidian Plate, Mystic Eye, Ember Core, Heat Coil, Flame Jet, Ancient Spark.

> Objetivo de teste: Forma compacta normal; hitbox e área da transformação.

## CERBERUS — The Triple Threat

Lutador elemental — ELENCO DE EXPANSÃO

![Referência visual de CERBERUS — The Triple Threat](figuras/image14.jpg)

> Ficha visual fornecida. Nomes, parâmetros e kit textual abaixo são experimentais; arte não constitui regra de habilidade.

Cão de três cabeças (fogo, gelo, raio), um corpo e quatro patas; salto longo quadrúpede.

| Slot | Proposta de habilidade |
| --- | --- |
| Ataque | Elemental Fang: mordida, efeito da cabeça dominante; ataque básico físico. |
| Passiva | Three Souls: bônus distinto por cabeça, sem custo de mana. |
| Skill A | Elemental Breath: ataque conforme cabeça ativa. |
| Skill B | Triple Shift: alterna cabeça dominante. |
| Ultimate (12) | Unleash Hell: três ataques elementais simultâneos, sem reação combinatória. |

> Seis itens exclusivos — propostas (efeitos e preços a detalhar): Pyro Collar, Cryo Collar, Volt Collar, Triple Core, Armored Paws, Gatekeeper Plate.

> Objetivo de teste: Legibilidade de cabeça ativa; três elementos dentro do próprio kit.

## BANSHEE — The Last Scream

Maga / controladora — ELENCO DE EXPANSÃO

![Referência visual de BANSHEE — The Last Scream](figuras/image15.jpg)

> Ficha visual fornecida. Nomes, parâmetros e kit textual abaixo são experimentais; arte não constitui regra de habilidade.

Fantasma feminina, amplificadores sonoros, cabelo prata-lavanda; flutuação descendente longa.

| Slot | Proposta de habilidade |
| --- | --- |
| Ataque | Echo: projéteis sonoros (ataque básico físico por regra; visual não determina escola). |
| Passiva | Resonance: acúmulo amplifica próximo dano de habilidade. |
| Skill A | Death Scream: cone que interrompe habilidade em execução. |
| Skill B | Sonic Pulse: onda circular que repele. |
| Ultimate (12) | Requiem: grito contínuo com dano e silêncio periódico. |

> Seis itens exclusivos — propostas (efeitos e preços a detalhar): Resonance Choker, Echo Driver, Sonic Lens, Spectral Speaker, Wave Core, Drift Module.

> Objetivo de teste: Telegraph, interrupção e duração do silêncio.

## JACK — The Headless Bomber

Artilheiro móvel — ELENCO DE EXPANSÃO

![Referência visual de JACK — The Headless Bomber](figuras/image16.jpg)

> Ficha visual fornecida. Nomes, parâmetros e kit textual abaixo são experimentais; arte não constitui regra de habilidade.

Cavaleiro com abóbora destacável, cavalo espectral com cabeça; salto horizontal longo.

| Slot | Proposta de habilidade |
| --- | --- |
| Ataque | Pumpkin Bomb: bombas em trajetória parabólica. |
| Passiva | Trick or Treat: movimento potencializa próximo ataque. |
| Skill A | Jack-O-Barrage: três bombas em posições diferentes. |
| Skill B | Ghost Ride: acelera montaria e deixa minas. |
| Ultimate (12) | Halloween Havoc: cavalgada aérea com bombardeio. |

> Seis itens exclusivos — propostas (efeitos e preços a detalhar): Pumpkin Shell, Bomb Fuse, Spectral Saddle, Ghost Shoes, Mine Capsule, Arc Trigger.

> Objetivo de teste: Mira de arco, dano de cerco e mobilidade; distinto de Curupira.

## TAURUS — The Labyrinth Breaker

Lutador pesado — ELENCO DE EXPANSÃO

![Referência visual de TAURUS — The Labyrinth Breaker](figuras/image17.jpg)

> Ficha visual fornecida. Nomes, parâmetros e kit textual abaixo são experimentais; arte não constitui regra de habilidade.

Minotauro de machado gravitacional, chifres reforçados; salto baixo com impulso horizontal.

| Slot | Proposta de habilidade |
| --- | --- |
| Ataque | Labyrinth Axe: ataques amplos frontais. |
| Passiva | Momentum: corrida fortalece próximo ataque. |
| Skill A | Horn Charge: empurrão; stun contra terreno sólido. |
| Skill B | Gravity Cleave: golpe circular que atrai ligeiramente. |
| Ultimate (12) | Unstoppable Fury: investida prolongada resistente a controle. |

> Seis itens exclusivos — propostas (efeitos e preços a detalhar): Bronze Horns, Gravity Axe, Labyrinth Plate, Bull Hooves, Impact Core, Momentum Ring.

> Objetivo de teste: Gargalos, knockback e colisão; sem combinação elemental.

## MEDUSA — The Fatal Gaze

Atiradora / controladora — ELENCO DE EXPANSÃO

![Referência visual de MEDUSA — The Fatal Gaze](figuras/image18.jpg)

> Ficha visual fornecida. Nomes, parâmetros e kit textual abaixo são experimentais; arte não constitui regra de habilidade.

Górgona de cauda serpentina, arco dourado e serpentes vivas; salto vertical por compressão.

| Slot | Proposta de habilidade |
| --- | --- |
| Ataque | Venom Arrow: flechas físicas com veneno (efeito). |
| Passiva | Toxic Beauty: acúmulos de veneno amplificam ataque básico. |
| Skill A | Serpent Swarm: pequenas serpentes perseguidoras. |
| Skill B | Corrosive Shot: área venenosa e slow. |
| Ultimate (12) | Petrifying Gaze: petrificação de quem olha para ela; sinalização antecipada. |

> Seis itens exclusivos — propostas (efeitos e preços a detalhar): Gorgon Bow, Venom Chamber, Golden Scales, Serpent Lens, Coil Implant, Petrify Rune.

> Objetivo de teste: Orientação do alvo, aviso visual e contra-ataque.

## 12. Protótipo Godot — escopo e critérios

**APROVADO**  —  Começar diretamente na Godot, PC Windows e Steam Deck como plataformas prioritárias. Testes individuais e com amigos. Criador iniciante, dedica 7–15 h/semana (1–3 h/dia), atua entre desenvolvedor assistido e supervisor. Hardware atual suficiente para começar, não aferido.

### Primeiro milestone: arena funcional offline

| Escopo | Critério mínimo |
| --- | --- |
| Mapa | Uma versão graybox do Neon Graveyard; duas rotas, plataformas sólidas, one-way e móveis, stealth e barreiras. |
| Heróis | Lycan, Vesper, Frank e Saci; escolha de personagem, físicas distintas, ataque, duas skills, passiva e ultimate. |
| Teste | Solo com alvos de treino, comandos de debug e creeps; dois jogadores locais quando pronto; sem bots de heróis inicialmente. |
| Partida | Torres, ondas, neutros, XP e Gold; respawn, talentos, itens reduzidos para teste, boss e vitória. |
| Interface | HUD com vida, XP/time, Gold, cooldown, talentos e loja; magnitudes configuráveis. |
| Plataforma | Windows primeiro; controle desde início; testar exportação/execução em Steam Deck em etapa dedicada. |

**EXPERIMENTAL**  —  Começar por Lycan e Vesper, acrescentar Frank e Saci. Até expansão para seis heróis, simular equipes incompletas (1v1/2v2) e testar compartilhamento com jogadores/alvos de debug; não anunciar 3v3 completo.

**EM ABERTO**  —  Multiplayer online, matchmaking, ranqueada, arte final, lore, campanha, música final, novos mapas, monetização e bots avançados ficam fora do primeiro milestone. Escolher a ordem precisa por resultados dos testes.

## 13. Arquitetura técnica preliminar

Proposta: Godot 4 + GDScript, versão estável escolhida e registrada no projeto. Arquitetura de dados modular, simulação separada da apresentação. Nenhuma API de IA é necessária para executar partidas.

| Módulo / cena | Responsabilidade e interface |
| --- | --- |
| MatchController | Estado da partida, relógio, equipes, vitória, reset; não calcula dano. |
| TeamState | XP, nível coletivo, contagem de torres, multiplicador comeback. |
| Hero / Movement | CharacterBody2D, input abstrato, física, salto, colisão; fonte de posição única. |
| Stats / CombatResolver | Atributos, dano físico/elemental, escudo, cura, resistência e evento de morte. |
| Ability / StatusEffect | Cooldown, alvo, projétil, área, duração e aplicação/remoção de efeito. |
| Creep / WaveSpawner | Ondas configuráveis por rota, navegação simples e morte. |
| Economy / GoldPickup | Contribuição, elegibilidade, recompensa, compartilhamento e coleta atômica. |
| Tower / Barrier / Core | Prioridades, fortalece segunda torre, acessos, bônus e ações do boss. |
| Visibility / StealthZone | Regra de visibilidade por observador e mesma zona; separada de render e física. |
| Inventory / TalentSystem | Compra, slot, efeitos dos itens, desbloqueios e escolhas idempotentes. |
| HUD / DebugPanel | Somente apresentação e comandos de teste validados, sem alterar diretamente dados de combate. |

Recursos .tres sugeridos: HeroDefinition, MovementProfile, AbilityDefinition, StatusEffectDefinition, ItemDefinition, TalentDefinition, MapDefinition, CreepDefinition, EconomyRules, ProgressionRules e Tower/CoreConfig. Usar IDs estáveis, valores ajustáveis no Inspector, eventos explícitos e comentários para o criador.

## 13.1 Estrutura de repositório e networking

| Caminho sugerido | Propósito |
| --- | --- |
| project.godot | Configuração, InputMap e cenas iniciais. |
| docs/ | GDD, decisões, roadmap, changelog, instruções para agentes. |
| scenes/heroes/ | Cena base e cenas específicas; nós visuais separados. |
| scenes/maps/ | Arena, plataformas, barreiras, spawn e pontos neutros. |
| scenes/ui/ | HUD, seleção, loja, talentos e painel de teste. |
| scripts/systems/ | Regras comuns de combate, XP, Gold, visão e partida. |
| data/ | Recursos configuráveis de heróis, itens, níveis, mapa e boss. |
| assets/ | Arte provisória e final, som, fontes; registrar licenças. |
| tests/ | Cenas de teste e testes automatizados sem render quando possível. |

### Preparar para multiplayer futuro, sem antecipar toda a infraestrutura

Simulação deve aceitar comandos de input separados de animações e UI. Estado de equipa, Gold, dano, mortes e vitória têm uma autoridade única. Futuramente, servidor autoritativo valida movimentação, cooldowns, recompensa, pickup e visão; clientes usam interpolação, previsão e reconciliação se necessário.

Não tornar visibilidade apenas uma transparência gráfica: evitar que informação oculta seja entregue ao cliente adversário. No offline, observar perspectiva selecionada ou viewport separado. Avaliar ENet e execução headless após validar jogo local. Não contratar servidor nesta fase.

### Qualidade técnica

- Valores de balanceamento centralizados, sem números mágicos duplicados em scripts.

- Registre alterações de regras, preserve save de configuração e IDs. Evite dependências desnecessárias.

- Teste uma alteração por vez. Regressões de XP/Gold, colisões, cooldown e regras de vitória são bloqueadoras.

- Meta experimental: 60 FPS estáveis nas condições-alvo; medir frame time, física, lag e responsividade no PC e Steam Deck.

## 14. Produção com Codex e Gemini

Ferramentas iniciais: Godot, GDScript, Git/GitHub Desktop, Codex para implementação, ChatGPT para design/documentação e Gemini para revisão independente. Krita para preparação de arte e Audacity para áudio futuro. Usar assinaturas existentes; não assumir franquias ilimitadas nem comprar serviços adicionais até identificar gargalo.

### Fluxo de trabalho por tarefa

1. Criador escolhe uma tarefa pequena e fornece resultado esperado, exemplos e restrições do GDD.

1. Codex lê o repositório, propõe quais arquivos alterar e implementa somente o escopo.

1. Executa a cena ou teste, registra comandos, resultados e limitações; faz commit após validação.

1. Criador abre Godot, testa com mouse e controle e fornece feedback objetivo.

1. Gemini revisa diffs ou decisões complexas; evitar que dois agentes editem os mesmos arquivos simultaneamente.

1. Atualizar backlog, changelog e registro de decisões antes da próxima tarefa.

### Instrução inicial reutilizável ao Codex

Leia o GDD HELLAWIN v1.0 e os documentos em docs/. Trate Aprovado como requisito; Experimental como parâmetro ajustável; Em aberto como decisão a solicitar ou hipótese claramente rotulada. Não recrie ativos de jogos existentes. Implemente apenas o milestone solicitado. Separe simulação de apresentação, mantenha dados configuráveis, não adicione dependências sem justificar. Ao terminar, liste arquivos alterados, explique o que mudou em linguagem leiga, indique como testar na Godot, reporte testes executados e pendências. Não declare sucesso se não verificou. Preserve versão funcional no Git.

### Primeira tarefa concreta

Criar um projeto Godot vazio e uma TestArena com duas alturas de plataformas, um hero controlador de input e parâmetros de salto configuráveis. Sem inimigos, inventário, servidor ou arte definitiva. Critério: andar, pular, atravessar por baixo, descer voluntariamente, permanecer em plataforma móvel e testar teclado e controle.

## 15. Roadmap de produção

Estimativas experimentais de esforço humano, não prazos garantidos. Com 7–15 h/semana, cerca de 100 h equivalem a 7–15 semanas de dedicação, sem contar obstáculos técnicos e retrabalho.

| Etapa | h estimadas | Entrega / aprovação |
| --- | --- | --- |
| 0. Configuração | 6 | Godot, Git, projeto abre e executa; instruções simples. |
| 1. Movimentação | 14 | Graybox; colisões, plataformas, saltos, input e câmera. |
| 2. Combate | 20 | Lycan e Vesper, dano, projéteis, cooldowns, feedback; depois Frank e Saci. |
| 3. Mundo | 16 | Ondas, neutros, torres, barreiras, stealth e boss defensivo. |
| 4. Progressão | 14 | XP, Gold, pickup, comeback configurável, talentos e itens iniciais. |
| 5. Interface / local | 12 | HUD, menu, loja, painel debug; testes individuais e com amigos. |
| 6. Validação visual | 18 | Arte provisória, ajustes, regressões, primeira compilação Windows, teste de controle. |

### Evolução posterior

- 0.2: completar 6+ heróis, itens/talentos e arena de testes 3v3.

- 0.3: mapa Neon Graveyard completo, objetivos, boss e polimento da UI.

- 0.4: sprites e efeitos finais de pequena seleção; áudio e performance.

- 0.5: partidas privadas online, autoridade de servidor, visibilidade segura e reconexão.

- 0.6+: testes 3v3, balanceamento com pessoas, segundo mapa, Steam Deck, expansão de elenco.

- 1.0 comercial: somente após validar público, custo operacional, qualidade e licenças.

**EM ABERTO**  —  Detalhar calendário semanal após primeiro milestone; orçamento de novas ferramentas, servidor, publicação e arte definitiva só após demanda comprovada.

## 16. Testes de aceitação

| ID | Teste verificável |
| --- | --- |
| MOV-01 | Quatro perfis de salto são distintos; Frank alcança regiões usando rotas alternativas. |
| MOV-02 | Plataforma one-way admite subida e descida voluntária; móvel transporta herói sem travar. |
| COL-01 | Aliados e inimigos colidem, sem sobreposição persistente ou aprisionamento indevido. |
| VIS-01 | Observador fora não vê ocupante; dentro vê exterior e todos na mesma zona. |
| COM-01 | Mouse e controle miram livremente; cooldown impede reuso; sem mana. |
| COM-02 | Stun, root, freeze e blind interrompem/limitam apenas ações especificadas; efeito expira. |
| XP-01 | Pelo menos um aliado próximo concede XP coletiva; nenhum próximo não concede XP de creep. |
| GOLD-01 | Base 100, crédito correto: 100 + 30 + 30; last hit elegível +5 individual (teste da hipótese). |
| GOLD-02 | Dano alto distante sem elegível: drop 40; coletor 40, aliados 12 cada; pickup só uma vez. |
| GOLD-03 | Morte sem perda de Gold; adversário recebe XP e Gold; comeback leve apenas quando elegível. |
| TWR-01 | Torre prioriza creep, muda para agressor, não regenera. Primeira destruída fortalece segunda. |
| CORE-01 | Boss inacessível até lane limpa; bônus por torres atualizado; ataques e CC; derrota encerra partida. |
| LVL-01 | XP de equipe sincronizada; talentos em 3/6/9/15; ultimate única habilita no 12. |
| UI-01 | HUD/loja/talentos navegáveis por mouse e controle; debug reseta estado sem duplicar eventos. |

> Registrar resultado esperado, obtido e evidência. Teste específico de 3v3 após ampliar elenco. Testar partida completa sem debug quando sistemas mínimos estiverem funcionais.

## 16.1 Registro de questões em aberto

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

Critério de revisão: registrar a decisão aprovada, seu impacto, data e teste associado. Só promover uma hipótese a regra definitiva após aceitação pelo criador; revisões futuras atualizam este documento e os dados do projeto.

Encerramento: o primeiro objetivo é provar que quatro monstros com movimentação distinta, controles responsivos e habilidades simples tornam um confronto em plataformas divertido. O restante da produção depende dessa validação.
