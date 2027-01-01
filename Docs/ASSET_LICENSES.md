# HELLAWIN | Governança de Licenças de Assets

- **Data:** 01/01/2027 · **Commit auditado:** `56ef420` (`v0.0.23`)
- **Relação com documentos existentes:** este documento complementa (sem sobrescrever) o inventário de assets internos em [ASSETS_LICENSES.md](ASSETS_LICENSES.md) e a auditoria de pendências em [gemini/PENDENCIAS_LICENCAS.md](gemini/PENDENCIAS_LICENCAS.md).

---

## 1. Política de licenças para distribuição comercial (Steam / Windows / Steam Deck)

| Licença | Permitida? | Uso comercial | Modificação | Atribuição obrigatória | Cuidados obrigatórios |
| --- | :---: | :---: | :---: | :---: | --- |
| **CC0 1.0 Universal** | **Sim (prioritária)** | Sim | Sim | Não (recomendada) | Não usar nome/logo do autor (ex.: Kenney) como endosso. |
| **MIT / BSD / ISC** | **Sim** | Sim | Sim | **Sim** (manter copyright + texto da licença) | Registrar em `Docs/THIRD_PARTY_NOTICES.md` e distribuir junto ao jogo. |
| **Apache 2.0** | **Sim** | Sim | Sim | **Sim** (manter `LICENSE` e `NOTICE` se houver) | Documentar modificações feitas nos arquivos. |
| **SIL OFL 1.1** (fontes) | **Sim** | Sim | Sim | **Sim** (manter `OFL.txt`) | Não vender a fonte isoladamente; não usar Nome Reservado se modificar glifos. |
| **CC BY 3.0 / 4.0** | **Sim (com controle)** | Sim | Sim | **Sim (obrigatória)** — autor, título, fonte, licença e se houve adaptação | Exige lista exata de cada arquivo/autor nos créditos do jogo e em `THIRD_PARTY_NOTICES.md`. |
| **CC BY-SA / GPL / LGPL (mídia)** | **Evitar / Rejeitar** | Restrito (copyleft) | Exige mesma licença | Sim | Exclusão por escolha do projeto. Copyleft não proíbe uso comercial. |
| **CC BY-NC / Sem licença / Extraído de jogos** | **PROIBIDA (`E`)** | **Não** | — | — | Rejeição imediata; nunca commitar no repositório. |

---

## 2. Estado de verificação das fontes avaliadas e adquiridas

| Fonte | Licença verificada | Commit / Versão | Classificação | Status / Regra de uso no HELLAWIN |
| --- | --- | --- | :---: | --- |
| `Calinou/kenney-particle-pack` | CC0 1.0 | `ab70866` | **A** | **Adquirido (18 PNGs)** em `assets/third_party/kenney_particles/` + `assets/shared/vfx/textures/`. |
| `google/fonts` (`Oxanium` + `Exo 2`) | SIL OFL 1.1 | `d50d12f` | **A** | **Adquirido (2 TTFs + `OFL.txt`)** em `assets/third_party/fonts/` + `assets/shared/ui/fonts/`. |
| `lucide-icons/lucide` | ISC + MIT | `3a60c05` | **A** | **Adquirido (12 SVGs + `LICENSE`)** em `assets/third_party/lucide/` + `assets/shared/icons/`. |
| `receptron/jinglescript` (SFX Kenney CC0) | MIT / CC0 | `be349f6` | **A** | **Adquirido (5 WAVs + `LICENSE`)** em `assets/third_party/jinglescript_sfx/` e `assets/shared/audio/`. |
| `kai777123/godot-4-free-vfx` | MIT | `30d1276` | **B** | **Adquirido (4 shaders + `LICENSE`)** em `assets/third_party/godot_4_free_vfx/` + `assets/shared/vfx/shaders/`. |
| `kenney.nl` (`input-prompts`, `ui-pack`, `sci-fi-sounds`) | CC0 1.0 | Site oficial | **A / B** | Liberado para download manual direto do site oficial Kenney (links dinâmicos). |
| `game-icons/icons` | CC BY 3.0 | — | **B** | Opcional; exige crédito por autor caso seja importado no futuro. |
| Spyridon-Pikoulas/godot-vfx-2d-free | Não confirmada | 404 | F | Bloqueado |
| `haowg/GODOT-VFX-LIBRARY` | MIT | — | **B** | Reserva opcional já verificada via GitHub API. |
| `gdquest-demos/godot-shaders` | MIT (código) / mista (mídia) | — | **D** | Referência técnica (apenas código `.gdshader` MIT). |
| `godotengine/godot-demo-projects` | MIT | — | **D** | Referência técnica oficial. |
| `effekseer/EffekseerForGodot4` | MIT | — | **D (adiado)** | Plugin externo não instalado. |
| KapowFX (MIT no repositório), GeorgeQLe e Mcamento8 | Verificar ativos individuais | Ver catálogo | D/F | Públicos, não integrados |
| `Tiddybub/2d-assets`, `zuujis-cc0/opengameart-kenney-2d-art`, `freesound.org`, `opengameart.org`, `itch.io`, `godotshaders.com` | **Mista / espelho** | — | **C / F** | Não baixados; exigiriam auditoria individual. |

---

## 3. Pendências nos assets internos atuais (não alterar sem autorização)

- Conforme [ASSETS_LICENSES.md](ASSETS_LICENSES.md) e [gemini/PENDENCIAS_LICENCAS.md](gemini/PENDENCIAS_LICENCAS.md), permanecem com **status comercial pendente** os spritesheets dos 13 heróis, cenários (`neon_graveyard.png`, `pharaoh_exe.png`), `graveyard_units.png`, `hellshop.jpg`, `items.jpg`, os VFX PNGs atuais e a faixa `supernatural_mischief.mp3`.
- A política da Steam exige transparência sobre procedência de arte assistida/gerada; resolver em `M10-01` antes do lançamento comercial.
