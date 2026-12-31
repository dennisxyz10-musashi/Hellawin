# HELLSHOP v0.0.10

Em Neon Graveyard, segure F ou View por três segundos sem sofrer dano. Solte e pressione novamente na base para abrir a loja. A partida solo pausa. Selecione o ícone para ler o efeito, depois use Comprar. Selecione um item equipado e use Vender para conferir o valor e confirmar ou cancelar.

O inventário tem seis espaços compartilhados, sem duplicatas. A coluna lateral mostra os [exclusivos experimentais](EXCLUSIVES.md) de Lycan, Vesper, Frank e Saci. Cada perfil inicial dispõe de 26 ofertas e os outros dois de 20. Cada venda confirmada do jogador usa o preço pago, arredondado para baixo após aplicar 50% na primeira, 25% na segunda e 15% nas seguintes. Recomprar não reinicia a contagem. Exemplo com Hellclaw de 450 Gold, retornos de 225, 112 e 67.

| Item | Gold | Efeito |
| --- | ---: | --- |
| Bloodfang | 500 | Recupera 10% do dano básico efetivo. |
| Bonebreaker | 500 | Ignora 15% da resistência física. |
| Bounty Hunter | 400 | +15% contra neutros e +10% contra estruturas. |
| Ghoststep | 400 | +10% de velocidade ao andar. |
| Hellbanner | 600 | Aura de dano físico e mágico. 5% solo ou 10% em equipe. |
| Hellclaw | 450 | +15% de dano físico. |
| Hexcore | 450 | +15% de dano mágico e elemental. |
| Ironhide | 400 | +20% de resistência física. |
| Last Stand | 550 | Abaixo de 25% de vida, escudo de 15% por 4 s. Recarga de 60 s. |
| Overdrive | 450 | +15% de velocidade de ataque. |
| Reanimator | 550 | Regenera 1,5% da vida máxima por segundo. |
| Soulkeeper | 550 | Aura de resistências. 5% solo ou 10% em equipe. |
| Soulpiercer | 500 | Ignora 15% da resistência mágica. |
| Soul Eater | 500 | Recupera 8% do dano mágico efetivo. |
| Spellguard | 400 | +20% de resistência mágica. |
| Time Rift | 500 | −10% de recarga de Q e E. |
| Titan Heart | 450 | +15% de vida máxima. |
| Unbound | 450 | −20% de duração do controle recebido. |
| Voodoo Circuit | 500 | +15% de duração do controle aplicado. |
| Warbeat | 550 | Aura de velocidade de ataque. 5% solo ou 10% em equipe. |

Auras de equipamento iguais não se somam. O raio é de 240 pixels e o efeito permanece por um segundo ao sair. A aura do Lycan é independente. Ajuste itens em data/items e auras em data/rules/equipment.tres. Mantenha descrições e valores sincronizados ao rebalancear.

O catálogo e os recursos visuais vieram do criador. A moldura usa regiões de assets/art/hellshop.jpg. O script tests/extract_icons.gd separa as cinco linhas de quatro itens de assets/art/items.jpg. A loja usa os ícones de assets/art/items e os valores da partida. A captura de demonstração usa saldo e compras simulados.
