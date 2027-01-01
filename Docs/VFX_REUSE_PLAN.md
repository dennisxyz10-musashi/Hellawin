# HELLAWIN | Plano Modular da Biblioteca de VFX (Godot 4.8)

- **Data:** 01/01/2027 · **Alvo:** Windows e Steam Deck (`1280×800`, meta experimental `60 FPS`, Forward+)
- **Objetivo:** substituir a criação manual de sprite sheets pesados por uma **biblioteca universal, nativa da Godot 4 e 100% desacoplada da lógica de combate**, economizando créditos de IA, VRAM e tempo de manutenção para os 14 heróis e múltiplos mapas.

---

## 1. Princípios arquiteturais

1. **Zero acoplamento com regras de jogo:** nenhum nó de VFX calcula dano, colisão, alcance, recarga ou controle (`skills.gd`, `strike.gd`, `shockwave.gd` e `world_unit.gd` apenas emitem um pedido visual com posição, direção, raio e `VfxStyle`).
2. **Nativo Godot 4 primeiro:** usar `GPUParticles2D` (com fallback `CPUParticles2D` se necessário), `CanvasItem` shaders (`ShaderMaterial`), `GradientTexture2D`, `CurveTexture`, `Line2D`, `AnimatedSprite2D`, `Tween` e `PackedScene`. **Não instalar Effekseer** nesta fase.
3. **Um recurso de estilo (`VfxStyle : Resource`) dirige tudo:** evita duplicar scripts por herói. Cada habilidade/herói aponta para um `.tres` parametrizável no Inspetor:
   - `family: StringName` (uma das 20 famílias)
   - `primary_color: Color` / `secondary_color: Color`
   - `scale: Vector2` · `intensity: float` · `opacity: float`
   - `direction: Vector2` · `speed: float` · `duration: float` · `loop: bool`
   - `particle_amount: int` · `texture: Texture2D` (da biblioteca compartilhada **Kenney Particle Pack CC0**)
4. **Reaproveitamento híbrido dos sprite sheets existentes:** preservar `vesper_*.png`, `lycan_*.png`, `saci_vfx.png`, `frank_vfx.png`, `boitata_vfx.png` e `yeti_vfx.png` em `AnimatedSprite2D` como camada principal quando desejado, adicionando partículas leves (`ProjectileTrail`, `Impact`, `Smoke`) sobrepostas para dar profundidade sem gerar novas folhas de sprite.
5. **Perfis de qualidade gráfica (Steam Deck / PCs modestos):**
   - `Alto`: `100%` partículas + glow + rastros `Line2D`.
   - `Médio` (padrão Steam Deck): `65%` partículas + glow moderado.
   - `Baixo` / `reduced_motion` (já existe em `Music.reduced_motion`): `30%` partículas, sem tremores/flashes fortes, mantendo 100% da leitura de hitbox e telegraphs.

---

## 2. As 20 Famílias Modulares (`assets/shared/vfx/`)

| # | Família | Componentes nativos Godot 4 | Texturas base (Kenney CC0) | Parâmetros-chave |
| --- | --- | --- | --- | --- |
| 1 | **Fire** | `GPUParticles2D` + `GradientTexture2D` + shader de distorção leve | `flame_01`, `fire_01`, `spark_01` | cor núcleo/ponta, subida, loop |
| 2 | **Ice** | `GPUParticles2D` + `Polygon2D`/cristais + shader brilho frio | `star_04`, `smoke_02`, `spark_05` | estilhaços, cor ciano-branco, duração |
| 3 | **Lightning** | `Line2D` procedural (segmentos jitter) + `GPUParticles2D` faíscas | `spark_02`, `light_01` | ramificações, largura, frequência |
| 4 | **Plasma** | `GPUParticles2D` aditivo + `ShaderMaterial` pulso neon | `circle_05`, `flare_01`, `magic_02` | intensidade, pulso, escala |
| 5 | **Slash** | `Polygon2D` / arco shader (`UV` sweep) + `Tween` | `slash_01..04` / shader sem textura | ângulo, raio, velocidade do arco |
| 6 | **Impact** | `GPUParticles2D` one-shot + flash radial `Tween` | `spark_01`, `star_01`, `circle_02` | direção normal, escala, opacidade |
| 7 | **Explosion** | `GPUParticles2D` (núcleo + fumaça + faíscas) + anel expansivo | `smoke_04`, `fire_02`, `circle_01` | raio real da hitbox, duração |
| 8 | **Shockwave** | Anel `ShaderMaterial` expansivo + `Line2D` de solo | `circle_03`, `dirt_01` | raio inicial/final, velocidade, direção |
| 9 | **Vortex** | `GPUParticles2D` órbita tangencial (`orbit_velocity`) + espiral | `twirl_01`, `twirl_02`, `smoke_01` | rotação, raio, direção de deslocamento |
| 10 | **Portal** | `ShaderMaterial` espiral + anel rúnico + partículas convergentes | `magic_03`, `twirl_03`, `light_02` | raio, cor, loop |
| 11 | **Shield** | `ShaderMaterial` hexágono/energia + contorno pulsante | `circle_04`, `magic_01` | raio do herói, opacidade, quebra |
| 12 | **Aura** | `Sprite2D` giratório (`shop_aura.png` + `magic_*`) + partículas leves | `magic_04`, `spark_04` | raio da aura, equipe, `z_index = -1` |
| 13 | **Smoke** | `GPUParticles2D` alfa suave (sem aditivo) | `smoke_01`, `smoke_07`, `smoke_08` | densidade, gravidade, opacidade |
| 14 | **Nature** | `GPUParticles2D` folhas/esporos + `Line2D` raízes/vinhas | `trace_01`, `smoke_05`, `spark_03` | cor folha/brasa, direção |
| 15 | **Spectral** | `ShaderMaterial` onda fantasma + partículas com fade | `smoke_06`, `magic_05`, `flame_04` | translucidez, cor violeta/ciano |
| 16 | **MagicCircle** | `Sprite2D` rúnico + rotação `Tween` + brilho | `magic_01`, `magic_03`, `circle_05` | raio de telegraph, duração |
| 17 | **ProjectileTrail** | `Line2D` com `Gradient` + `GPUParticles2D` rastro leve | `trace_02`, `flare_01` | comprimento, largura, cor |
| 18 | **GroundEffect** | Faixa horizontal `Polygon2D`/shader + partículas rasantes | `smoke_03`, `flame_02`, `dirt_02` | largura, altura, loop |
| 19 | **StatusEffect** | Ícone/anel sobre o alvo (`stun`, `slow`, `root`, `burn`, `freeze`, `silence`) | `star_02`, `circle_01` + ícones `game-icons` | estado, cor legível em 1280×800 |
| 20 | **Destruction** | `GPUParticles2D` estilhaços + `Explosion` + `Smoke` | `dirt_01`, `smoke_04`, `spark_06` | escala (creep, torre, barreira, boss) |

---

## 3. Aplicação nos 14 Heróis e nos 2 Mapas

| Herói / Sistema | Famílias reutilizadas | Reaproveitamento de assets existentes |
| --- | --- | --- |
| **Lycan** | `Slash`, `Plasma`, `ProjectileTrail`, `Aura`, `Impact`, `StatusEffect` (bleed) | Mantém `lycan_q/attack/ult.png` + adiciona faíscas e rastro leve |
| **Vesper** | `ProjectileTrail`, `Plasma`, `Aura`, `MagicCircle`, `StatusEffect` (lifesteal) | Mantém `vesper_q/attack/e/ult.png` + partículas de morcegos/impacto |
| **Frank** | `Lightning`, `Impact`, `Shockwave`, `Shield`, `GroundEffect`, `StatusEffect` (snare) | Mantém `frank_vfx.png` + `Line2D` elétrico no agarrão e `Shockwave` na ult |
| **Ankh** | `MagicCircle`, `Shield`, `Smoke` (areia dourada), `StatusEffect` (stun/curse), `Portal` | Combina `ankh_vfx.png` com anéis dourados/turquesa nativos |
| **Phantom** | `Portal`, `Spectral`, `Vortex`, `MagicCircle`, `StatusEffect` (silence) | Substitui/enriquece `Soul Rift` e `System Crash` com shader espectral |
| **Jack** | `Fire`, `Slash`, `Explosion`, `ProjectileTrail`, `GroundEffect` | Mantém espadada de fogo + `Explosion` e rastro flamejante nas bombas |
| **Banshee** | `Shockwave`, `Plasma`, `MagicCircle`, `StatusEffect` (silence/knockback) | Ondas sônicas nítidas com `Shockwave` ciano/violeta sem sprites pesados |
| **Cerberus** | `Fire`, `Ice`, `Lightning`, `Slash`, `StatusEffect` (burn/slow/haste) | Um único preset de cone/linha trocando `VfxStyle` por cabeça (Fogo/Gelo/Raio) |
| **Saci** | `Vortex`, `Smoke`, `ProjectileTrail`, `StatusEffect` (stun/slow) | Mantém `saci_vfx.png` + partículas de vento no `Wind Rider` e `Hurricane` |
| **Curupira** *(planejado)* | `Nature`, `Fire`, `GroundEffect`, `StatusEffect` (root/burn) | 100% atendido pela biblioteca sem gerar novas folhas de VFX |
| **Minotauro / Taurus** | `Slash`, `Impact`, `Shockwave`, `MagicCircle` (labirinto holográfico) | Arcos carmesins nativos + grade holográfica por shader |
| **Medusa** | `ProjectileTrail`, `Spectral` (veneno esmeralda), `MagicCircle`, `StatusEffect` (petrify) | Flechas de energia verde + cone petrificante nítido |
| **Yeti** | `Ice`, `GroundEffect` (barreira de gelo), `Vortex` (nevasca), `StatusEffect` (slow/freeze) | Mantém `yeti_vfx.png` + nevasca `GPUParticles2D` |
| **Boitatá** | `Fire`, `GroundEffect`, `ProjectileTrail`, `Aura` | Mantém `boitata_vfx.png` + trilhas de brasas dourado-turquesa |
| **Neon Graveyard** | `Smoke` (névoa das pontes), `Destruction` (torres/barreiras), `Shockwave` (Coveiro), `MagicCircle` (Blood Moon) | Preserva `neon_graveyard.png` e `graveyard_units.png` |
| **Pharaoh.exe · Esfinge Eterna** | `Smoke` (tempestade de areia), `MagicCircle` (ritual central), `Destruction` (torres/esfinge), `Shield` (barreiras) | Preserva `pharaoh_exe.png`; compartilha 100% dos prefabs de torres, barreiras, respawn e Living Core |
| **Interface / Economia** | `Aura` (`shop_aura.png`), `Impact` (coleta de Gold), `StatusEffect` (buffs/debuffs) | Preserva `hellshop.jpg` e 20 ícones universais |

---

## 4. Economia estimada de trabalho e créditos

- **Sem biblioteca modular:** 14 heróis × 4 habilidades/ataques = **56 spritesheets de VFX** (~56 a 112 gerações de IA contando retentativas + recorte de chroma key + ~80–120 MB de VRAM).
- **Com biblioteca modular (20 famílias + Kenney Particle Pack CC0):** 1 conjunto base (<2 MB) + ~15–20 presets `.tres` reutilizáveis cobrem **85–90% dos efeitos restantes** (incluindo Curupira, Banshee, Phantom, Ankh, Taurus, Medusa, mapas e UI), reduzindo o consumo futuro de créditos de IA para **quase zero em VFX** e cortando o esforço de manutenção visual em ~70%.

## Implementação v0.0.24

Resultados acima são projeções, inclusive percentuais de economia. Atualmente há 13 jogáveis. Em data/fx_palette.tres o Inspetor controla selo, vórtice, brilho, faísca e intensidade. A Godot desenha no evento existente, sem instanciar partículas por quadro. Econômico preserva alertas e limites. Equilibrado acrescenta textura e Completo sobrepõe detalhes. Redução de movimento congela giro e névoa, suprime o brilho de impacto e da torre. Não modifica regras, colisões, alcance ou sprites. Próxima medição em equipamento integrado durante luta de seis heróis.
