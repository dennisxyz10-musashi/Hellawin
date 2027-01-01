# G03 · Pendências de Procedência e Licenças de Assets (M10)

- **Data:** 01/01/2027 · **Commit de referência:** `ceaa687`
- **Método:** confronto entre `Docs/ASSETS_LICENSES.md` e todos os arquivos de imagem, áudio e fonte rastreados via `git ls-files`. Nenhuma autorização comercial foi presumida.

## Totais revisados por pasta (`git ls-files`)

| Pasta | Arquivos rastreados | Documentados em `ASSETS_LICENSES.md` | Sem entrada em `ASSETS_LICENSES.md` | Entra na distribuição? |
| --- | ---: | ---: | ---: | --- |
| `assets/art/` (raiz) | 22 | 12 | **10** | **Sim (prioridade alta)** |
| `assets/art/items/` | 20 | 20 (agrupados) | 0 | **Sim (prioridade alta)** |
| `assets/art/portraits/` | 9 | 0 | **9** | **Sim (prioridade alta)** |
| `assets/audio/` | 1 | 1 | 0 | **Sim (prioridade alta)** |
| `assets/fonts/` | 0 | 0 (fonte padrão Godot) | 0 | Não (usa fallback da engine) |
| Raiz (`icon.svg`) | 1 | 0 | **1** | **Sim (ícone do executável)** |
| `Docs/figuras/` | 18 | 18 (agrupados) | 0 | **Não** (isolado por `.gdignore`) |
| **Total** | **71** | **51** | **20** | — |

## Caminhos sem origem ou licença documentada em `ASSETS_LICENSES.md`

### 1. Entra na distribuição — Prioridade Alta

1. **VFX de habilidades e aura da loja (10 arquivos em `assets/art/`):**
   - Grupo Vesper VFX (4): `assets/art/vesper_attack.png`, `assets/art/vesper_e.png`, `assets/art/vesper_q.png`, `assets/art/vesper_ult.png`
   - Grupo Lycan VFX (3): `assets/art/lycan_attack.png`, `assets/art/lycan_q.png`, `assets/art/lycan_ult.png`
   - VFX gerados em sessão (2): `assets/art/saci_vfx.png`, `assets/art/frank_vfx.png`
   - Aura procedural (1): `assets/art/shop_aura.png`
   - *Comprovação faltante:* registrar origem exata (fornecido pelo criador vs gerado por IA vs procedural em código) e política de uso comercial da loja alvo (ex.: Steam).
2. **Retratos de heróis (9 arquivos em `assets/art/portraits/`):**
   - `ankh.png`, `banshee.png`, `cerberus.png`, `frank.png`, `jack.png`, `lycan.png`, `phantom.png`, `saci.png`, `vesper.png`
   - *Agrupamento:* variantes recortadas diretamente dos spritesheets `assets/art/*_run.png`; herdam a mesma pendência comercial dos spritesheets de origem.
3. **Ícone do projeto (1 arquivo na raiz):**
   - `icon.svg` (ícone padrão da Godot Engine; substituir por ícone próprio da marca **HELLAWIN** antes da publicação).

### 2. Já listados em `ASSETS_LICENSES.md`, mas ainda com licença comercial pendente

- Cenário e unidades: `assets/art/neon_graveyard.png`, `assets/art/graveyard_units.png`, `assets/art/hellshop.jpg`, `assets/art/items.jpg` + 20 recortes em `assets/art/items/*.png`.
- Spritesheets dos 9 heróis: `assets/art/{ankh,banshee,cerberus,frank,jack,lycan,phantom,saci,vesper}_run.png`.
- Trilha sonora: `assets/audio/supernatural_mischief.mp3`.
- *Comprovação faltante:* contrato/recibo/licença escrita ou declaração de autoria original para distribuição comercial, além de confirmação da marca **HELLAWIN**.

### 3. Fora da distribuição — Prioridade Baixa

- `Docs/figuras/image1.jpg` a `image18.jpg` (18 arquivos de referência do GDD, bloqueados pelo `.gdignore`; manter fora do pacote exportado).
