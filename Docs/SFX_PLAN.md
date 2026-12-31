# HELLAWIN | Plano de Efeitos Sonoros — SFX (M04)

Mapeamento de eventos de áudio para a etapa **M04** (hoje o projeto possui apenas a trilha contínua `assets/audio/supernatural_mischief.mp3` em `scripts/music.gd`).

## 1. Arquitetura sugerida (sem dependências externas)

- Criar autoload `Sfx` (`scripts/sfx.gd`) com pool de 8–12 `AudioStreamPlayer` (ou `AudioStreamPlayer2D` opcional para mundo) e controle de volume independente da música (`Music`).
- Suporte a fallback silencioso se o arquivo `.ogg`/`.wav` ainda não existir (evita erros no headless e na exportação).
- Registrar procedência e licença de cada SFX em [ASSETS_LICENSES.md](ASSETS_LICENSES.md).

## 2. Catálogo prioritário de eventos

| Categoria | Evento | Origem no código |
| --- | --- | --- |
| **Combate** | Ataque básico (corpo a corpo / disparo) | `basic_attack.gd::command` |
| **Combate** | Habilidade Q / E / Ultimate ativada | `skills.gd::cast` |
| **Combate** | Impacto / dano recebido / abate | `skills.gd::receive_damage`, `world_unit.gd::defeated` |
| **Mundo** | Disparo da torre + splash em creeps | `world_unit.gd::_physics_process` |
| **Mundo** | Queda de torre / abertura de barreira | `world.gd::remove_unit` |
| **Mundo** | Aviso e início de *Blood Moon* | `world.gd::_step_blood_moon` |
| **Mundo** | Golpe anunciado do Coveiro (`slam`) | `world.gd::slam` |
| **Economia / UI** | Coleta de moeda / subir de nível | `progression.gd` |
| **Economia / UI** | Compra, venda e erro na `HELLSHOP` | `build_menu.gd` |
| **Economia / UI** | Retorno à base concluído (`F`) | `world.gd::_teleport` |
| **Economia / UI** | Vitória / Derrota | `world.gd::remove_unit` (`Kind.CORE`) |

## 3. Validação prevista

- Testar volume equilibrado entre música (`supernatural_mischief.mp3`) e SFX em Windows e Steam Deck.
- Garantir que o botão de mudo (`P`) respeite a preferência do jogador e que a execução `--headless` siga sem avisos.
