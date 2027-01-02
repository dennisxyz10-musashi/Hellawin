# Catálogo de Assets Livres no GitHub para HELLAWIN (Zero Créditos)

- **Data:** 01/01/2027 · **Foco:** acelerar `M04` (VFX, SFX, shaders e tipografia) sem gastar créditos de geração de imagem/áudio e com licenças permissivas para uso comercial (**MIT**, **CC0** e **SIL OFL 1.1**).
- **Regra obrigatória (`AGENTS.md` / `M10`):** antes de copiar qualquer arquivo para `assets/`, confirmar o arquivo `LICENSE` diretamente no commit baixado e registrar origem + licença em `Docs/ASSETS_LICENSES.md`. **Evitar** repositórios sem `LICENSE`, com licença `GPL` ou `CC-BY-NC` (não comercial).

## 1. VFX 2D e Shaders nativos para Godot 4 (MIT — substitui sprite sheets pesados)

| Repositório | Licença | O que aproveitamos no HELLAWIN |
| --- | --- | --- |
| https://github.com/haowg/GODOT-VFX-LIBRARY | MIT | 35+ efeitos de partículas 2D (rastros de dash, impactos, explosões de energia) e 17+ shaders (flash de dano, dissolve de morte, contorno/brilho). |
| https://github.com/kai777123/godot-4-free-vfx | MIT | 13 VFX modulares sem textura para Godot 4 (`Forward+` compatível): cortes de espada (`EDGEFLUX` — ideal para Jack/Taurus), raios (Frank/Cerberus), fogo (Boitatá/Lycan) e impactos. |
| https://github.com/REEBO0/godot-stylized-2d-vfx-lite | MIT | Arcos de corte estilizados, faíscas de impacto, pequenas explosões e brilhos de coleta de Gold em `GPUParticles2D`. |
| https://github.com/reeboolabs/reeboo-stylized-vfx-free | MIT | Amostras gratuitas de VFX 2D estilizados com `CanvasItem` shaders prontos para Glow. |

## 2. Efeitos Sonoros — SFX (CC0 — preenche `scripts/sfx.gd` sem custo)

| Repositório | Licença | O que aproveitamos no HELLAWIN |
| --- | --- | --- |
| https://github.com/maximilianfeix/plinkfx | CC0 | ~300 presets de SFX em código com exportação direta para `.wav`/`.ogg` (cliques da `HELLSHOP`, moedas, disparos, impactos, saltos e avisos). |
| https://github.com/receptron/jinglescript | CC0 (amostras Kenney) | Amostras WAV 16-bit normalizadas (Kenney Impact, RPG e Casino) prontas para colocar em `assets/audio/sfx/`. |
| https://github.com/TMHSDigital/Free-Game-Dev-Assets | CC0 (catálogo) | Índice curado de pacotes CC0 (incluindo Kenney Impact Sounds, UI e RPG Audio) para prototipagem e produção. |

## 3. Fontes tipográficas para HUD, títulos e loja (OFL / CC0 — substitui fonte padrão)

| Repositório | Licença | O que aproveitamos no HELLAWIN |
| --- | --- | --- |
| https://github.com/gilescope/cyberpunkfonts | SIL OFL 1.1 | Fontes cyberpunk/techno (ex.: *Audiowide Mono*) ideais para HUD, relógio, placar, `HELLSHOP` e `Pharaoh.exe`. |
| https://github.com/barrymieny/general-gothic | SIL OFL 1.1 | Família gótica limpa e legível em múltiplos pesos para cabeçalhos e telas de seleção/pausa. |
| https://github.com/ggbotnet/fonts-cc0 | CC0 1.0 | Coleção de fontes em Domínio Público (uso comercial livre, sem exigência de crédito). |

## Próximo passo recomendado (maior ganho de qualidade com menor esforço)

1. **Baixar 1 fonte OFL/CC0** (títulos + HUD) para elevar imediatamente o visual de todos os menus e da `HELLSHOP`.
2. **Importar 8–12 SFX CC0** (`attack`, `skill`, `hit`, `coin`, `buy`, `tower`, `blood_moon`) em `assets/audio/sfx/` — o autoload `scripts/sfx.gd` já detecta e carrega automaticamente `.ogg`/`.wav` dessa pasta!
3. **Aproveitar shaders MIT de `GODOT-VFX-LIBRARY` / `godot-4-free-vfx`** (flash de dano, dissolve de morte, cortes e partículas `GPUParticles2D`) em vez de gastar créditos gerando folhas pesadas de VFX.
