# HELLAWIN | Registro de procedência e licenças de assets (M10-02)

Documento de controle para a etapa **M10** (validação comercial antes da publicação), conforme `AGENTS.md`.

## Efeitos de batalha

[REEBOO Stylized 2D VFX Lite](https://github.com/REEBO0/godot-stylized-2d-vfx-lite/tree/0fb078c21e463fe16e93ee25dbb8ca970196e2d3) · © 2026 REEBOO Labs, MIT. Subconjunto em `addons/reeboo_fx2d` com slash, flash, blob, swirl, funções compartilhadas e texturas quad e noise. Licença preservada no diretório e em `assets/shared/CREDITS.txt`. O funil de vento do HELLAWIN usa as funções compartilhadas.

## Inventário atual de assets

| Arquivo | Tipo | Procedência | Status comercial |
| --- | --- | --- | --- |
| `assets/art/neon_graveyard.png` | Cenário | Fornecido pelo criador (referência adaptada) | Pendente de validação comercial |
| `assets/art/graveyard_units.png` | Unidades/Torres/Boss | Adaptado da referência do criador | Pendente de validação comercial |
| `assets/art/hellshop.jpg` | UI da loja | Fornecido pelo criador | Pendente de validação comercial |
| `assets/art/items.jpg` + `assets/art/items/*.png` | 20 ícones de itens | Fornecido pelo criador (recorte via `extract_icons.gd`) | Pendente de validação comercial |
| `assets/art/lycan_run.png` | Spritesheet 4×2 | Fornecido pelo criador (chroma key removido) | Pendente de validação comercial |
| `assets/art/frank_run.png` | Spritesheet 4×2 | Fornecido pelo criador (chroma key removido) | Pendente de validação comercial |
| `assets/art/vesper_run.png` | Spritesheet 4×2 | Fornecido pelo criador (chroma key removido) | Pendente de validação comercial |
| `assets/art/saci_run.png` | Spritesheet 4×1 | Fornecido pelo criador (chroma key removido) | Pendente de validação comercial |
| `assets/art/phantom_run.png` | Spritesheet 4×2 | Fornecido pelo criador (chroma key removido) | Pendente de validação comercial |
| `assets/art/ankh_run.png` | Spritesheet 4×2 | Fornecido pelo criador (chroma key removido) | Pendente de validação comercial |
| `assets/art/banshee_run.png` | Spritesheet 4×2 | Fornecido pelo criador (chroma key removido) | Pendente de validação comercial |
| `assets/art/jack_run.png` | Spritesheet 4×2 | Fornecido pelo criador (chroma key removido) | Pendente de validação comercial |
| `assets/art/cerberus_run.png` | Spritesheet 4×2 | Fornecido pelo criador (chroma key removido) | Pendente de validação comercial |
| `assets/audio/supernatural_mischief.mp3` | Trilha sonora | Fornecido pelo criador | Pendente de validação comercial |
| `Docs/figuras/*` | Referências GDD | Fornecido pelo criador (isolado via `.gdignore`) | Não incluído no jogo |

## Checklist antes de lançamento comercial (M10-01)

- [ ] Confirmar direitos comerciais de todas as artes finais (incluindo políticas da loja alvo quanto a assets gerados/assistidos).
- [ ] Confirmar direitos de distribuição da trilha sonora definitiva e efeitos sonoros.
- [ ] Conferir licença da fonte tipográfica final (atualmente usando fonte padrão da Godot).
- [ ] Validar registro/disponibilidade da marca **HELLAWIN**.
- [ ] Estimar custos operacionais (servidores, taxa de publicação Steam, suporte) antes de abrir vendas.

## Complemento de inventário da v0.0.22

Os 20 recursos levantados em [G03](gemini/PENDENCIAS_LICENCAS.md) seguem com comprovação comercial pendente. O inventário registra os arquivos e não concede licença.

- Efeitos em assets/art/ — vesper_attack.png, vesper_e.png, vesper_q.png, vesper_ult.png, lycan_attack.png, lycan_q.png, lycan_ult.png, saci_vfx.png, frank_vfx.png e shop_aura.png.
- Retratos em assets/art/portraits/ — ankh.png, banshee.png, cerberus.png, frank.png, jack.png, lycan.png, phantom.png, saci.png e vesper.png. Conferir a autorização dos originais e das variantes.
- Ícone na raiz — icon.svg.

## Protótipos da v0.0.23

Gemini entregou as folhas de movimento e efeitos de taurus, boitata, medusa e yeti em assets/art/ (sufixos _run.png e _vfx.png), quatro retratos em assets/art/portraits/ e os efeitos _vfx.png de phantom, ankh, banshee, cerberus e jack. Registro de origem na fila do Gemini. Para mostrar a cabeça inteira de Boitatá, o jogo usa uma região da folha de movimento. O retrato original fica preservado. Estudo do Egito desenhado em scripts/pharaoh_preview.gd. Comprovação comercial pendente.
