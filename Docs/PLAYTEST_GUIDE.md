# HELLAWIN | Roteiro de Playtest Presencial, Controle e Rede (2 PCs)

Guia prático para validar as pendências humanas e de hardware em [TAREFAS.md](TAREFAS.md): `E5-02`, `E6-02`, `M02-02`, `M03-01` e `M05-09`.

## 1. Duelo local com 2 pessoas (`E5-02`)

- **Preparação:** conectar 1 controle físico antes de abrir `Hellawin.exe` (ou F5 na Godot).
- **Passos:**
  1. Abrir **Duelo local**.
  2. J1 (teclado) escolhe herói com `T` e confirma com `W`. J2 (controle) escolhe com direcional direito e confirma com `A`.
  3. Jogar até a tela de resultado verificando se nenhum comando de J1 interfere em J2 (e vice-versa).
  4. Acionar revanche (`Start` / `R`) e confirmar reinício limpo de vida, posição e escolha.
- **Registrar:** resultado, sensação de colisão entre heróis e qualquer interferência de entrada.

## 2. Controle físico no executável (`E6-02`)

- **Passos em `Neon Graveyard` via `Hellawin.exe`:**
  1. Analógico esquerdo (mover), direito (mira 360°), `A` (salto), baixo (descer nas passagens), `RT` (ataque), `LB/RB` (`Q/E`), `Y` (ultimate nível 12), `R3` (visão geral).
  2. Segurar `View` por 3 s sem sofrer dano para retornar à base.
  3. Pressionar `View` na base para abrir a `HELLSHOP`, navegar entre itens sem mouse, comprar 1 item, abrir **Vender**, **cancelar** a venda e confirmar que o item permanece equipado.
  4. Fechar a loja e confirmar retorno imediato ao combate.

## 3. Partida completa e balanceamento (`M02-02` e `M03-01`)

- **Verificar em 1–2 partidas completas de `Neon Graveyard`:**
  - Duração total (meta: **15–25 min**).
  - Defesa das torres (dano `2.5×` + splash `30%` em `38 px` contra creeps) e teto global de autoataque (`310 px`).
  - Evento *Blood Moon* (legibilidade do aviso no HUD e impacto do +30% mágico).
  - Leitura limpa do cenário sem linhas de guia e acesso às passagens de troca de lane.
  - Sensação dos 24 itens exclusivos e kits (incluindo novo ult do Saci e agarrão de 2 s do Frank).

## 4. Rede em 2 PCs (`M05-09` e `M05-01`)

- **Preparação:** 2 PCs na mesma rede local (ou VPN privada), porta UDP `7777` liberada no firewall do Host.
- **Passos:**
  1. PC 1 abre sala privada (`Host`), PC 2 entra pelo IP local do PC 1 (`Join`).
  2. Testar reserva de herói sem repetição e confirmação de prontidão sincronizada.
  3. Use a mesma versão de `Hellawin-Rede.exe` nos dois computadores. No duelo, pressione F3 e anote o número da rodada e o ping de cada lado após alguns segundos. Compare o início e fim do Q de Lycan e a posição da fenda de Phantom.
  4. Durante o combate, pressione Esc no convidado. Ambos devem voltar à mesma sala, com heróis reservados e sem prontidão. Confirme novamente. Repita com Esc no anfitrião.
  5. Termine duas partidas alternando o vencedor. Confira a vida final, o placar e o retorno automático à sala após quatro segundos. Cada nova rodada começa com vida cheia.
  6. Durante o duelo, interrompa a conexão do convidado mantendo os dois jogos abertos. Quando o anfitrião mostrar a contagem, confira que a vida, os personagens, as recargas e as habilidades em curso ficam pausados.
  7. Restabeleça a conexão antes do fim da contagem de 30 s. Aguarde a reconexão automática sem fechar a sala. Confira o número da rodada no F3, a vida e as recargas. Ande e ataque com o convidado. Confirme que nenhum golpe é contado duas vezes.
  8. Compare a direção da investida de Lycan, a lança de Vesper, a onda de Frank, as bombas e as minas de Jack nas duas telas. Observe se o desenho desaparece ao terminar o efeito.
  9. Em outra rodada, deixe o prazo terminar. O anfitrião deve voltar à sala com a vaga livre. Esc durante a partida é saída voluntária e encerra a rodada sem reconexão.

## 5. Neon Graveyard em rede privada

1. Use a v0.0.13 em todos os computadores. Em Sala privada, use o padrão 3v3 com seis pessoas. Para testar com dois ou quatro participantes, escolha Neon Graveyard no seletor antes de criar a sala. Conecte os convidados pelo IP local do anfitrião.
2. Confira a distribuição alternada, escolha um retrato e confirme o herói. Quando todos confirmarem, o anfitrião usa **Sortear mapa e jogar**. Verifique que todas as telas mostram o mesmo mapa e os seis heróis escolhidos. Verifique a câmera de cada jogador e as barras dos aliados no 3v3.
3. Abra a loja com F na base. Confira se uma compra altera apenas o inventário e ouro do comprador e se o restante da partida continua. Fora da base, segure F por três segundos sem tomar dano.
4. Confira XP por equipe, visão de aliados na ponte e ocultação dos adversários na névoa. Teste a interrupção da rede do convidado conforme a seção 4 e compare inventário, posições e vida após o retorno.
5. Derrube as duas torres da mesma rota e o Coveiro. Confira o vencedor em todas as telas e o retorno à sala após oito segundos. Anote latência, travamentos e diferenças entre as telas.

## 6. 3v3 contra bots no Neon Graveyard

1. Escolha um herói, confira a escalação e confirme. Use M para ver os dois aliados e três rivais saírem das bases e ocuparem as rotas.
2. Abra a loja na base com F. Confira a pausa, feche a loja e acompanhe uma onda. Entre e saia da névoa da ponte sem um inimigo dentro dela.
3. Observe se os inimigos conseguem atingir você, se os aliados ficam protegidos de seus golpes e se as torres reagem. Após morrer, confira vida, controle e colisões ao retornar.
4. Jogue até o fim. Anote os seis heróis, a rota da primeira torre destruída, o tempo até a abertura da base e o tempo até a vitória. Reinicie e confira os mesmos seis personagens com a partida zerada.

## 7. Duração automatizada do 3v3 na v0.0.15

Execute na pasta do projeto com Godot 4.8. Cada partida termina na vitória ou no limite de 1.500 segundos simulados. O teste retorna 2 se atingir o limite sem vitória. Confira também a ausência de erros no registro.

```
godot --headless --disable-render-loop --path . --fixed-fps 60 --script res://tests/bot_duration.gd -- normal
godot --headless --disable-render-loop --path . --fixed-fps 60 --script res://tests/bot_duration.gd -- extra
```

| Elenco | Primeira torre | Primeira rota aberta | Fim | Vitória |
| --- | --- | --- | --- | --- |
| normal | 2min02s | 2min43s | 6min06s | Azul |
| extra | 2min14s | 3min38s | 6min01s | Vermelho |

Elenco normal com Lycan, Frank e Phantom contra Vesper, Saci e Ankh. Elenco extra com Phantom, Cerberus e Vesper contra Banshee, Jack e Frank. O controlador de teste ocupa a vaga humana e usa as mesmas regras de vida e dano. A primeira versão da estratégia, antes do retorno defensivo à distância, terminou em 5min01s e 5min07s respectivamente. As duas medições finais continuam abaixo da faixa desejada de 15 a 25 minutos. Repetir a seção 6 com pessoas antes de concluir sobre balanceamento.

## 8. Duração e minimapa na v0.0.16

Repita os dois comandos da seção 7 para a configuração publicada. Para comparar a alternativa, acrescente `hp=4,5` depois de `normal` ou `extra`. O primeiro número multiplica a vida das torres e o segundo a das bases. O argumento opcional afeta só o ensaio. A simulação desliga a interface e mantém a física a 60 passos por segundo. Uma execução por combinação, semente 312026.

| Vida inicial de torre e base | Elenco | Primeira torre | Primeira rota aberta | Fim | Vitória |
| --- | --- | --- | --- | --- | --- |
| 7.200 e 22.000 | normal | 3min42s | 4min49s | 20min02s | Azul |
| 7.200 e 22.000 | extra | 3min44s | 5min46s | 17min12s | Vermelho |
| 9.600 e 27.500 | normal | 4min25s | 7min34s | 21min11s | Azul |
| 9.600 e 27.500 | extra | 4min42s | 9min11s | 19min27s | Vermelho |

A primeira configuração atingiu a meta com menor aumento de vida. A média dos dois tempos foi 18min37s. Validar com jogadores pela seção 6 e anotar se atacar a base continua interessante após a abertura da rota.

No canto inferior direito, o aro dourado identifica o jogador. Círculos indicam os demais heróis, quadrados representam torres e losangos representam as bases. Pontos roxos indicam criaturas neutras. Confira a barra de vida após dano, o desaparecimento da torre destruída e a área da câmera. Em uma sala privada, compare a visão das duas equipes quando alguém entra e sai de uma ponte. O minimapa deve sumir na loja, no resultado e na visão geral com M.

## 9. Duração com os bots por alcance e interface da v0.0.20

Use os comandos da seção 7 com normal e extra. Após o elenco acrescente hp=3,4 para a referência anterior ou hp=2.5,3.5 para a alternativa com menos vida. A configuração adotada corresponde a hp=3,4.5. Física a 60 Hz, semente 312026, seis bots e uma execução por par de elenco e configuração. Os ensaios de referência usaram --headless e as alternativas também usaram --disable-render-loop.

| Torre e base | Elenco | Primeira torre | Primeira rota aberta | Fim | Vitória |
| --- | --- | --- | --- | --- | --- |
| 7.200 e 22.000 | normal | 4min09s | 5min47s | 15min58s | Azul |
| 7.200 e 22.000 | extra | 3min30s | 4min47s | 14min57s | Vermelho |
| 6.000 e 19.250 | normal | 3min43s | 4min37s | 11min07s | Azul |
| 6.000 e 19.250 | extra | 3min37s | 7min42s | 13min32s | Vermelho |
| 7.200 e 24.750 | normal | 4min09s | 5min47s | 16min32s | Azul |
| 7.200 e 24.750 | extra | 3min30s | 4min47s | 15min11s | Vermelho |

Com a nova IA, só a última combinação manteve as duas partidas entre 15 e 25 minutos. A média foi de 15min51,5s. A pequena margem do elenco extra merece atenção. Repetir com participantes reais e outras composições. A simulação não mede a experiência de jogadores humanos.

### Conferência da interface

1. No 3v3, toque em Tab para comparar as duas equipes. Segure por mais de 350 ms para fechar ao soltar. Passe o ponteiro sobre um item. Confira uma compra e uma venda sem pausar o relógio.
2. Entre na névoa da ponte. O time adversário pode consultar os equipamentos e talentos, mas a posição deve sumir se nenhum adversário estiver na mesma névoa.
3. Use G para os talentos. Em rede a partida continua e a escolha exige estar na base. Use F para a loja e Esc para fechar o painel.
4. Confira a mira, os contadores dos efeitos e o salto ao pressionar até 100 ms antes do pouso. Teste controle e teclado.
5. Termine a partida, volte ao menu e abra Histórico. Compare duração, vitória e herói com o resumo. O histórico guarda até 50 resultados locais.

## 10. Testes de combate da v0.0.21

Use os comandos da seção 7 com os elencos normal e extra, sem alterar a vida das estruturas. Medição local da nova IA com seis bots, semente 312026, física a 60 Hz, uma execução por elenco.

| Elenco | Primeira torre | Primeira rota aberta | Fim | Vitória |
| --- | --- | --- | --- | --- |
| normal | 4min04s | 4min58s | 18min25s | Azul |
| extra | 2min31s | 5min27s | 15min24s | Vermelho |

As duas partidas ficaram na faixa de 15 a 25 minutos. Estes resultados não estimam a duração das partidas com jogadores. A primeira torre caiu mais cedo no elenco extra, um ponto a acompanhar nas próximas partidas.

1. No Neon Graveyard, dê um toque em W, ↑ ou A. Segure na passagem para subir de rota e use S ou ↓ para descer. O treino conserva os saltos originais.
2. No treino, escolha Frank com T. Use E longe do alvo e confira se a habilidade continua disponível. Aproxime-se, use E e mude a mira durante os choques. Observe o indicador de arremesso.
3. Com Saci, toque E nos últimos 100 ms de recarga. A habilidade deve sair uma vez após a recarga. Compare com um toque 200 ms antes do fim, que não deve disparar depois.
4. Observe se os bots à distância antecipam saltos, se Phantom usa Possession em tropas e se os atacantes saem do círculo de impacto da base. Registre casos de desperdício de habilidade e se as esquivas parecem naturais.
5. Em sala privada com versões iguais, compare o tempo do escudo, a recarga e o agarrão entre as telas. Repetir em dois PCs com teclado e controle.

## 11. Elenco e combate da v0.0.23

1. No treino, pressione T para avançar pelo elenco. Após Jack, teste os quatro novos heróis. Confira Q e E, depois Espaço no nível 12. Ao trocar de herói, a parede e as áreas anteriores devem sumir.
2. Com Taurus, corra no chão e compare o ataque carregado. Use Q em direção a uma parede. Com Boitatá, mantenha o alvo no fogo e compare o alcance durante a forma colossal.
3. Em duelo, use a ultimate da Medusa. Compare olhar diretamente e mirar no sentido oposto ao aviso. Com Yeti, registre se a parede bloqueia alguma saída após expirar.
4. No 3v3, acompanhe a bênção de Ankh em um aliado ferido, a posse de tropas e o recuo sob tiros de torre. Registre versão, composição e duração.
5. No menu inicial abra Egito · Prévia e selecione as quatro áreas. Confira a volta pelo botão e por Esc.

Amostra de referência antes da inclusão dos quatro heróis na v0.0.23 com seis bots, elenco [0,1,2,3,4,5], seed 312026. Primeira torre em 3min33s, rota aberta em 5min44s, vitória azul em 18min13s. O ensaio curto posterior com [0,9,10,11,12,4] verificou as rotas e o combate dos cinco bots durante 60 s. Os ensaios posteriores estão na seção de comparação de cerco.

## Pharaoh.exe · Solo β

No menu, selecione Pharaoh.exe · Solo β, ao lado da prévia. Teste o foco com direcional e A ou use o mouse. Pressione M para ver as duas rotas. S ou ↓ desce nas plataformas turquesa. Segure W ou ↑ nas passagens para subir. Verifique o aviso do ritual, a barra de retorno ao segurar F e a cura após chegar à base. Derrube os dois obeliscos de uma mesma rota e avance pela faixa central até a Esfinge. Confira o resultado no histórico.

Automação na Godot 4.8, na raiz do projeto:

    godot --headless --fixed-fps 60 --script res://tests/pharaoh.gd
    godot --resolution 1280x800 --script res://tests/performance.gd -- egypt
    godot --headless --fixed-fps 10 --script res://tests/bot_duration.gd -- myths

O último ensaio usa Neon Graveyard e seis bots. O código 2 sinaliza partida sem resultado válido no limite de 25 minutos. Não confundir com uma vitória.

## 3v3 · Comparação de cerco

Rodar cada combinação uma vez na mesma revisão. O teste não muda os recursos reais. Os seis assentos alternam azul e vermelho. swap troca cada par e preserva a composição por equipe.

    godot --headless --fixed-fps 10 --script res://tests/bot_duration.gd -- myths
    godot --headless --fixed-fps 10 --script res://tests/bot_duration.gd -- myths swap

CERCO informa os valores por base, azul primeiro. Divida as janelas com perda de vida pelas janelas de exposição para estimar frequência de pressão. Uma janela de um segundo pode conter mais de um golpe e inclui ataques de tropas. Não equivale a tempo de ataque contínuo. MEDICAO registra a primeira torre, a abertura de rota, a duração e o vencedor. Resultado -1 significa que nenhuma equipe venceu antes da interrupção.

Observe também os cadeados no minimapa. A destruição da segunda torre da mesma rota troca o cadeado da base por um alvo com anel dourado. A visão de inimigos continua sujeita à névoa.

## v0.0.27 · Protocolo de duração

Rode os comandos na pasta que contém project.godot. O sexto bot assume o lugar do jogador só no teste e a partida termina pela destruição do núcleo. A simulação mantém a física a 60 Hz. O limite de 25 min é apenas do teste. O jogo não declara vitória por tempo.

    godot --headless --fixed-fps 10 --script res://tests/bot_duration.gd -- myths
    godot --headless --fixed-fps 10 --script res://tests/bot_duration.gd -- myths swap
    godot --headless --fixed-fps 10 --script res://tests/bot_duration.gd -- seed=1717
    godot --headless --fixed-fps 10 --script res://tests/bot_duration.gd -- extra seed=832

O código 0 indica vitória entre 15 e 25 minutos, 2 indica ausência de resultado válido e 3 indica vitória fora da meta. A linha INVASAO conta, a cada segundo após a abertura, quantos atacantes estão nos 1040 pixels finais do lado rival. Recuos são amostras de atacantes vivos em retirada. Mortes nessa região são estimadas pela posição observada e pelo aumento no contador. Não são contagens exatas de decisões da IA.

Na partida com uma pessoa, abra Histórico após o resultado. Registre o tempo total, o intervalo após abrir a rota e a versão. O intervalo inclui mortes e deslocamentos. Não representa tempo de dano contínuo. Uma equipe derrotada pode não ter aberto a rota, situação em que o intervalo é omitido.

### Resultados em 01/01/2027

| Cenário | Semente | Primeira torre | Primeira abertura | Vitória | Vencedor | Dano na base derrotada / janelas expostas |
| --- | ---: | ---: | ---: | ---: | --- | ---: |
| myths | 312026 | 05:11 | 08:19 | 24:35 | Azul | 247 / 977 |
| myths swap | 312026 | 05:23 | 07:26 | 23:55 | Vermelho | 292 / 990 |
| padrão | 1717 | 03:33 | 05:44 | 17:09 | Azul | 156 / 686 |
| extra | 832 | 04:04 | 09:28 | 17:39 | Vermelho | 157 / 493 |

Média de 20min49,5s. Nas duas primeiras formações, frente à v0.0.25, a frequência de perda de vida da base derrotada passou de 19,4% a 25,3% e de 21,5% a 29,5%. Antes, ambas ficaram sem vencedor aos 25 min. Os registros de invasão do time vencedor foram respectivamente 614, 735, 445 e 328 jogador-segundos, dos quais 29, 48, 37 e 29 em recuo, com 65, 61, 32 e 30 mortes observadas na região. Lycan, Boitatá e Yeti venceram nos dois lados. Quatro ensaios com três elencos não garantem duração em todas as composições.


## v0.0.28 · Neon Graveyard · seis bots

    godot --headless --fixed-fps 10 --script res://tests/bot_duration.gd -- seed=312026 picks=0,5,10,1,12,2

Use mirror depois da lista para inverter lados preservando as posições. A opção antiga swap também troca rotas. Cada par de tempos mostra o trio no azul e depois no vermelho. A referência usa os atributos e IA da v0.0.27. Os ensaios da versão nova ocorreram antes da alteração da tela de seleção, que o teste ignora.

| Composição inicial | Referência | Ajustes | Resultado do trio após ajuste |
|---|---|---|---|
| 0,5,10,1,12,2 | 17:05 / 17:46 | 22:50 / 18:21 | duas derrotas |
| 0,6,10,8,12,7 | 19:13 / 24:41 | 20:33 / 21:59 | duas derrotas |
| 0,9,10,11,12,4 | — | limite 25:00 / 21:23 | sem vencedor / vitória |
| 12,5,0,1,10,2 | — | 13:49 / 16:32 | duas derrotas |
| 12,6,0,8,10,7 | — | 18:43 / 17:21 | duas derrotas |

As quatro referências terminaram em derrota. Na terceira linha o segundo tempo usa swap, não mirror. Nas primeiras três linhas Lycan cobre, Boitatá começa em cima e Yeti embaixo. Nas duas últimas Yeti cobre, Lycan começa em cima e Boitatá embaixo. Adversários por ordem de cobertura, inferior e superior nas partidas iniciais A (Ankh, Vesper, Frank), B (Banshee, Jack, Cerberus) e C (Taurus, Medusa, Phantom). Códigos de saída 2 sem vitória no limite e 3 fora da meta de duração.

No menu local escolha Yeti, Lycan e Boitatá, depois os três adversários. Troque dois ocupantes e confira os seis retratos após a partida. A presença humana altera a cobertura das rotas.

## v0.0.29 · Alcance e posição na jungle ampliada

No 3v3 local, conclua uma partida e volte à seleção. Última escalação recupera os seis participantes, inclusive a posição do jogador. Trocar dois aliados conserva o placar do trio. Substituir um aliado recalcula o placar. A amostra inclui versões e adversários diferentes dentro dos 50 registros locais. Partidas sem escalação, incompletas, privadas ou com heróis duplicados não entram. Sem histórico válido, o botão fica desabilitado.

Ensaios em Neon com seis bots, sem jogador. Comandos para repetir cada par em Godot 4.8, acrescentando mirror na segunda execução. O grupo de referência usou a mesma jungle e alcance básico de 170 px em data/heroes/boitata.tres. O grupo experimental usou 210 px. As sementes variam entre adversários, permanecendo fixas dentro de cada par.

    godot --headless --fixed-fps 10 --script res://tests/bot_duration.gd -- seed=1701 picks=0,5,10,1,12,2
    godot --headless --fixed-fps 10 --script res://tests/bot_duration.gd -- seed=2702 picks=0,6,10,8,12,7
    godot --headless --fixed-fps 10 --script res://tests/bot_duration.gd -- seed=1701 picks=10,5,0,1,12,2

Aos 15 minutos nas quatro partidas pareadas, mortes de Lycan 61 → 69, Boitatá 130 → 125 e Yeti 99 → 91. Soma do trio 290 → 285. As amostras são pequenas e os valores não demonstram vantagem consistente. A linha PRESENCA usa a ordem de picks e soma por herói os segundos observados vivo no campo adversário a menos de 1040 px da borda, com base inimiga aberta. Não mede dano causado.

| Rival e cobertura do trio | 170 px azul / vermelho | 210 px azul / vermelho |
|---|---|---|
| Ankh, Vesper, Frank · Lycan | 18:08 / 17:36 | 17:25 / 19:47 |
| Banshee, Jack, Cerberus · Lycan | 21:59 / 20:55 | limite de 25:00 / 17:12 |
| Ankh, Vesper, Frank · Boitatá | sem medição | 17:58 / 14:48 |

O trio perdeu as nove partidas concluídas. No limite de 25 min a base do trio tinha 1599 HP e a rival 18839. Quatro das seis partidas a 210 px ficaram entre 15 e 25 min. Com Lycan na cobertura, presença acumulada do trio junto à base aberta em jogador-segundos, azul / vermelho, contra Ankh 0 / 0 → 0 / 67 e contra Banshee 354 / 400 → 167 / 288. Nenhuma conclusão sobre desempenho humano.

## v0.0.30 · Coordenação de cerco e defesa

No Neon 3v3 local, abra Tab. Confira as ordens abaixo de cada bot aliado, sem revelar decisões do outro time. Ao perder as duas torres de uma rota, observe se a aproximação de um herói visível provoca uma resposta. Confira a troca de defensor após uma morte. Ao abrir uma rota, procure o aviso de cerco e veja se o reforço acompanha a equipe sem abandonar uma rota ameaçada antes do compromisso final.

Repetir os primeiros dois comandos da seção v0.0.29, com e sem mirror. Repetir os lados azuis com sementes 813 e 914, respectivamente. No ensaio sem jogador, a ordem é apoio azul, apoio vermelho, topo azul, inferior vermelho, inferior azul e topo vermelho. O bot do topo azul assume a cobertura quando o primeiro assento é humano.

Cada par da linha COORD está em ordem azul / vermelho. dupla_s soma segundos com dois ou mais aliados vivos na faixa de invasão de uma base aberta, independentemente do alvo. defesa_s soma segundos de ordem de defesa do núcleo e inclui o deslocamento até ele. trocas conta alterações de rota designada observadas em intervalos de um segundo, sem medir tempo de caminhada. São aproximações. O comando de regressão é godot --headless --fixed-fps 60 --script res://tests/bot_strategy.gd.

| Rival e lado do trio | v0.0.29 | v0.0.30 | Cerco conjunto do trio na v0.0.30 | Trocas do trio |
|---|---|---|---|---|
| Ankh, Vesper, Frank · azul | 17:25 | 18:01 | 0 s | 46 |
| Ankh, Vesper, Frank · vermelho | 19:47 | 16:44 | 0 s | 40 |
| Banshee, Jack, Cerberus · azul | limite de 25 min | 19:23 | 144 s | 39 |
| Banshee, Jack, Cerberus · vermelho | 17:12 | 20:21 | 146 s | 73 |

Lycan cobre, Boitatá inicia no topo e Yeti na rota inferior. O trio perdeu os quatro jogos novos. Contra Banshee, o total de presença individual somada na área de invasão passou de 167 a 446 jogador-segundos no azul e de 288 a 531 no vermelho. Contra Ankh ainda não houve cerco simultâneo pelo trio. Não confundir o tempo de presença com dano efetivo nem a quantidade de trocas com tempo perdido. As repetições em azul com outras sementes reproduziram os tempos e resultados e não contam como formações independentes.

Na comparação instrumental da v0.0.29 com a v0.0.30 no azul, tempo conjunto do trio contra Banshee 25 → 144 s e tempo sob ordem de defesa 499 → 222 s. Contra Ankh 0 → 0 s e 372 → 280 s, respectivamente. Os dois ensaios da v0.0.29 contra Banshee no azul saíram com código 2, sem vitória no limite.

## v0.0.31 · Galeria de combate

    godot --resolution 1152x648 --fixed-fps 60 --quit-after 3600 --script res://tests/visual.gd -- battle

Use uma cópia de teste. As imagens vão para ../build. A galeria solicita ataques e habilidades nos 13 heróis em treino e posiciona unidades para inspecionar os efeitos em detalhe alto, médio e baixo com movimento reduzido no último. São poses de teste, sem garantia de que cada tentativa de magia satisfaz os requisitos de alvo ou posição. Compare com os testes combat, skills, myths e map_pair. Em uma partida, confira a mira ao errar e acertar, tente atingir um núcleo selado e verifique se o aviso de petrificação fica livre da barra de vida.

## v0.0.32 · validação em dois computadores

Use a mesma versão nos dois lados. Interrompa a conexão durante um projétil no duelo e confira a primeira imagem após voltar, a posição, a vida e as recargas. No mapa, compare HUD, fog e minimapa. Repita com controle e movimento reduzido.
