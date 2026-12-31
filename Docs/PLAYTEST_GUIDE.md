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
  - Defesa das torres (dano `2.5×` + splash `30%` em `96 px` contra creeps) e teto global de autoataque (`310 px`).
  - Evento *Blood Moon* (legibilidade do aviso no HUD e impacto do +30% mágico).
  - Leitura limpa do cenário sem linhas de guia e acesso às passagens de troca de lane.
  - Sensação dos 24 itens exclusivos e kits (incluindo novo ult do Saci e agarrão de 2 s do Frank).

## 4. Rede em 2 PCs (`M05-09` e `M05-01`)

- **Preparação:** 2 PCs na mesma rede local (ou VPN privada), porta UDP `7777` liberada no firewall do Host.
- **Passos:**
  1. PC 1 abre sala privada (`Host`), PC 2 entra pelo IP local do PC 1 (`Join`).
  2. Testar reserva de herói sem repetição e confirmação de prontidão sincronizada.
  3. Iniciar duelo/partida e observar latência percebida, sincronismo de projéteis/efeitos e visibilidade na névoa (`VIS-01`).
  4. Desconectar brevemente o PC 2 e reconectar para validar restauração de estado.
