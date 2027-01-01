# HELLAWIN | Pipeline de Aquisição, Organização e Otimização de Assets

- **Data:** 01/01/2027 · **Engine:** Godot 4.8 (Forward+) · **Alvos:** Windows e Steam Deck (`1280×800`, meta experimental `60 FPS`)

---

## 1. Estrutura de pastas (separando originais de adaptações)

Preservar a pasta `assets/art/` e `assets/audio/` existentes (artes oficiais e protótipo atual). Para novos recursos open source e biblioteca compartilhada, adotar:

```text
assets/
├── third_party/              # Originais intactos + LICENSE.txt + SOURCE.txt por pacote
│   ├── kenney_particles/
│   ├── kenney_input_prompts/
│   ├── kenney_sfx/
│   ├── game_icons/
│   ├── lucide/
│   └── fonts/
└── shared/                   # Versões adaptadas e cenas reutilizáveis do HELLAWIN
    ├── vfx/                  # Cenas .tscn das 20 famílias + VfxStyle .tres
    ├── audio/                # SFX normalizados (.ogg) prontos para scripts/sfx.gd
    ├── icons/                # Ícones recoloridos/emoldurados (128x128)
    ├── ui/                   # Theme global, fontes e prompts de controle/teclado
    └── environment/          # Props compartilhados (moedas, cristais, plataformas)
```

---

## 2. Fluxo padrão de entrada (Download Seletivo)

1. **Nunca clonar repositórios gigantes inteiros** (ex.: `google/fonts`, `game-icons/icons`, `godot-demo-projects`). Baixar apenas os arquivos específicos aprovados.
2. **Validar licença no commit:** salvar o `LICENSE` / `OFL.txt` oficial e um `SOURCE.txt` (URL, commit/versão, data, autor) dentro de `assets/third_party/<pacote>/`.
3. **Adaptar em `assets/shared/`:** manter o original intocado em `assets/third_party/` e criar versões otimizadas/recoloridas em `assets/shared/`.
4. **Atualizar registros:** adicionar a entrada em `Docs/ASSET_LICENSES.md` e, se exigir crédito (MIT, ISC, OFL, CC BY), atualizar `Docs/THIRD_PARTY_NOTICES.md`.
5. **Rejeição automática:** descartar qualquer arquivo sem licença clara, com cláusula `NC` (não comercial), extraído de jogos comerciais ou pixel art definitiva.

---

## 3. Padrões técnicos na Godot 4.8 (Desempenho e Steam Deck)

- **Texturas de partículas (`shared/vfx/`):** `256×256` ou `512×512` em escala de cinza + alpha (recoloridas via `modulate`/`ColorRamp`), compressão `VRAM Compressed` (BPTC/S3TC) ou `Lossless` leve para UI.
- **Ícones (`shared/icons/` e `shared/ui/`):** SVG nativo (ou PNG `128×128`), legíveis a `24–40 px` em tela de 7" (`1280×800`).
- **Áudio (`shared/audio/`):** `.ogg` (Ogg Vorbis, 44.1 kHz, mono para SFX curtos, <100 KB por som), normalizado em `-3 dB` para equilibrar com `supernatural_mischief.mp3` via canais `"actions"` e `"ambient"` de `scripts/music.gd`.
- **Qualidade gráfica:** todo `GPUParticles2D` da biblioteca deve respeitar um multiplicador global (`Alto = 1.0`, `Médio = 0.65`, `Baixo / reduced_motion = 0.30`) para manter 60 FPS estáveis no Steam Deck durante lutas 3v3 com ondas e *Blood Moon*.
- **Verificação pós-integração (quando autorizada):** rodar `godot --headless --path . --import`, suíte de testes pertinentes e `tests/benchmark.gd` antes de declarar concluído.

## Validação entregue na v0.0.24

Rodar Godot 4.8 --headless --import e depois --headless --script res://tests/asset_integrity.gd em uma cópia limpa da revisão. O teste compara fontes e partículas byte a byte, confere a única alteração de cor nos SVG e verifica as licenças no pacote de créditos. Conferir também visual.gd e performance.gd em janela e a abertura da exportação. Atualizar os hashes em ASSET_INVENTORY.md quando mudar os originais. Não misturar reservas de outras sessões ao exportar.
