---
titulo: Histórico de atualizações
resumo: Histórico editorial das atualizações publicadas do jogo.
ordem: 95
---

## 0.5-alpha — Expansão integrada

**Publicada em 03/12/2026 · PRs #15 e #16.**

- **Classes:** 12 classes, 36 subclasses e 13 personagens.
- **Arsenal:** 60 armas de dados, 14 comportamentos reutilizáveis e 33 passivas.
- **Combate elemental:** 12 elementos, 13 estados, 12 reações, resistências, vulnerabilidades e imunidades.
- **Defesa:** esquiva, redução de dano, armadura, resistência elemental, escudos, regeneração, roubo de vida, espinhos e barreiras.
- **Saque:** baús de quatro raridades, 16 relíquias e equipamento persistente com afixos, conjuntos e itens únicos.
- **Mundo:** 30 inimigos, cinco biomas, cinco variantes de chefe, obstáculos, perigos, altares, três dificuldades, oito maldições e 12 missões.
- **Progressão permanente:** maestria, 30 conquistas, bestiário, coleção, 12 cosméticos e recompensas em Ecos.
- **Menu:** Personagens, Missões, Loja, Equipamento, Coleção e Configurações.
- **Correções do PR #16:** partidas sem classe preservam a arena e o equilíbrio originais; baús só aparecem em partidas com classe; mortes em cadeia não quebram os laços de combate; smoke test resolve escolhas pendentes e confirma a retomada da partida.

**Validação:** 171 testes, 5.435 verificações e 0 falhas; smoke sem classe 10/10; smoke com 12 classes × 5 biomas 60/60; simulações de 5 minutos; testes da Wiki e do site; Playwright em computador e perfis mobile emulados. Publicação do jogo oficial verificada no commit `efe8893`. A sincronização de todas as páginas da Wiki foi tratada em correção documental posterior, sem alteração de gameplay.

**Limitações:** equilíbrio das classes ainda provisório. Monge no Santuário tem baixo desempenho; Druida, Necromante e Engenheiro podem morrer cedo em alguns biomas. Sem testes com pessoas ou celulares físicos. As mecânicas novas continuam `PROPOSTO_NAO_APROVADO` até aprovação de design.

---
titulo: Changelog
resumo: Registro editorial das mudanças funcionais das versões publicadas.
ordem: 95
---
## 0.4-alpha — O Despertar de Eudora

**Publicada em 26/11/2026 · PR #10.**

- **Mobile:** pausa manual, modo canhoto, joystick fixo ou flutuante, tamanho e altura configuráveis; preferências persistentes.
- **Builds:** Raio em cadeia, Coroa de cinzas e Vendaval de lâminas; Pacto do Eco como escolha de risco/recompensa.
- **Combate:** estados de queimadura, lentidão, empurrão, escudo e vulnerabilidade.
- **Inimigos:** Tecelão, Semeador e elites Veloz, Blindado e Gerador.
- **Eventos:** elites periódicos, Fenda do Eco, Maré e Calmaria.
- **Chefe:** atordoamento após investida, janela de vulnerabilidade e ataque Prisão de ecos.
- **Feedback:** som procedural, estouros nos abates, números de dano seletivos e tremor de câmera.

As mecânicas novas de gameplay continuam experimentais no eixo de design até aprovação individual do proprietário. A personalização mobile já estava aprovada. Não houve teste em celulares físicos nem com pessoas.

## Histórico anterior

- **0.3-alpha:** expansão de armas, inimigos, Sentinela do Eco, esquiva, resultados e progressão permanente.
- **0.2-alpha:** experiência, orbes, level-up e seis melhorias.
- **0.1-alpha:** controles, câmera isométrica, arma automática e hordas.

O registro detalhado, incluindo motivos, arquivos e testes, está no [changelog do repositório](https://github.com/ederkm40/Cronicas-de-Eudora/blob/main/docs/CHANGELOG.md).
