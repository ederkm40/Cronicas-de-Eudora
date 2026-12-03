# Roadmap

O plano segue as fases do documento de criação: conceito → protótipo → vertical slice → produção → testes → lançamento. O projeto continua na **fase 1, protótipo**. A 0.5-alpha ampliou conteúdo e sistemas, mas não encerra a fase nem substitui a validação com pessoas, que permanece adiada pelo proprietário.

## Feito

### 0.1-alpha: projeto base
- Projeto Godot 4.7 em texto puro, com publicação automática no GitHub Pages.
- Cena 3D com câmera ortográfica de aparência isométrica, joystick flutuante, WASD e setas.
- Arma automática e hordas crescentes de até 300 inimigos com MultiMesh.
- HUD, derrota e reinício. Smoke test no workflow.

### 0.2-alpha: Ecos da Evolução
- Orbes de experiência com coleta por proximidade, barra de XP e curva de experiência crescente.
- Level-up com pausa total, três ofertas e seis melhorias acumuláveis.
- Testes específicos, smoke test de ponta a ponta e simulação prolongada.

### Infraestrutura: Wiki, prévias e memória
- Wiki pública em `/wiki/`, gerada a partir de `wiki-src/`, com categorias e painel de desenvolvimento.
- Prévia jogável e Wiki candidata para cada Pull Request, em `/previews/pr-N/`.
- `AGENTS.md`, `docs/IA/`, relatórios por versão, decisões técnicas e changelog.
- Claude Code desenvolve; ChatGPT acompanha e mantém a documentação editorial; o proprietário faz merge.

### 0.3-alpha: grande expansão do combate (PR #5)
- Aura de brasas e Lâmina orbital em espaços próprios, com cinco níveis; ofertas de armas novas, evoluções e melhorias; troca e bloqueio de opções.
- Inimigos com comportamentos próprios e entrada gradual; Sentinela do Eco aos dez minutos.
- Esquiva por duplo toque no joystick ou Espaço no computador; vitória ao derrotar o chefe e tela de resultados.
- Primeira camada de progressão permanente com Ecos e quatro melhorias.

### 0.4-alpha: O Despertar de Eudora (PR #10)
- Personalização mobile: destro/canhoto, joystick fixo ou flutuante, tamanho e altura; som, tremor e números configuráveis.
- Som procedural, números de dano, estouros e tremor.
- Três evoluções de armas, Pacto do Eco, estados de combate, Tecelão, Semeador e elites.
- Eventos Fenda do Eco, Maré e Calmaria; melhorias no chefe.

### Manutenção pós-0.4-alpha (PR #12)
- Correção do texto da Atração do eco.
- Extração do desenho dos inimigos para EnemyRenderer e decisão técnica 0013.
- Testes e documentação de manutenção sem alterar a versão de gameplay.

### 0.5-alpha: Expansão integrada (PRs #15 e #16, publicada em 03/12/2026)
- **Personagens:** 12 classes, 36 subclasses e 13 personagens; escolha de classe opcional.
- **Arsenal:** 60 armas orientadas a dados, 14 comportamentos reutilizáveis e 33 passivas.
- **Combate:** 12 elementos, 13 estados, 12 reações e defesa com armadura, resistências, escudos, regeneração, roubo de vida, espinhos e barreiras.
- **Saque:** baús, 16 relíquias e equipamento persistente com cinco raridades, cinco espaços, 26 afixos, quatro conjuntos e 11 únicos.
- **Mundo:** 30 inimigos, cinco variantes de chefe, cinco biomas com obstáculos, perigos e altares.
- **Progressão:** 12 missões, três dificuldades, oito maldições, maestria, 30 conquistas, bestiário, coleção e 12 cosméticos.
- **Menu e save:** Personagens, Missões, Loja, Equipamento, Coleção e Configurações; save v2 com migração.

O primeiro CI pós-merge do PR #15 encontrou falha no smoke test. O PR #16 corrigiu a partida sem classe, os baús indevidos e os laços de mortes em cadeia; o smoke passou a resolver escolhas pendentes e confirmar a retomada da partida. A publicação oficial do jogo foi confirmada no commit `efe8893`.

## Próximas prioridades (fase 1, protótipo)

| Etapa | Objetivo | Situação |
|---|---|---|
| Balanceamento da expansão | Ajustar classes e combinações de bioma; criar modo de simulação dedicado às classes | **Pendente**; valores atuais são provisórios |
| Apresentação audiovisual | Substituir formas, projéteis e invocações geométricos por arte evoluída | **Pendente** |
| Recompensa de elites | Avaliar baús ou outra recompensa para elites | **Pendente de decisão** |
| Validação externa | Testar com 5 a 10 pessoas em celulares físicos | **Adiada pelo proprietário** para depois de mais evolução do jogo |
| Documentação | Manter Wiki, changelog, README e handoff das IAs coerentes com cada publicação | **Contínua** |

A validação com pessoas não é pré-requisito para integrar manutenção ou novas etapas enquanto permanecer adiada. Quando for retomada, deve observar ritmo das hordas, dificuldade e legibilidade, valor da Fenda do Eco, naturalidade da esquiva, usabilidade dos controles e desempenho em aparelho real.

## Depois do protótipo (fase 2, vertical slice)

- Loot que muda regras, cidade simples e progressão permanente entre partidas.
- Uma classe completa, uma fase com arte e som finais e um chefe.
- Exportação Android (APK) além da versão Web.

## Pendências registradas

- Ajustar o equilíbrio com dados das classes; o modo de simulação dedicado ainda não existe.
- Evoluir a arte provisória dos inimigos, projéteis e invocações.
- Avaliar recompensas para elites.
- Decidir o que fazer com orbes muito distantes (sumir, fundir ou puxar de longe).
- Retomar a validação com pessoas em celulares físicos quando o proprietário decidir.
