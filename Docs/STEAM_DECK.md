# HELLAWIN | Guia e checklist de validação para Steam Deck (M06-03)

Preparação técnica para a etapa **M06** (validação em hardware real do Steam Deck).

## 1. Resolução e interface (1280×800 · 16:10)

- `project.godot` já utiliza `window/stretch/mode="canvas_items"` e `window/stretch/aspect="expand"`.
- **Conferir em 1280×800:**
  - Menu inicial (`scenes/ui/home.tscn`) sem cortes nas bordas e foco inicial ativo.
  - HUD de `Neon Graveyard` (`world_view.gd`): texto de `$Info`, `$Loadout`, `$Boss` e `$Hint` legível em tela de 7 polegadas.
  - `HELLSHOP` (`build_menu.gd`): 20 ícones, 6 espaços de inventário, botões Comprar/Vender e diálogo de confirmação totalmente dentro da área útil.

## 2. Controles nativos (Steam Input / Gamepad)

- **Navegação sem mouse:** confirmar `auto_focus_strategy=1` no menu, pausa (`Esc / Start`) e `HELLSHOP` (`F / View`).
- **Combate:**
  - Analógico esquerdo (mover) e direito (mira 360°), `A` (salto), baixo (descer plataforma), `RT` (ataque básico), `LB/RB` (`Q/E`), `Y` (ultimate), `R3` (visão geral).
  - Verificar `deadzone` atual (`0.30` movimento / `0.25` mira) em analógicos físicos do Deck.

## 3. Exportação e desempenho (meta experimental: 60 FPS)

- **Build:** testar primeiro via **Proton** (`Hellawin.exe`) e avaliar preset nativo **Linux/X11 (x86_64)** na Godot 4.8.
- **Benchmark:** rodar `tests/benchmark.gd` em `1280×800` e registrar FPS médio e p95 (ms/quadro) no diário [PASSAGEM.md](PASSAGEM.md).
- **Áudio e suspensão:** verificar se `Music` (`supernatural_mischief.mp3`) retoma sem travamentos após suspender/acordar o Steam Deck.
