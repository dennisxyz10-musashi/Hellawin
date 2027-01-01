# HELLAWIN | Catálogo de Assets Gratuitos e Open Source

- **Data:** 01/01/2027 · **Commit auditado:** `56ef420` (`v0.0.23`, Godot 4.8 Forward+)
- **v0.0.24** · [Inventário e SHA-256](ASSET_INVENTORY.md). Abaixo há candidatos e estimativas. O registro de distribuição no fim identifica o que entrou no jogo.
- **Legenda de classificação:** `A` Recomendado para uso definitivo · `B` Recomendado após adaptação · `C` Placeholder temporário · `D` Referência técnica · `E` Rejeitado · `F` Licença/disponibilidade pendente de verificação.
- **Legenda de prioridade:** `P0` Essencial para o protótipo · `P1` Alto impacto / baixo esforço · `P2` Expansão futura · `P3` Opcional.

---

## 1. Auditoria rápida dos assets existentes (`56ef420`)

| Pasta | Arquivos | Tamanho | Lacunas / oportunidades de reaproveitamento |
| --- | ---: | ---: | --- |
| `assets/art/` | 37 | 61,72 MB | 13 spritesheets de heróis + 2 mapas + 15 VFX PNGs (`vesper_*`, `lycan_*`, `saci_vfx`, `frank_vfx`, `boitata_vfx`, `yeti_vfx`, etc.). **Alto peso em PNGs de VFX** — migrar novos VFX para partículas + shaders nativos reduz drasticamente VRAM e uso de créditos de IA. |
| `assets/art/items/` | 20 | 2,27 MB | 20 ícones universais da `HELLSHOP`. Faltam ícones de habilidades, talentos, buffs/debuffs e controle. |
| `assets/art/portraits/` | 13 | 0,42 MB | Todos os 13 heróis cobertos (`128×128`). |
| `assets/audio/` | 1 | 4,10 MB | Apenas `supernatural_mischief.mp3`. **Maior lacuna atual:** 0 arquivos de SFX reais (hoje `scripts/sfx.gd` usa síntese WAV provisória). |
| `assets/fonts/` | 0 | 0 MB | Usa fonte fallback da Godot. **Maior ganho rápido de UI/legibilidade em 1280×800.** |

---

## 2. VFX, Partículas e Shaders

| Recurso e autoria | Link direto e versão | Licença e atribuição | Formato e tamanho estimado | Godot 4 | Aplicação no HELLAWIN | Adaptação | Dependências e riscos | Class. | Prio. | Status |
| --- | --- | --- | --- | --- | --- | --- | --- | :---: | :---: | --- |
| **Kenney Particle Pack** (Kenney / empacotamento Calinou) | https://github.com/Calinou/kenney-particle-pack (`master`) | **CC0 1.0** (sem atribuição obrigatória) | ~80 PNGs monocromáticos (`512×512`, ~4–6 MB seletivo: <1 MB usando 12–16 texturas) | Sim (nativo `GPUParticles2D`) | Base universal das 20 famílias de VFX (fogo, gelo, fumaça, faíscas, círculos mágicos, brilho, rastros). | Recolorir via `ColorRamp` / `ShaderMaterial` para a paleta HELLAWIN. | Zero dependências. Substitui dezenas de sprite sheets gerados por IA. | **A** | **P0** | Selecionado (download seletivo) |
| Godot VFX 2D Free | https://github.com/Spyridon-Pikoulas/godot-vfx-2d-free | 404 | — | — | — | — | Confirmar origem | F | P3 | Bloqueado |
| **GODOT-VFX-LIBRARY** (haowg — complemento GitHub) | https://github.com/haowg/GODOT-VFX-LIBRARY (`main`) | **MIT** (manter aviso de copyright) | 35+ partículas + 17+ shaders `.gdshader` (~3–8 MB) | Sim | Flash de dano, dissolve de morte, rastros de dash (Lycan, Jack, Taurus) e bursts. | Copiar apenas shaders/cenas necessários e unificar parâmetros. | Verificar `LICENSE` no commit; confirmar compatibilidade Forward+ na 4.8. | **B** | **P1** | Selecionado (complemento) |
| **godot-4-free-vfx** (kai777123 — complemento GitHub) | https://github.com/kai777123/godot-4-free-vfx (`main`) | **MIT** (manter aviso de copyright) | 13 VFX sem textura (`EDGEFLUX`, raios, fogo, impactos; <2 MB) | Sim (Forward+) | Cortes de espada/machado (Jack, Taurus), relâmpagos (Frank, Cerberus) e chamas (Boitatá). | Ajustar cores e direção para alinhamento 2D lateral. | Zero texturas pesadas; validar visual no editor. | **B** | **P1** | Selecionado (complemento) |
| **GDQuest Godot Shaders** (GDQuest) | https://github.com/gdquest-demos/godot-shaders (`main`) | **MIT** para código/shaders (sub-assets/vídeos podem ter licença mista) | `.gdshader` e cenas demo (seletivo: <200 KB) | Parcial (parte em Godot 3; portar sintaxe para Godot 4) | Referência técnica para contorno, glow, distorção de portal/névoa e dissolve. | **Usar apenas código `.gdshader` MIT**, portando sintaxe se necessário. Não copiar sprites de demo. | Risco de licença mista em mídia auxiliar; auditar arquivo por arquivo. | **D** | **P2** | Referência |
| **Godot Demo Projects** (Godot Engine) | https://github.com/godotengine/godot-demo-projects (`4.x`) | **MIT** | Projetos de exemplo oficiais (seletivo: <500 KB) | Sim (oficial) | Padrões oficiais de `GPUParticles2D`, `Light2D`, `CanvasGroup` e shaders 2D. | Somente consulta técnica; não clonar repositório inteiro (>300 MB). | Sem riscos; evita antipadrões de performance no Steam Deck. | **D** | **P2** | Referência |
| **GodotShaders.com** (comunidade) | https://godotshaders.com/ | **Mista por snippet** (CC0, MIT, CC BY — verificar cabeçalho) | Snippets `.gdshader` (<20 KB cada) | Sim (filtrar por Godot 4) | Efeitos pontuais: *Dissolve Burn 2D*, *Shockwave Ring*, *Hit Flash*, *Ice Freeze*. | Verificar licença de cada snippet individual antes de copiar. | Nunca copiar snippet sem licença explícita. | **D/F** | **P2** | Consulta seletiva |
| **EffekseerForGodot4** (Effekseer) | https://github.com/effekseer/EffekseerForGodot4 | **MIT** | Plugin GDExtension nativo (C++ / binários por SO, ~15–30 MB) | Sim (requer binário compatível com 4.8) | Efeitos complexos caso partículas nativas não atendam no futuro. | **Não recomendado agora:** exige binários Windows + Linux/Steam Deck e aumenta complexidade de exportação. | Dependência nativa externa; priorizar Godot nativo primeiro. | **D** | **P3** | Adiado (opcional) |
| KapowFX Starter | https://github.com/tavryxlabs-lab/kapowfx-starter | MIT no repositório | — | Revisar | Referência | — | Revisar mídia | D | P3 | Não instalado |

---

## 3. Ícones, Interface e Fontes

| Recurso e autoria | Link direto e versão | Licença e atribuição | Formato e tamanho estimado | Godot 4 | Aplicação no HELLAWIN | Adaptação | Dependências e riscos | Class. | Prio. | Status |
| --- | --- | --- | --- | --- | --- | --- | --- | :---: | :---: | --- |
| **Kenney Input Prompts** (Kenney) | https://kenney.nl/assets/input-prompts (versão atual) | **CC0 1.0** (sem atribuição obrigatória) | PNG / SVG (~8–15 MB completo; **<1,5 MB** seletivo: Teclado/Mouse + Xbox/Steam Deck) | Sim | Ícones reais de botões (`Q/E/F/Tab`, `A/Y/LB/RB/RT/View/R3`) no HUD, loja, talentos e dicas para Windows e Steam Deck. | Selecionar estilo único (*Outline/White*) compatível com fundo escuro. | Alto impacto em `1280×800` (Steam Deck); zero risco legal. | **A** | **P0** | Selecionado |
| **Google Fonts** (Google / autores por família) | https://github.com/google/fonts (baixar apenas 2 famílias: ex. **Oxanium** ou **Rajdhani** + **Exo 2** / **Cinzel**) | **SIL OFL 1.1** (conferir `OFL.txt` de cada pasta) | `.ttf` / `.otf` (**<600 KB** para 2 famílias) | Sim (`FontFile` nativo) | Substituir fonte fallback da Godot em títulos, HUD, `HELLSHOP`, árvore de talentos e placar. | Configurar `Theme` global e tamanhos legíveis em `1280×800`. | Incluir `OFL.txt` em `THIRD_PARTY_NOTICES.md`. Não usar nomes reservados se modificar glifos. | **A** | **P0** | Selecionado |
| **Game-Icons.net** (Lorc, Delapouite e colaboradores) | https://github.com/game-icons/icons (`master`) | **CC BY 3.0** (**exige crédito** aos autores dos ícones escolhidos) | SVG / PNG (baixar seletivamente ~40–60 ícones: **<500 KB**) | Sim (SVG nativo ou PNG `128×128`) | Ícones de habilidades (`Q/E/Ult`), passivas, talentos (Nv.3/6/9/15), status (stun, slow, root, burn, freeze, silence, shield) e exclusivos futuros. | Aplicar moldura e gradiente HELLAWIN (roxo/laranja/ciano) para manter unidade visual. | **Não clonar o repo inteiro** (>4.000 ícones); anotar autor exato de cada ícone escolhido. | **B** | **P0** | Selecionado (seletivo) |
| **Lucide Icons** (Lucide Contributors) | https://github.com/lucide-icons/lucide (`main`) | **ISC + MIT** (manter aviso de copyright) | SVG (seletivo 15–20 ícones: **<80 KB**) | Sim | Ícones limpos de UI: áudio/mudo, sliders de pausa, ping/rede, configurações, fechar, cadeado, confirmação. | Tingir via `modulate` no tema escuro. | Levíssimo e nítido em qualquer escala. | **A** | **P1** | Selecionado (seletivo) |
| **Kenney UI Pack** (Kenney) | https://kenney.nl/assets/ui-pack | **CC0 1.0** | PNG / SVG (`NinePatchRect`, ~3–5 MB; seletivo <500 KB) | Sim | Bases de barras de vida, painéis, sliders e seletores para menu de pausa, sala privada e talentos. | Recolorir/estilizar em `#120e24` + `#ffab55` + `#52ddff` para casar com a `HELLSHOP`. | Evitar visual genérico sem recoloração. | **B** | **P1** | Selecionado (seletivo) |

---

## 4. Áudio (SFX de Combate, UI e Ambiente)

| Recurso e autoria | Link direto e versão | Licença e atribuição | Formato e tamanho estimado | Godot 4 | Aplicação no HELLAWIN | Adaptação | Dependências e riscos | Class. | Prio. | Status |
| --- | --- | --- | --- | --- | --- | --- | --- | :---: | :---: | --- |
| **Kenney Impact Sounds** (Kenney) | https://kenney.nl/assets/impact-sounds | **CC0 1.0** | `.ogg` (~8 MB completo; seletivo ~15 sons: **<1 MB**) | Sim (`AudioStreamOggVorbis`) | Golpes corpo a corpo (Lycan, Frank, Jack, Taurus, Yeti), impactos em torres, queda de barreiras e slam do Coveiro. | Normalizar volume e ligar no canal `"actions"` de `scripts/sfx.gd`. | Encaixe imediato na estrutura `assets/audio/sfx/` já suportada. | **A** | **P0** | Selecionado |
| **Kenney Sci-Fi Sounds** (Kenney) | https://kenney.nl/assets/sci-fi-sounds | **CC0 1.0** | `.ogg` (~6 MB completo; seletivo ~15 sons: **<1 MB**) | Sim | Disparos de energia (Vesper, Phantom, Banshee, Medusa), eletricidade (Frank, Cerberus), portais, escudos e *Blood Moon*. | Ajustar pitch/camadas no `AudioStreamPlayer` para variar timbres sem multiplicar arquivos. | Zero risco legal; encaixe imediato no estilo cyberpunk. | **A** | **P0** | Selecionado |
| **Kenney Interface Sounds / RPG Audio** (Kenney — complemento oficial CC0) | https://kenney.nl/assets/interface-sounds e https://kenney.nl/assets/rpg-audio | **CC0 1.0** | `.ogg` (seletivo ~12 sons: **<800 KB**) | Sim | Cliques de menu, compra/venda na `HELLSHOP`, coleta de moeda (Gold), escolha de talento e alerta de retorno (`F`). | Ligar no canal `"actions"` / UI. | Substitui os repositórios de SFX não encontrados abaixo com 100% de segurança jurídica. | **A** | **P0** | Selecionado (complemento) |
| **plinkfx** (maximilianfeix — complemento GitHub) | https://github.com/maximilianfeix/plinkfx | **CC0 1.0** | ~300 presets geráveis em `.wav`/`.ogg` | Sim | Complemento rápido para efeitos curtos de UI, recarga pronta e moedas. | Exportar apenas arquivos finais necessários (não executar scripts externos no projeto sem revisão). | Útil como gerador offline sem custo. | **B** | **P2** | Opcional |
| **Freesound.org** (autores individuais) | https://freesound.org/ (filtrar estritamente `Creative Commons 0`) | **Mista** (aceitar **somente CC0** ou **CC BY 4.0** verificado) | `.wav` / `.ogg` (seletivo: 2–5 MB) | Sim | Ambiência sutil: vento de cemitério, tempestade de areia (`Egyptian Eclipse`), fogo de tochas/Boitatá e gelo do Yeti. | Converter para `.ogg` mono/estéreo leve; registrar URL + autor por arquivo. | **Alto risco de erro se baixar sem filtro de licença** (rejeitar CC BY-NC e Sampling+). | **B/F** | **P2** | Consulta filtrada |
| **GeorgeQLe/assets-sfx-combat**, **GeorgeQLe/assets-sfx-ui** e **Mcamento8/open-game-sfx-index** | URLs listadas na seção 3 | **Não verificável** (repositórios públicos, licença por áudio pendente) | Desconhecido | Desconhecido | Substituídos com segurança pelos pacotes oficiais **Kenney (CC0)**. | — | Bloqueados por ausência de `LICENSE` verificável. | **F** | **P3** | Bloqueado (pendente) |

---

## 5. Sprites, Cenários e Objetos

| Recurso e autoria | Link direto e versão | Licença e atribuição | Formato e tamanho estimado | Godot 4 | Aplicação no HELLAWIN | Adaptação | Dependências e riscos | Class. | Prio. | Status |
| --- | --- | --- | --- | --- | --- | --- | --- | :---: | :---: | --- |
| **Kenney Assets (2D não-pixel)** (Kenney) | https://kenney.nl/assets | **CC0 1.0** | PNG / SVG vetorial (seletivo: <2 MB) | Sim | Objetos secundários neutros: moedas físicas de Gold, cristais, indicadores de chão, placas e protótipos de plataformas móveis. | Aplicar contorno escuro + cel-shading leve para casar com `neon_graveyard.png` e `pharaoh_exe.png`. | Evitar pacotes pixel art; nunca substituir heróis, bosses ou mapas oficiais. | **B/C** | **P2** | Seletivo |
| **Tiddybub/2d-assets** e **zuujis-cc0/opengameart-kenney-2d-art** | https://github.com/Tiddybub/2d-assets · https://github.com/zuujis-cc0/opengameart-kenney-2d-art | **Espelhos/curadorias CC0** (exigem conferência de origem por arquivo) | PNG/sprites variados (não clonar inteiro) | Sim | Referência para garimpar objetos isolados (moedas, cristais, decorações) rastreando sempre a fonte primária. | Baixar preferencialmente da fonte primária (Kenney/OGA) para cadeia de custódia limpa. | Risco de arquivo misturado sem metadado original em espelhos de terceiros. | **C/F** | **P3** | Referência / cautela |
| **OpenGameArt.org** e **Itch.io Free** | https://opengameart.org/ · https://itch.io/game-assets/free | **Mista por autor** (filtrar CC0 / CC BY 4.0 comercial) | Variado | Sim | Eventuais props góticos/egípcios ou creeps temporários caso necessário. | Rejeitar pixel art definitiva, licenças NC e pacotes sem licença clara. | Exige triagem manual arquivo por arquivo. | **C/F** | **P3** | Apenas se houver lacuna real |

## Distribuição v0.0.24

Conferência dos originais com os objetos Git dos fornecedores. 18 PNG Kenney CC0 (A, P1), 12 SVG Lucide ISC + MIT (B, P1, cor adaptada), Exo 2 e Oxanium OFL 1.1 (A, P1). Cópias de execução em shared. Sem dependência extra. Parte das texturas e ícones fica disponível para futuros efeitos, sem carregamento obrigatório na partida. Sons de ação sintetizados pela Godot. Sem WAV, shaders externos ou arte nova do Egito neste pacote. Licenças e pendências em ASSET_LICENSES.md.

### Fontes consultadas e revisões

Versões de pesquisa, sem autorização geral para importar acervos. Para portais sem versão, consulta em 01/01/2027.

- https://github.com/Calinou/kenney-particle-pack ab7086639ee7
- https://github.com/tavryxlabs-lab/kapowfx-starter de15d319b73b
- https://github.com/Spyridon-Pikoulas/godot-vfx-2d-free 404
- https://github.com/gdquest-demos/godot-shaders 158a4905165a
- https://github.com/godotengine/godot-demo-projects 64e8cd6dd149
- https://github.com/effekseer/Effekseer b5700082b49b
- https://github.com/effekseer/EffekseerForGodot4 8706d2917c24
- https://godotshaders.com/ · portal
- https://github.com/Tiddybub/2d-assets 807953486829
- https://github.com/zuujis-cc0/opengameart-kenney-2d-art bd6afa5afcdd
- https://kenney.nl/assets · portal
- https://opengameart.org/ · portal
- https://itch.io/game-assets/free · portal
- https://github.com/game-icons/icons 82d948812bfe
- https://game-icons.net/ · portal
- https://github.com/lucide-icons/lucide 3a60c05e8923
- https://github.com/google/fonts d50d12f162ef
- https://kenney.nl/assets/ui-pack · portal
- https://kenney.nl/assets/input-prompts · portal
- https://github.com/GeorgeQLe/assets-sfx-combat 9662dc1bed3b
- https://github.com/GeorgeQLe/assets-sfx-ui 760afd035e8f
- https://github.com/Mcamento8/open-game-sfx-index 34bbe8b525b5
- https://kenney.nl/assets/sci-fi-sounds · portal
- https://kenney.nl/assets/impact-sounds · portal
- https://freesound.org/ · portal
