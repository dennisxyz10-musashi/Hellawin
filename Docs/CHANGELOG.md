# HELLAWIN | Histórico de alterações

## 30/12/2026 — Preparação local sobre a8df013

- Convertido o GDD v1.0 em Markdown com 32 tabelas e 18 imagens. Preservado o DOCX original.
- Criados AGENTS.md, plano, registro de decisões e histórico. Organizadas pastas de cenas, sistemas, entrada, dados, recursos visuais e sonoros e testes.
- Definida a cena principal vazia scenes/main.tscn. Nenhum script, controle ou sistema de gameplay implementado.

### Validação na cópia

Com Godot 4.8 estável no Windows, usando uma pasta temporária para preferências do editor, os comandos abaixo terminaram com código 0, como esperado.

~~~text
godot --headless --path . --import
godot --headless --path . --quit-after 3
~~~

O nome godot representa o executável local. O teste confirma importação e três iterações sem interface gráfica. Janela, renderização, dispositivos, exportação e Steam Deck ainda não foram avaliados. Nenhum caso de gameplay do capítulo 16 foi executado.
