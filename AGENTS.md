# HELLAWIN | Instruções para desenvolvimento

O criador decide o design e está aprendendo programação. Comunique-se em português brasileiro, explique termos técnicos e forneça passos simples para testar no editor.

## Continuidade entre Codex e Gemini

Antes de editar, leia [tarefas](Docs/TAREFAS.md) e [última passagem](Docs/PASSAGEM.md). Registre o ID e os arquivos em uso ao assumir uma tarefa. Ao parar, atualize a lista, o marcador da etapa no [roadmap](Docs/ROADMAP.md) e acrescente uma entrada ao diário com evidências e próximo passo. Preserve o trabalho local, inclusive os arquivos ainda sem commit. A lista organiza prioridades e não substitui decisões do criador.

## Antes de editar

1. Confira o estado do Git e preserve alterações locais. Leia [GDD](Docs/GDD.md), [decisões](Docs/DECISIONS.md), [plano](Docs/ROADMAP.md) e [histórico](Docs/CHANGELOG.md). Respeite a grafia Docs em sistemas sensíveis a maiúsculas.
2. Identifique a tarefa autorizada, arquivos afetados e critérios de aceitação. O plano não autoriza a etapa seguinte. Aguarde aprovação antes de iniciar gameplay.
3. Preserve requisitos APROVADOS. Trate EXPERIMENTAL como hipótese configurável. Mantenha EM ABERTO pendente. Em conflito, apresente o impacto e peça decisão ao criador. Preserve o DOCX de referência.

## Como desenvolver

- Use Godot 4 (base verificada em 4.8 estável) e GDScript. Priorize Windows e Steam Deck. Valide teclado e mouse e controle desde a primeira tarefa interativa. Use ações do InputMap, comandos independentes de dispositivo e navegação por foco. Não fixe os controles de teste como definitivos.
- Separe cenas de heróis, mapas e interface em scenes. Isole entrada em scripts/input e regras em scripts/systems. Mantenha uma única fonte de estado por sistema. A interface observa eventos e envia comandos, sem calcular recompensas ou dano.
- Centralize parâmetros em recursos .tres editáveis no Inspetor em data. Preserve identificadores e configurações salvas. Documente unidades e hipóteses. Consulte o capítulo 13 antes de criar módulos.
- Comece offline. Não antecipe servidores, APIs ou dependências pagas. Justifique dependências novas. Use assets com procedência e licença registradas. Não copie ativos de terceiros sem autorização de uso.
- Mantenha testes em tests. Não versione .godot nem credenciais. Não inclua documentação de referência como arte do jogo.

## Ao concluir

Teste uma mudança por vez. Execute importação e inicialização, depois os casos pertinentes do capítulo 16. Registre comandos, esperado, obtido, evidências e limitações. Regressões de XP, Gold, colisão, recarga ou vitória bloqueiam a entrega. Meça desempenho antes de afirmar que atingiu a meta experimental de 60 FPS.

Confira o diff. Atualize plano, histórico e decisões conforme o impacto. Só faça commit de escopo validado no repositório correto. Relate arquivos, resultado e como testar. Aguarde aprovação para prosseguir.
