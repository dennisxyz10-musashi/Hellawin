# HELLAWIN | Registro de decisões

## 31/12/2026 — v0.0.10

O criador aprovou os 24 exclusivos em caráter experimental e a exceção da Mira Crepuscular ao limite de 310 px. A proteção das torres continua valendo. Pontes e base sólidas, passagens próximas às torres, segundo mapa adiado. Ganho de 25% no tamanho dos desenhos dos heróis sem ampliar colisões. Planeio de Asas de Polímero 15% mais lento, Sobrecarga Estática com raio de 100 px, Bobina de Tesla acumula carga residual. São hipóteses de teste.

A simulação com estruturas cinco vezes mais resistentes foi apenas um experimento. O mapa preserva 2.400 de vida nas torres externas e 5.500 no Coveiro. Não se deve inferir duração de partidas humanas a partir de uma única estratégia automatizada.

## 30/12/2026 — Revisão v0.0.8

Estas decisões substituem os controles e parâmetros anteriores no protótipo. As regras numéricas de balanceamento permanecem experimentais.

- S ou ↓ desce sem salto. F ou View retorna após três segundos sem dano e abre a loja quando pressionado na base. Cura de 30% da vida máxima por segundo. [Catálogo e revenda](ITEMS.md).
- Oito torres com 2.400 de vida inicial, Coveiro com 5.500 e colisão de 86 × 144 px. Tropas com 120 de vida e 12 de dano a cada onda de 14 s. Neutros com 170 de vida, 16 de dano, 60 XP e 100 Gold de base, retorno em 42 s.
- Ultimates exigem permissão explícita para ferir estruturas. Lycan recebe 50% de resistência, 20% de dreno em ataques e magias, 25% de velocidade de ataque e concede 10% de velocidade de ataque aos aliados próximos.
- O criador priorizou duelo local com teclado e controle. Phantom, Ankh e 3v3 são experimentos offline. A arena de equipes usa teclado e cinco controles.
- O criador forneceu as imagens HELLSHOP, atlas de itens e referência de Neon Graveyard, além da faixa Supernatural Mischief. Arte provisória do mapa e unidades adaptada da referência. Uso local solicitado pelo criador. Licenças comerciais ainda não verificadas.

Base de 30/12/2026 conforme [GDD v1.0](GDD.md). Este índice destaca decisões que afetam o protótipo. O GDD integral conserva as ressalvas de cada regra.

| Estado | Regra ou hipótese | Impacto e verificação |
| --- | --- | --- |
| Aprovado | Alvo 3v3, duas rotas, colisão total e saltos distintos | MOV-01, MOV-02 e COL-01. O protótipo com quatro heróis ainda não valida 3v3. |
| Aprovado | Mira livre, sem mana, duas habilidades, passiva, ataque e salto independente | COM-01. Os dois tornados do Saci são ideias aprovadas. |
| Aprovado | Nível coletivo, escolhas em 3/6/9/15 e uma ultimate automática no 12 | XP-01 e LVL-01 |
| Aprovado | Contribuição, 30% para cada outro aliado e bônus individual de 5% pelo último golpe certeiro | GOLD-01 a GOLD-03. Preservar condições do capítulo 6. |
| Aprovado | Visão por zona, prioridade das torres e acesso ao boss após limpar uma rota | VIS-01, TWR-01 e CORE-01 |
| Experimental | Kits propostos, crescimento linear de 2%, tempo de combate de 3–8 s e fórmula defensiva do boss | Medir separadamente e permitir ajustes. |
| Experimental | Excluir bônus de último golpe da divisão e priorizar contribuição próxima em conflito com torre | Conferir exemplos do capítulo 6 antes de fechar GOLD-01 e GOLD-02. |

## Escolhas técnicas reversíveis desta preparação

Em 30/12/2026 foi preservada a grafia Docs do disco. O arquivo .gdignore evita importar as ilustrações como recursos do jogo. Uma cena Main vazia permite testar F5 sem criar regras. Nenhuma decisão de design mudou.

## Experimento de movimentação v0.0.2 em 30/12/2026

Em 30/12/2026 o criador substituiu Espaço por W ou ↑ para saltar e R por Espaço para a futura ultimate. MOV-02 mantém S + salto para descer. Controle sem alterações.

Um boneco provisório usa test_movement.tres. Velocidade de 320 px/s, aceleração de 2400 px/s², controle aéreo de 75% da aceleração, impulso de 800 px/s, gravidade de 1800 px/s² e queda limitada a 1000 px/s. Salto único no chão. Descer ignora apenas o apoio atravessável até o corpo passar. A combinação de descida em piso sólido não salta.

No Inspetor da TestArena, Shuttle percorre 300 px horizontais com ciclo de 4 s (Travel e Period). Câmera lateral limitada à arena. Controles de referência do capítulo 4 com zona morta de 0,30 no Mapa de Entrada. São hipóteses locais para MOV-02. Perfis dos heróis, câmera final e parâmetros definitivos continuam abertos.

## Experimentos da etapa 2 em 30/12/2026

O avanço foi autorizado após teste da movimentação. A v0.0.3 usa troca de perfil de treino por T ou direcional direito, preservando a recarga. A mira segue o mouse ou a última direção do analógico direito. Ataque contínuo enquanto pressionado, sem mana. A colisão usa uma linha na direção da mira até o primeiro corpo, inclusive terreno. Projéteis percorrem essa linha progressivamente. São hipóteses para COM-01, sem decisão definitiva sobre geometria ou balanceamento.

Nos quatro arquivos de data/heroes, Damage é dano físico em pontos, Cooldown é a espera em segundos, Reach é o alcance em pixels e Projectile Speed é a velocidade em px/s (zero para corpo a corpo). Glide Limit limita a queda em px/s enquanto o salto estiver pressionado, com zero desativado. Alvo passivo configurável no nó Target, sem recompensas.

### Kits de treino v0.0.4

O criador autorizou avançar após testar o combate básico. Os dois tornados do Saci preservam as ideias aprovadas. Os demais detalhes dos kits continuam experimentais. Nível 12 simulado apenas no treino, sem sistema de XP. A troca restaura a vida do herói e cancela bônus próprios, mantendo recargas por habilidade e efeitos já lançados. O golpe manual do alvo respeita atordoamento e enfraquecimento e deixa ao menos 1 de vida. Blood Pact exige vida superior ao custo. A passiva de Frank usa dano recebido, sem custo de vida.

Duration, Interval e Cooldown usam segundos. Reach e Passive Distance usam pixels. Speed e Impulse usam px/s. Cost, Healing, Damage e Periodic Damage usam pontos de vida. Bonus e Passive Bonus são frações (0,25 equivale a 25%). Bleed Ticks conta aplicações. Os campos são compartilhados entre habilidades e só têm efeito quando a mecânica correspondente se aplica. A lança perfura alvos, mas para no cenário. A visão de Lycan usa linha direta até o alvo de treino. Sem regras finais de defesa, visão por zona ou acúmulo de efeitos.

### Frank e visibilidade do Q em 30/12/2026

Por decisão do criador, a ultimate de descargas foi substituída por um soco no chão que emite uma onda direcional de dano alto e snare. Hipóteses editáveis em frank.tres → Ultimate incluem dano 180, alcance 720 px, velocidade 900 px/s, altura 76 px, recarga 15 s, duração 2 s e raio horizontal do snare de 24 px. A onda segue o lado horizontal da mira, exige apoio, para na borda ou parede e acerta cada alvo uma vez. Snare limita caminhada em torno do impacto e permite ataques. A definição geral continua em aberto. O Q mantém o lançamento local. O teste keyboard_skills.gd cobre entrada, recarga, colisão, direção e expiração.

### Mundo solo v0.0.5 em 30/12/2026

Etapa 3 autorizada após o teste do combate pelo criador. Valores experimentais em data/maps/neon_graveyard.tres. Distâncias em pixels, velocidades em px/s, tempos em segundos, dano e vida em pontos, bônus em frações. Duas torres por rota e equipe. Ondas de 3, 4 e depois 5 tropas por rota a cada 14 s. Zumbis de curto alcance e esqueletos de alcance maior. Tropas podem se sobrepor. Neutros retornam após 20 s. Sem XP ou Gold nesta etapa.

A queda da torre externa aumenta a vida máxima e atual da interna pelo mesmo valor adicional (30% da máxima original) e o dano em 30%. Sem regeneração. A barreira bloqueia ataques nos dois sentidos e permite passagem aliada. A barreira de retorno é permanente. A retaliação contra agressor de herói aliado usa dois intervalos de ataque em teste simulado. A névoa usa perspectiva local e não revela por ataque.

Uma rota limpa libera o chefe. Por torre restante, +25% no ataque e na vida efetiva, dividindo o dano recebido pelo multiplicador. Golpe de área anunciado a cada terceiro ataque restringe movimento. A derrota do chefe encerra a partida. O nível 12 e o retorno de 4 s são temporários até a progressão. Não há bots de heróis. Blood Moon como evento de mapa continua experimental e pendente.

### Travessias, torres e progressão v0.0.6 em 30/12/2026

O criador solicitou travessias nas plataformas móveis e perto de cada torre. Quatro pares de placas integram os dois pisos. A inferior calcula o impulso com a gravidade do perfil, a diferença de altura e Jump Clearance (px). O piso superior comum é sólido. As ligações de base e central também têm trechos atravessáveis.

Autoataques de heróis só danificam torres no alcance defensivo. A verificação usa distância, rota e barreiras no disparo e no impacto. Não depende de a torre já estar mirando o herói. Não restringe habilidades nem tropas. Teste em passages.gd.

Hipóteses da etapa 4 em data/rules/progression.tres. Nível 1 a 15, 100 XP por nível, 2% linear de vida e dano básico por nível adicional. Presença em 480 px. Tropas rendem 24 XP e 40 Gold, neutros 50 XP e 90 Gold. Maior soma de dano nos últimos 6 s entre jogadores próximos recebe o principal. Empate favorece quem atingiu a soma primeiro. O último golpe próximo recebe 5% sem alterar os 30% dos demais. Sem crédito, uma moeda de 40% fica por 35 s e pode ser coletada em 50 px. Arredondamento ao inteiro mais próximo. Déficit de 3 níveis concede 8% adicionais de XP e Gold. Retorno cresce 0,25 s por nível até 10 s.

Painel provisório com pausa solo. Três escolhas por marco, bônus acumuláveis de 8%, com 16% na ascensão. Três itens universais iniciais a 180 Gold cada, uma compra por item e bônus de 15%. O herói local mantém seus equipamentos e talentos ao trocar de perfil. O catálogo completo e os valores finais seguem abertos. O treino mantém nível 12 simulado. O mapa solo tem apenas um herói azul, portanto divisão entre jogadores e recuperação da equipe em desvantagem são validadas por simulação.

## Pendências do capítulo 16.1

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

Cada resolução futura deve indicar data, aprovação do criador, regra anterior, nova regra, impacto e teste associado.

## 30/12/2026 — v0.0.9

Q do Lycan perfura até 209 px, preservando o alcance de 950 px/s por 0,22 s. Ajustável em Reach. Passar o mouse mantém a seleção na loja. No laboratório 3v3 a primeira confirmação reserva o herói.

## 31/12/2026 — v0.0.11

Por solicitação do criador, ampliar a seleção de seis para nove personagens preservando os sprites do Gemini. O limite de participantes permanece em seis. Ver testes keyboard_skills, net_session e visual.

## 31/12/2026 — v0.0.15 experimental

A prioridade do teste foi observar como a estratégia altera o tempo de partida. Mantenha por enquanto os parâmetros aprovados de estruturas e heróis. O cronômetro usa tempo de simulação. A sexta IA só é inserida por tests/bot_duration.gd. Não usar o tempo desses confrontos automatizados como estimativa de uma partida com pessoas. A faixa desejada continua em 15 a 25 minutos.

## 31/12/2026 — v0.0.16 experimental

O criador autorizou o balanceamento da duração. Para o 3v3 em Neon Graveyard, adotamos multiplicadores de vida de 3 para torres e 4 para bases. Os dois elencos atingiram a meta e mantiveram a abertura de rota mais cedo que na alternativa 4 e 5. As propriedades tower_hp_3v3 e core_hp_3v3 ficam no recurso do mapa e são aplicadas a uma cópia para seis participantes. O reforço da segunda torre, as proteções, o dano, a economia e os valores dos modos menores permanecem iguais. Reavaliar com pessoas conforme M03-01.

## 31/12/2026 · v0.0.20 · Duração experimental e consulta de builds

Mantida a meta de 15 a 25 minutos. Após seis simulações com a nova IA, o multiplicador da base no 3v3 passou de 4 para 4,5. Torres permanecem em 3 e modos menores preservam os valores originais. Medições em PLAYTEST_GUIDE.md, seção 9. Validar M03-01 com pessoas.

Tab mostra itens e talentos de ambas as equipes durante a partida de Neon Graveyard. A posição de quem está na névoa continua filtrada pela visão compartilhada. G abre talentos. Em partidas privadas a escolha passa pela autoridade da sala na base. Usar a mesma versão nos participantes.

## 31/12/2026 · v0.0.21 · Jogabilidade experimental

A pedido do criador, devolvemos 25% da perda anterior de 75% na altura dos saltos de Neon Graveyard. A conta é 0,25 + 0,75 × 0,25 = 0,4375. O parâmetro jump_height_ratio pertence ao mapa e representa a altura relativa. Câmera, gravidade de queda, elevação nas passagens, treino e duelos preservados.

A tolerância input_grace de Skills aceita o comando dos últimos 100 ms antes de terminar a recarga. Fica apenas o último toque com a direção original. O jogo valida novamente o lançamento. Troca de herói, silêncio e incapacidade de agir cancelam a espera. O E de Frank precisa de um alvo válido antes de assumir o custo.

Ajustes do bot_world no Inspetor incluem aim_prediction (0,75), danger_reaction (0,16 s) e skill_interval (0,55 s). Os bots consideram o kit, a visão e o alcance. Nenhum bônus de dano, vida ou recursos foi adicionado.

## 01/01/2027 · v0.0.23 · Alvos e proteção

Soul Rift usa a direção normalizada até o limite da habilidade ou a primeira barreira. O primeiro inimigo visível com centro a até 33% do raio da área em relação à linha de mira antecipa o ponto de impacto. A área continua causando dano periódico a quem entrar nela. A seleção de Possession usa o alinhamento com a mira e a distância para desempatar. Sem tropa válida, não há custo ou recarga. O agarrão de Frank mantém a preferência pelo alvo visível mais próximo.

A bênção de Ankh preserva o valor e a duração de escudos superiores. Proteções iguais ficam com a maior duração. A bênção substitui proteções menores pelo valor e duração da habilidade.

O parâmetro tower_retreat_ratio no Inspetor de bot_world começa em 0,50 da vida máxima. Contra uma torre acima de 25% de vida que esteja mirando o próprio bot, ele se afasta e pode continuar atirando dentro do alcance. A retirada geral por vida crítica continua usando retreat_ratio.

## 01/01/2027 · Elenco experimental e Egito

Os IDs 9 a 12 correspondem a Taurus, Boitatá, Medusa e Yeti. Os nove IDs anteriores permanecem iguais. Valores em data/heroes, editáveis pelo Inspetor. As animações e os efeitos usam o material fornecido pelo Gemini. Nenhum exclusivo novo foi ativado.

- Taurus acumula Momentum correndo no chão. Q empurra e verifica barreira na direção do impacto. A ultimate resiste a controle durante a investida.
- Boitatá acumula até três queimaduras. Wildfire cobre uma faixa e a forma colossal amplia a área ofensiva sem alterar a colisão de navegação.
- Medusa acumula até três doses de veneno. Após o aviso de 0,5 s, o olhar verifica a direção da mira dos heróis. Virar para o outro lado evita o efeito.
- Yeti usa Permafrost como passiva experimental de lentidão. A parede de gelo é temporária e sólida. O teste prático deve verificar se ela atrapalha aliados em passagens estreitas.
- A prévia de Pharaoh.exe apresenta duas rotas, obeliscos, esfinges e ritual sob tempestade. Não executa a partida. O sorteio continua com Neon Graveyard.

## 01/01/2027 · v0.0.24

Usar somente recursos de origem confirmada na nova apresentação. Preservar sprites, regras e Pharaoh.exe com Esfinge Eterna, ainda em prévia. Opções de detalhe locais, sem sorteios de áudio que afetem a simulação. A licença dos novos recursos não regulariza automaticamente materiais anteriores.

## 01/01/2027 · v0.0.25 · Experimento de Pharaoh.exe

- O Solo β reaproveita as colisões e as duas rotas de Neon Graveyard. O desenho das plataformas é derivado das formas físicas. Geometria própria e rotação online dependem de validação futura.
- As regras vêm de data/maps/pharaoh_exe.tres. O ritual reutiliza o ciclo de bônus mágico existente com aviso de 5 s, intervalo de 85 s, duração de 18 s e bônus de 30%. A tempestade é visual. A visão restrita permanece nas passagens.
- Arte provisória desenhada na Godot e texturas já licenciadas. Nenhum sprite de herói alterado. A nova imagem da prévia local do Gemini permanece separada.

## 01/01/2027 · v0.0.27 · Cerco experimental do 3v3 com bots

- Na rota aberta, a partir de 13 min o reforço prioriza o ataque ao chefe. A partir de 17 min os demais bots podem convergir ao sair da base. O responsável pela defesa responde à ameaça local. O atacante próximo da vitória pode manter o ataque mesmo com pouca vida. A esquiva do golpe do chefe continua valendo.
- siege_start e siege_commit ficam no Inspetor de BotGraveyard em segundos. Sem alteração dos atributos de heróis, torres ou chefes, de recompensas ou da regra de vitória. O relógio muda decisões de IA, sem provocar dano automático.
- No histórico, siege_s mede o intervalo desde a abertura pela equipe local. Usar -1 quando a rota nunca abriu. Registros antigos permanecem legíveis.


## 01/01/2027 · v0.0.28 · M03-29 a 31

Lycan mantém a ultimate e o intervalo de 0,36 s. O dano básico experimental de 31 ainda representa 86,1 de dano bruto por segundo. Yeti ganha 10 px de alcance e Permafrost passa de 1 para 0,65 s, abaixo do intervalo básico de 0,72 s. O bot Boitatá reserva E para contato próximo, finalização ou ultimate ativa. Nenhum modificador por equipe ou cronômetro. Uma vitória em dez ensaios pede nova avaliação isolada antes de consolidar os valores. Registrar escalações permite comparar com humanos sem inventar dados de partidas antigas.

## 01/01/2027 · v0.0.29 · Alcance experimental e histórico de trios

Boitatá pode disparar o ataque básico da distância inicial do Wildfire (210 px). A hipótese é reduzir a exposição na aproximação. Lycan e Yeti ficaram fixos para isolar a mudança. A queda nas mortes do Boitatá aos 15 min foi pequena e a pressão do trio contra Banshee caiu nos dois lados. Reavaliar antes de consolidar os 210 px. Sem bônus por escalação, alterações de vida das estruturas ou vitória por cronômetro.

A composição recuperada preserva posições. O resumo agrupa os três aliados em qualquer ordem, usando apenas partidas locais válidas entre os últimos 50 registros. Registros antigos permanecem intactos.

## 01/01/2027 · v0.0.30 · Coordenação no 3v3 local

A defesa do núcleo fica com o apoio ou, na ausência dele, com o bot vivo mais próximo da linha de fundo. O jogador nunca recebe uma ordem automática. Só ameaças visíveis contam. Uma tropa na rota aberta ainda contribui para calcular a pressão da rota. Para antecipar a defesa do núcleo pela rota, a IA exige um herói rival. Uma invasão central visível continua sendo um alerta direto.

Ao sair da base, a cobertura considera aliados já presentes e heróis inimigos. Para antecipar a participação no cerco, o aliado que normalmente ficaria na outra rota consulta a pressão local e a rota de um atacante vivo que não esteja recuando. Não há bônus de atributos. O raio de defesa é ajustável no Inspetor de bot_world. A interface Tab consulta a decisão já tomada, sem alterar os comandos.

## 01/01/2027 · v0.0.31 · Efeitos de combate

Reutilizar as texturas Kenney CC0, os efeitos de cada herói e a arte graveyard_units do projeto. O atlas de unidades representa uma pose por criatura. A animação combina movimento, partes do atlas, silhuetas e texturas. Suavização em escalas menores só para as unidades. As imagens originais não foram alteradas. Nenhum pacote adicional. Os shaders locais do Vulnalux são 3D e dependem de caminhos de outro projeto.

Mira confirmada apenas após dano positivo visível. A transmissão de um golpe do núcleo diferencia aviso e impacto pelo sinal do tempo restante, sem revelar alvos ocultos. O fim visual do golpe usa 0,14 s, sem prolongar o acerto ou a recarga. Atualizar as duas pontas da sala antes de jogar.

## v0.0.32 · duelo privado

Compactar os estados periódicos com FastLZ para reduzir o tamanho dos pacotes. A restauração confiável aplica o estado diretamente. Manter a mesma versão nas duas pontas.
