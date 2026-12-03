---
titulo: Arquivo histórico de prompts
resumo: Registro cronológico dos prompts e solicitações usados no desenvolvimento de Crônicas de Eudora.
ordem: 25
---
Este arquivo guarda o histórico de instruções dadas às IAs durante o desenvolvimento, etapa por etapa. O objetivo é permitir rastreabilidade: entender o que foi pedido, quais limites foram definidos e como cada entrega evoluiu.

## Como ler este arquivo

- **Transcrição literal recuperada:** o texto original do prompt foi localizado e preservado sem alterações.
- **Resumo recuperado:** o histórico confirma o pedido e seus pontos principais, mas não contém o texto integral.
- **Reconstrução editorial:** síntese organizada a partir das decisões e entregas documentadas. Não deve ser tratada como prompt original.
- **A recuperar:** sabemos que houve uma solicitação, mas ainda não temos conteúdo suficiente para registrá-la com segurança.

Não inventar texto para preencher lacunas. Quando o prompt original estiver disponível em uma conversa, ele deve ser copiado integralmente, incluindo listas, critérios e restrições.

## Índice cronológico

| Etapa | Tema | Registro disponível |
|---|---|---|
| 0.1-alpha | Fundação do projeto | Resumo recuperado |
| 0.2-alpha — Ecos da Evolução | Experiência, orbes, level-up e melhorias | Resumo recuperado |
| Infraestrutura | CI, ferramentas de qualidade e fluxo de PR | Resumo recuperado |
| 0.3-alpha — Grande expansão do combate | Armas, ofertas, inimigos, chefe, esquiva, resultados e Ecos | Resumo recuperado |
| PR #6 | Wiki pública e prévias | A recuperar |
| PR #7 | Manutenção pós-0.3-alpha + Documento Mestre de Sistemas | Resumo recuperado |
| PR #8 | Atualização da Wiki e changelog após PR #7 | Resumo recuperado |
| Etapa 3 / PR #10 | O Despertar de Eudora, evolução do núcleo de gameplay | Resumo recuperado |
| PR #12 | Manutenção pós-0.4-alpha | Resumo recuperado |
| 0.5-alpha — Expansão integrada | Classes, arsenal, elementos, saque, equipamento, mundo e progressão | Resumo recuperado, com trechos literais |
| 0.6-alpha — Identidade das classes | Mecânicas de classe, combate avançado, builds, sinergias e recompensas de elite | Transcrição literal recuperada |
| Próximas etapas | Novos pedidos de desenvolvimento | A registrar literalmente |

## 0.1-alpha — Projeto base

**Situação do registro:** resumo recuperado; prompt integral não localizado no contexto disponível.

**Pedido confirmado:** criar a fundação jogável de Crônicas de Eudora, um RPG de ação isométrico de hordas, com foco em execução Web e possibilidade de jogar no celular.

**Escopo identificável na entrega:** personagem controlável, câmera isométrica, joystick flutuante, teclado, arma automática, hordas, HUD e exportação Web.

**Restrições de processo identificadas:** manter o projeto executável no navegador e preservar a possibilidade de testar em dispositivos móveis.

## 0.2-alpha — Ecos da Evolução

**Situação do registro:** resumo recuperado; prompt integral não localizado no contexto disponível.

**Pedido confirmado:** acrescentar o primeiro ciclo de progressão durante a partida.

**Escopo identificável na entrega:** inimigos geram orbes de experiência; coleta de XP; subida de nível com pausa e três opções; seis melhorias com limites; barra de XP e testes automatizados.

## Infraestrutura — qualidade e fluxo de desenvolvimento

**Situação do registro:** resumo recuperado; prompt integral não localizado no contexto disponível.

**Pedido confirmado:** auditar e melhorar a infraestrutura de desenvolvimento sem acrescentar custos ou exigir ferramentas pagas, preservando o fluxo pelo navegador e a proteção da branch principal.

**Escopo identificável:** ferramentas de lint e formatação, testes automatizados, CI, prévias de Pull Request, documentação para continuidade por IA e fluxo de branches/PRs. A auditoria também registrou ferramentas que estavam ausentes ou parcialmente configuradas.

## 0.3-alpha — Grande expansão do combate

**Situação do registro:** resumo recuperado; o histórico disponível confirma os principais requisitos, mas não preserva o prompt integral.

**Pedido confirmado:** evoluir o combate de ponta a ponta, ampliando variedade, escolhas de build, inimigos, encontro final, esquiva e progressão entre partidas.

**Escopo identificável:**
- Duas armas novas com espaços próprios: Aura de brasas e Lâmina orbital.
- Ofertas de armas, evoluções e melhorias no level-up.
- Troca e bloqueio de ofertas, com limites por partida.
- Quatro tipos adicionais de inimigo e entrada gradual por tempo.
- Sentinela do Eco como chefe de dez minutos.
- Esquiva por duplo toque no joystick e tecla Espaço no PC.
- Vitória, derrota, tela de resultados e reinício limpo.
- Ecos e quatro melhorias permanentes.
- Testes automatizados, simulação de equilíbrio e prévia Web.

**Limite importante:** funcionalidades antecipadas de etapas futuras não significam que todo o escopo dessas etapas esteja concluído.

## PR #6 — Wiki pública e prévias

**Situação do registro:** a entrega está documentada; prompt integral a recuperar.

**Objetivo identificável:** disponibilizar Wiki pública, painel de desenvolvimento, prévias por Pull Request e documentação técnica organizada, sem publicar versões ainda em revisão.

## PR #7 — ETAPA INTEGRADA: MANUTENÇÃO PÓS-0.3-ALPHA + DOCUMENTO MESTRE DE SISTEMAS

**Situação do registro:** resumo recuperado a partir do pedido e dos documentos técnicos; prompt integral não localizado.

**Pedido confirmado:** executar em uma única etapa integrada a manutenção pós-0.3-alpha e a criação do Documento Mestre de Sistemas, sem transformar manutenção em nova versão de gameplay.

**Escopo confirmado:**
- Separar build de produção e build QA, garantindo que a ponte de testes nunca seja publicada.
- Corrigir a validação e recuperação do arquivo de progresso.
- Corrigir a retomada do joystick depois do level-up.
- Fazer limpeza de arquivos temporários.
- Criar o Documento Mestre abrangendo o jogo inteiro, não apenas itens: inimigos, armas, evolução, poderes, estágios, coleções, captadores e demais sistemas.
- Separar estados de design, implementação e validação.
- Manter propostas não aprovadas claramente identificadas e sem autorização implícita para implementação.
- Atualizar a documentação técnica e entregar por branch e Pull Request, sem merge automático.

**Resultado documentado:** PR #7 integrado em 26/11/2026. A versão do jogo permaneceu 0.3-alpha.

## PR #8 — Atualização da Wiki e changelog após PR #7

**Situação do registro:** resumo recuperado; prompt integral não localizado.

**Pedido confirmado:** atualizar a Wiki com as mudanças efetivamente integradas no PR #7, corrigir informações desatualizadas e atualizar o changelog, mantendo a distinção entre manutenção técnica e versão de gameplay.

**Escopo identificável:** atualizar painel, funcionalidades, testes, problemas conhecidos, joystick, progressão, histórico de versões e página inicial. A documentação deveria refletir os resultados de testes e manter explícito que testes físicos com pessoas ainda não tinham sido feitos.

## Diretrizes permanentes para os próximos prompts

As regras abaixo devem acompanhar os próximos pedidos de desenvolvimento, salvo decisão expressa em contrário:

1. Responder em português do Brasil.
2. Preservar a branch `main`; desenvolver em branch própria e entregar Pull Request.
3. Não fazer merge sem autorização explícita do proprietário.
4. Não declarar recurso como implementado, testado ou publicado sem evidência.
5. Separar o que foi aprovado do que é proposta.
6. Não transformar manutenção ou documentação em nova versão de gameplay.
7. Priorizar celular, mantendo suporte a PC.
8. Registrar testes, resultados, limitações e arquivos alterados.
9. Atualizar este arquivo com o prompt literal de cada nova etapa, na ordem de envio.
10. Se houver mais de um prompt na mesma etapa, guardar todos, numerados e sem fundi-los.

## Modelo para cada novo registro

### [Número e nome da etapa]

- **Data:**
- **PR/branch/commit:**
- **Situação do texto:** transcrição literal recuperada / resumo recuperado / reconstrução editorial.
- **Prompt 1:**

> Colar aqui o prompt integral, preservando a redação original.

- **Prompt 2:** (repetir quando houver)
- **Resultado:** link para relatório, PR e versão.
- **Observações:** decisões, correções e limites relevantes.


## Etapa 3 — O Despertar de Eudora (0.4-alpha, PR #10)

**Situação do registro:** resumo recuperado a partir da solicitação do proprietário, do prompt de execução preparado nesta conversa e do relatório técnico. O pedido literal do proprietário foi: “vamos lá então seja extremamente criativo nesse prompt. Quero muita evolução.”

**Objetivo confirmado:** transformar a 0.3-alpha em uma experiência mais rica, com evolução substancial do combate, builds, inimigos, chefes, eventos, progressão, controles mobile, identidade audiovisual e desempenho. A orientação exigia auditoria antes de implementar, liberdade criativa com critérios, respeito ao Documento Mestre, testes automatizados, branch própria e Pull Request sem merge automático.

**Resultado:** PR #10 integrado em 26/11/2026 como 0.4-alpha. Foram adicionadas configurações mobile, três evoluções de armas, Pacto do Eco, estados de combate, Tecelão, Semeador, elites, eventos, novas mecânicas da Sentinela, som procedural e feedback audiovisual. As mecânicas novas de gameplay permanecem experimentais no eixo de design; a personalização mobile já era aprovada.

**Registro da entrega:** [PR #10](https://github.com/ederkm40/Cronicas-de-Eudora/pull/10) · [relatório 0.4-alpha](https://github.com/ederkm40/Cronicas-de-Eudora/blob/main/docs/versoes/0.4-alpha/RELATORIO.md).



## PR #12 — Manutenção pós-0.4-alpha

**Situação do registro:** resumo recuperado a partir do pacote técnico entregue pelo Claude Code em docs/IA/ENTREGA_PARA_CHATGPT.md e do relatório docs/versoes/manutencao-pos-0.4/RELATORIO.md.

**Objetivo confirmado:** corrigir a descrição da melhoria permanente Atração do eco, tirar o EnemyManager do limite de métodos públicos do verificador e alinhar a documentação técnica à 0.4-alpha já publicada, sem criar uma nova versão de gameplay.

**Escopo confirmado:**
- Corrigir o texto da loja para “+20% no raio do ímã dos orbes por nível”, sem alterar efeito ou preços.
- Extrair o desenho dos inimigos para a classe EnemyRenderer, reduzindo EnemyManager de 890 para 772 linhas e de 20 para 18 métodos públicos.
- Mover is_on_screen para CameraRig e retirar do gerenciador o contador usado apenas pelos testes.
- Registrar a decisão técnica 0013 e atualizar Documento Mestre, catálogos e documentação técnica.

**Testes locais informados:** 73 testes, 4.624 verificações e zero falhas; lint, formatação, smoke test, simulação de 300 segundos, testes da Wiki e montagem do site aprovados. A comparação da simulação entre main e a branch não encontrou diferença de resultado ou desempenho além da variação normal do servidor.

**Resultado:** PR #12 integrado. A versão oficial continua **0.4-alpha**. A manutenção não altera equilíbrio, conteúdo, progressão ou economia. Os testes de navegador e a prévia foram verificados no workflow do GitHub; perfis móveis foram emulados no Chromium, não testados em aparelhos físicos.

**Referências:** [PR #12](https://github.com/ederkm40/Cronicas-de-Eudora/pull/12) · [relatório da manutenção](https://github.com/ederkm40/Cronicas-de-Eudora/blob/main/docs/versoes/manutencao-pos-0.4/RELATORIO.md) · [pacote de fatos](https://github.com/ederkm40/Cronicas-de-Eudora/blob/main/docs/IA/ENTREGA_PARA_CHATGPT.md).

## 0.5-alpha — Expansão máxima e integrada

**Situação do registro:** resumo recuperado, com trechos literais. O texto integral do prompt ("COMANDO DE EXECUÇÃO: EXPANSÃO MÁXIMA E INTEGRADA DE CRÔNICAS DE EUDORA") não foi preservado no contexto de quem escreveu este registro.

**Pedido confirmado:**

- 12 classes com 3 subclasses cada, todas funcionais.
- Arsenal orientado a dados com comportamentos reutilizáveis, evoluções e sinergias.
- 11 elementos mais o Físico, com estados e reações.
- Defesa completa.
- Baús de raridades e tipos variados, relíquias, armas e equipamentos.
- Equipamento persistente separado do inventário da partida, com afixos, únicos e conjuntos.
- Inimigos e chefes modulares, com resistências, vulnerabilidades e fases.
- Biomas, obstáculos, objetos interativos, eventos, missões, dificuldades e maldições.
- Progressão permanente: Ecos, desbloqueios, maestria, conquistas, bestiário, coleções e cosméticos.
- Interface para celular e computador, com um dedo e sem sobrecarregar a tela de combate.
- Arquitetura orientada a dados e save com migração versionada.
- Documentação completa, Wiki oficial com os estados PLANEJADO, EM_DESENVOLVIMENTO, IMPLEMENTADO, TESTADO e PUBLICADO, testes abrangentes e relatório final.

**Trechos literais preservados:**

- "Não quero outra rodada de planejamento. Quero implementação."
- "Não faça commits diretamente na main. Trabalhe em uma branch apropriada. Não sobrescreva alterações existentes. Não faça merge sem autorização explícita do proprietário. Preserve o histórico."
- "Não adicione serviços pagos, APIs pagas ou dependências comerciais sem autorização."
- "Não converta o projeto para 2D."
- "Não remova funcionalidades existentes."
- "Não apague nem reinicie os dados dos jogadores."
- "Não marque algo como testado sem testes correspondentes. Não marque como publicado algo que não esteja na versão oficial."
- "DIRETRIZ FINAL: PARE DE APENAS PLANEJAR. IMPLEMENTE A EXPANSÃO MÁXIMA POSSÍVEL, DE FORMA INTEGRADA, TESTÁVEL E DOCUMENTADA."

**Restrição adicional:** não copiar a identidade, os nomes nem a ambientação de outro jogo usado como referência; nenhuma arte de terceiros no repositório.

**Resultado:** ver `docs/versoes/0.5-alpha-expansao/RELATORIO.md` (no Painel de desenvolvimento, em Relatórios).

## 0.6-alpha — Identidade das classes, combate avançado e progressão de builds

- **Data:** 03/12/2026
- **PR/branch:** branch `claude/bold-clarke-aixtws`; o PR é aberto ao fim da etapa (ver o relatório da 0.6-alpha).
- **Situação do texto:** transcrição literal recuperada da conversa com o Claude Code.
- **Prompt 1:**

> ETAPA 0.6-ALPHA: IDENTIDADE DAS CLASSES, COMBATE AVANÇADO E PROGRESSÃO DE BUILDS
> Quero iniciar a próxima grande etapa de desenvolvimento de Crônicas de Eudora.
> A versão 0.5-alpha introduziu a estrutura de 12 classes, 36 subclasses, 60 armas, 14 comportamentos, 33 passivas, 12 elementos, reações, baús, relíquias, equipamento persistente, cinco biomas e sistemas de progressão.
> Agora quero transformar essa estrutura em uma experiência de jogo muito mais profunda, variada e integrada.
> Não quero uma nova rodada de planejamento ou apenas uma auditoria. Quero desenvolvimento e implementação efetivos, aproveitando ao máximo sua capacidade e o que já existe no projeto.
> 1. Identidade real das classes e subclasses
> Audite as 12 classes e suas 36 subclasses.
> Cada classe precisa ter identidade mecânica reconhecível, com características próprias de combate, defesa, progressão e sinergias.
> As subclasses precisam representar especializações reais, não apenas alterações pequenas de atributos.
> Aprofunde:
>
> * Habilidades e efeitos característicos de cada classe.
> * Especializações das subclasses.
> * Sinergias entre classe, subclasse, armas e elementos.
> * Efeitos passivos e comportamentos de combate próprios.
> * Evolução das habilidades durante a partida.
> * Interação com relíquias e equipamentos.
>
> Aproveite os 14 comportamentos de armas existentes e crie novos comportamentos reutilizáveis somente quando necessário.
> Não transforme cada habilidade em um script isolado e duplicado.
> 2. Combate e habilidades
> Amplie as possibilidades ofensivas e defensivas.
> Considere:
>
> * Invocações e companheiros temporários.
> * Ataques em área, correntes, explosões e projéteis especiais.
> * Barreiras, escudos, cura e proteção.
> * Armadilhas, torres e zonas persistentes.
> * Transformações e efeitos temporários.
> * Reações elementais e combinações de estados.
> * Habilidades que interajam com a movimentação e a esquiva.
>
> Respeite a filosofia mobile-first: joystick flutuante, controle com um dedo e ausência de excesso de botões fixos na tela.
> Habilidades podem ser automáticas, contextuais ou ativadas por gestos simples. Não comprometa a jogabilidade mobile para atender ao computador.
> 3. Recompensas e inimigos de elite
> Evolua o sistema de recompensas.
>
> * Implemente uma recompensa relevante para inimigos de elite.
> * Integre as recompensas com baús, relíquias, equipamentos e progressão da partida.
> * Crie diferenciação de recompensas conforme dificuldade e risco.
> * Evite excesso de baús e inflação de poder.
> * Faça com que enfrentar elites tenha valor real para o jogador.
>
> As recompensas precisam oferecer escolhas interessantes, e não apenas entregar números maiores.
> 4. Builds, sinergias e equipamentos
> Aprofunde a construção de builds.
> Quero combinações significativas entre:
>
> * Classes e subclasses.
> * Armas e evoluções.
> * Elementos e reações.
> * Passivas e habilidades.
> * Relíquias.
> * Equipamentos, afixos e conjuntos.
>
> Investigue novas possibilidades de sinergia e implemente as que forem viáveis na arquitetura atual.
> Uma build precisa ter identidade e consequências perceptíveis no combate.
> 5. Balanceamento baseado em dados
> Esta é uma prioridade obrigatória.
> O sistema atual não possui uma simulação de balanceamento completa para as 12 classes.
> Implemente um modo específico em `balance_simulation.gd` que permita analisar classes e subclasses em diferentes biomas.
> Registre, no mínimo:
>
> * Sobrevivência e tempo até a morte.
> * Nível alcançado.
> * Experiência coletada.
> * Inimigos derrotados.
> * Dano causado por arma e habilidade.
> * Eficiência das invocações.
> * Reações elementais realizadas.
> * Recompensas coletadas.
> * Resultado da partida.
>
> Use múltiplas sementes e cenários representativos.
> Identifique classes muito fortes, classes inviáveis e subclasses que não apresentam impacto suficiente.
> Ajuste os números de forma fundamentada.
> Preserve rigorosamente o equilíbrio da partida sem classe. Ela precisa continuar equivalente à versão original publicada, incluindo a arena original da Planície e a ausência de baús.
> Não use os resultados do piloto automático como prova de diversão ou equilíbrio humano. Eles são instrumentos de comparação técnica.
> 6. Interface e apresentação
> Melhore a apresentação das informações para que o jogador compreenda:
>
> * A identidade da classe e da subclasse.
> * O que cada habilidade faz.
> * Quais sinergias estão ativas.
> * Como as armas e os elementos interagem.
> * O que mudou após cada escolha.
> * Por que determinada recompensa é relevante.
>
> Melhore efeitos visuais e feedback de combate, substituindo gradualmente representações geométricas provisórias quando houver uma solução viável dentro do projeto.
> Mantenha a tela de combate limpa e legível.
> 7. Arquitetura e desempenho
> Antes de acrescentar sistemas, verifique a arquitetura existente.
> Restrições:
>
> * Continuar em Godot 4.7.2.
> * Manter a cena 3D com câmera ortográfica de aparência isométrica.
> * Não converter o projeto para 2D.
> * Não ultrapassar os limites de manutenção do `EnemyManager`.
> * Reutilizar sistemas existentes.
> * Não duplicar código desnecessariamente.
> * Preservar compatibilidade e migração dos saves.
> * Não apagar ou reinicializar dados de jogadores.
>
> 8. Testes e validação
> Crie testes para todas as mecânicas novas.
> Mantenha:
>
> * Testes das 12 classes.
> * Testes das 36 subclasses.
> * Testes das combinações de biomas.
> * Testes de armas, habilidades, estados e reações.
> * Testes de baús e recompensas.
> * Simulações de equilíbrio.
> * Smoke tests completos.
> * Testes de navegador no computador e nos dois perfis mobile emulados.
>
> Controle o custo de GitHub Actions: utilize o workflow existente, evite execuções redundantes e não crie novos workflows dispendiosos.
> Não exija testes físicos em celulares nesta etapa. Essa validação continua adiada.
> 9. Documentação obrigatória
> Atualize tudo o que for necessário:
>
> * Documento Mestre de Sistemas.
> * Catálogos e arquivos de dados.
> * Decisões técnicas.
> * Relatório completo da versão 0.6-alpha.
> * Changelog.
> * Wiki pública e suas páginas.
> * Histórico de prompts.
> * Documentação de continuidade para outras IAs.
>
> A Wiki precisa representar o jogo efetivamente publicado.
> Preserve a classificação de design: implementação, testes e publicação não significam aprovação automática das mecânicas. Novas propostas permanecem `PROPOSTO_NAO_APROVADO` até decisão do proprietário.
> 10. Execução
> Não pare depois de apresentar um plano.
> Faça a auditoria necessária e avance diretamente para implementação, integrando o máximo de escopo viável em uma única entrega coerente.
> Trabalhe em uma branch própria, nunca diretamente na `main`.
> Não faça merge. O proprietário controla a aprovação.
> Não contrate serviços, APIs ou dependências pagas. Aproveite as ferramentas já disponíveis.
> Ao final, entregue:
>
> 1. Pull Request único e completo.
> 2. Prévia jogável e Wiki da prévia.
> 3. Relatório das funcionalidades implementadas.
> 4. Resultados dos testes.
> 5. Problemas conhecidos e limitações.
> 6. Lista do que ficou pendente e justificativa técnica.
>
> Objetivo final: fazer Crônicas de Eudora deixar de ser apenas um jogo com muitas opções de conteúdo e se tornar um ARPG de hordas com classes distintas, builds profundas, combate expressivo e progressão realmente interessante.

- **Mensagem anterior na mesma conversa:** "Para de me responder em inglês. Eu quero respostas em português do brasil."
- **Resultado:** relatório em `docs/versoes/0.6-alpha/RELATORIO.md`.
