# HELLAWIN | Plano de desenvolvimento

## Situação em 30/12/2026

Etapa 0 validada parcialmente na cópia de trabalho. Falta aplicar ao repositório original e conferir a janela no Windows. No Godot 4.8, importe project.godot e pressione F5. A cena deve abrir vazia, sem personagem ou menus. F8 encerra o teste.

## Próxima tarefa proposta, aguardando aprovação

Montar a TestArena com duas alturas e um personagem provisório. Verificar caminhada, salto ajustável, subida por baixo, descida voluntária e transporte por plataforma móvel com teclado e controle (MOV-02). Deixar inimigos, inventário, rede e arte final para depois.

O primeiro protótipo offline terá Neon Graveyard, Lycan, Vesper, Frank e Saci. Validar primeiro em treino solo e depois com dois jogadores locais. Reservar teste específico de exportação, leitura da interface e controle no Steam Deck. Consultar [critérios de aceitação](GDD.md#16-testes-de-aceitação).

## 15. Roadmap de produção

Estimativas experimentais de esforço humano, não prazos garantidos. Com 7–15 h/semana, cerca de 100 h equivalem a 7–15 semanas de dedicação, sem contar obstáculos técnicos e retrabalho.

| Etapa | h estimadas | Entrega / aprovação |
| --- | --- | --- |
| 0. Configuração | 6 | Godot, Git, projeto abre e executa; instruções simples. |
| 1. Movimentação | 14 | Graybox; colisões, plataformas, saltos, input e câmera. |
| 2. Combate | 20 | Lycan e Vesper, dano, projéteis, cooldowns, feedback; depois Frank e Saci. |
| 3. Mundo | 16 | Ondas, neutros, torres, barreiras, stealth e boss defensivo. |
| 4. Progressão | 14 | XP, Gold, pickup, comeback configurável, talentos e itens iniciais. |
| 5. Interface / local | 12 | HUD, menu, loja, painel debug; testes individuais e com amigos. |
| 6. Validação visual | 18 | Arte provisória, ajustes, regressões, primeira compilação Windows, teste de controle. |

### Evolução posterior

- 0.2: completar 6+ heróis, itens/talentos e arena de testes 3v3.

- 0.3: mapa Neon Graveyard completo, objetivos, boss e polimento da UI.

- 0.4: sprites e efeitos finais de pequena seleção; áudio e performance.

- 0.5: partidas privadas online, autoridade de servidor, visibilidade segura e reconexão.

- 0.6+: testes 3v3, balanceamento com pessoas, segundo mapa, Steam Deck, expansão de elenco.

- 1.0 comercial: somente após validar público, custo operacional, qualidade e licenças.

**EM ABERTO**  —  Detalhar calendário semanal após primeiro milestone; orçamento de novas ferramentas, servidor, publicação e arte definitiva só após demanda comprovada.
