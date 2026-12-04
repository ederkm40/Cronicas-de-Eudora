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
| 0.7-alpha — Vertical slice e HUD mobile | HUD responsivo, acessibilidade, Mago, Brejo Sombrio | Transcrição literal recuperada |
| 0.8-alpha — Seleção corrigida, menu no celular e regiões | Expansão sistêmica, correção da seleção, telas mobile | Transcrição literal recuperada |
| 0.9-alpha — A Arte dos Mortos | Necromancia, pesquisa das referências, Necrópole, Rei sem túmulo | Transcrição literal recuperada |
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

## 0.7-alpha — Vertical slice e HUD mobile responsivo

- **Data:** 04/12/2026
- **PR:** #23 (integrado e publicado).
- **Situação do texto:** transcrição literal recuperada da conversa com o Claude Code. Registrada na 0.9-alpha, porque não havia sido arquivada antes.
- **Prompt:**

> CRÔNICAS DE EUDORA | PRÓXIMA ETAPA: VERTICAL SLICE + HUD MOBILE RESPONSIVO
>
> Você está trabalhando no repositório:
>
> https://github.com/ederkm40/Cronicas-de-Eudora
>
> Sua tarefa é desenvolver a próxima etapa substancial de Crônicas de Eudora, aproveitando a infraestrutura, os sistemas e o conteúdo já implementados.
>
> Não faça uma entrega superficial. Não se limite a corrigir espaçamentos ou diminuir fontes. Quero uma evolução integrada do jogo, com uma experiência mobile realmente funcional.
>
> A versão 0.6-alpha já foi integrada à "main". A validação pós-merge do workflow #101 terminou com sucesso. Consulte o estado atual do repositório antes de começar.
>
> ---
>
> 1. LEITURA OBRIGATÓRIA ANTES DE DESENVOLVER
>
> Leia integralmente os arquivos:
>
> 1. "AGENTS.md"
> 2. "CLAUDE.md"
> 3. "docs/IA/ESTADO_ATUAL.md"
> 4. "docs/IA/CONTINUIDADE.md"
> 5. "docs/IA/MAPA_DO_PROJETO.md"
> 6. "docs/TECNICO.md"
> 7. "docs/ROADMAP.md"
> 8. "docs/design/DOCUMENTO_MESTRE_SISTEMAS.md"
> 9. Catálogos relevantes em "docs/design/catalogos/"
> 10. Relatórios das versões 0.5-alpha e 0.6-alpha.
>
> Verifique também:
>
> - Estado real da branch "main".
> - Últimos commits e Pull Requests.
> - Testes existentes.
> - Arquitetura atual do HUD.
> - Implementação das configurações mobile.
> - Sistema de classes, subclasses, recursos e habilidades.
> - Sistema de armas, passivas, relíquias, equipamentos, baús e progressão.
> - Sistema de save e migrações.
> - Workflow de testes, exportação e publicação.
>
> O código é a fonte de verdade. Não presuma que a documentação antiga descreve corretamente o funcionamento atual.
>
> Não recrie sistemas existentes. Evolua os que já estão implementados.
>
> 2. OBJETIVO DA ETAPA
>
> Desenvolver uma vertical slice mais completa de Crônicas de Eudora, avançando na direção da fase 2 do roadmap:
>
> - Uma experiência de jogo mais completa e integrada.
> - Uma classe com identidade mecânica bem desenvolvida.
> - Progressão e recompensas com impacto real nas partidas.
> - Maior profundidade nas builds.
> - Melhor integração entre combate, habilidades, equipamentos e recompensas.
> - Interface mobile profissional, adaptável e legível.
> - Preservação do suporte a computador.
> - Testes automatizados e prévia jogável.
>
> O HUD responsivo é parte obrigatória desta etapa e deve ser desenvolvido em conjunto com as demais funcionalidades.
>
> Não transforme a etapa em um projeto de reformulação visual isolado.
>
> 3. HUD RESPONSIVO E EXPERIÊNCIA MOBILE
>
> A imagem de referência apresentada pelo proprietário mostra uma partida real em smartphone Android, em orientação retrato.
>
> Problemas identificados:
>
> - Linha de poderes ultrapassando a borda direita.
> - Informações do topo ocupando espaço excessivo.
> - Barras de vida e experiência sem uma distribuição adequada.
> - Informações inferiores parcialmente cortadas.
> - FPS e quantidade de inimigos disputando espaço com outros textos.
> - Interface sem adaptação suficiente à largura útil da tela.
>
> Corrija a arquitetura e a apresentação do HUD.
>
> 3.1. Layout por orientação e resolução
>
> Implemente layouts responsivos para:
>
> - Smartphone em retrato.
> - Smartphone em paisagem.
> - Tablet.
> - Desktop.
>
> Utilize dimensões disponíveis, proporção da tela, área segura e escala da interface.
>
> Não use apenas uma resolução fixa com redimensionamento proporcional.
>
> O layout deve se reorganizar conforme o espaço disponível.
>
> Considere as barras do navegador, recortes, áreas de sistema e navegação do Android. Verifique o comportamento real do canvas e da área de jogo no navegador.
>
> 3.2. Organização do topo
>
> Reorganize as informações:
>
> - Nível do personagem.
> - Vida.
> - Experiência.
> - Tempo de partida.
> - Abates.
> - Barra de vida do chefe.
> - Evento ativo.
> - Progresso de eventos.
> - Recursos e informações de classe.
>
> Não coloque todos esses elementos em uma única linha.
>
> Use agrupamentos hierárquicos, priorizando as informações essenciais durante o combate.
>
> A barra de vida do chefe deve ter destaque quando o chefe estiver ativo, sem causar sobreposição com o restante do HUD.
>
> 3.3. Arsenal, poderes e melhorias
>
> A linha atual de armas e poderes não pode ultrapassar os limites da tela.
>
> Implemente uma apresentação compacta e inteligente:
>
> - Ícones ou miniaturas dos poderes.
> - Indicadores de nível.
> - Identificação visual de evoluções.
> - Indicação de habilidades e recursos da classe.
> - Consulta a informações adicionais quando necessário.
>
> Quando houver muitos elementos, use uma solução que permita consultar todos sem ocupar permanentemente toda a largura da tela.
>
> Não esconda informações importantes sem oferecer uma maneira clara de acessá-las.
>
> Evite texto corrido e listas horizontais que dependam de rolagem contínua.
>
> 3.4. Rodapé e informações técnicas
>
> Organize:
>
> - FPS.
> - Quantidade de inimigos.
> - Avisos e mensagens de combate.
> - Indicadores de eventos.
> - Informações contextuais.
>
> Informações técnicas, como FPS e contagem de entidades, podem ser recolhidas em uma opção de depuração.
>
> Não deixe mensagens ultrapassarem os limites da tela.
>
> 3.5. Espaço de combate
>
> O campo de batalha deve continuar sendo o elemento visual dominante.
>
> Não reduza personagens, inimigos, obstáculos, projéteis ou cenário para compensar problemas do HUD.
>
> Não altere a câmera ou a escala do mundo sem demonstrar que isso é realmente necessário.
>
> Preserve:
>
> - Visibilidade do personagem.
> - Leitura dos ataques inimigos.
> - Indicadores de perigo.
> - Anéis e áreas de habilidades.
> - Coleta de itens.
> - Visibilidade dos chefes.
>
> O HUD não deve esconder os perigos que o jogador precisa perceber.
>
> 3.6. Pausa, level-up e resultados
>
> Revise também as outras telas utilizadas durante uma partida:
>
> - Menu de pausa.
> - Configurações.
> - Escolhas de level-up.
> - Baús e recompensas.
> - Resumo da build.
> - Tela de vitória.
> - Tela de derrota.
> - Resultados da partida.
>
> Todas precisam funcionar corretamente em telas estreitas.
>
> Os cartões de escolhas devem ser confortáveis para interação por toque, sem textos cortados e sem botões pequenos demais.
>
> Preserve o controle de um dedo já aprovado:
>
> - Joystick flutuante.
> - Ataques automáticos.
> - Esquiva por duplo toque no joystick.
> - Nenhum botão adicional de ataque ou esquiva.
>
> Preserve as configurações de destro/canhoto e personalização do joystick.
>
> 4. VERTICAL SLICE: EVOLUÇÃO INTEGRADA DO JOGO
>
> A próxima entrega deve aproximar o jogo de uma experiência completa, sem abandonar os sistemas existentes.
>
> Utilize a estrutura já criada para classes, subclasses, habilidades, recursos, armas, passivas, relíquias, equipamentos e sinergias.
>
> 4.1. Classe de referência
>
> Escolha uma classe já existente no catálogo e no código para servir como referência da vertical slice.
>
> Não invente uma classe nova sem necessidade.
>
> Desenvolva uma experiência completa com:
>
> - Recurso próprio.
> - Habilidade de classe.
> - Especializações de subclasses.
> - Interação com armas.
> - Interação com passivas.
> - Sinergias.
> - Evoluções.
> - Equipamentos.
> - Relíquias.
> - Recompensas.
> - Progressão durante a partida.
>
> A classe deve apresentar diferenças perceptíveis entre suas especializações.
>
> Não basta alterar números ou cores. As especializações precisam mudar a forma de jogar.
>
> 4.2. Builds e combinações
>
> Aproveite os sistemas existentes para ampliar a profundidade das builds.
>
> Trabalhe as relações entre:
>
> - Classe.
> - Subclasse.
> - Armas.
> - Evoluções.
> - Elementos.
> - Estados.
> - Reações.
> - Passivas.
> - Relíquias.
> - Essências de elite.
> - Equipamentos.
>
> Procure combinações que criem estilos de jogo diferentes.
>
> Implemente novas sinergias somente quando houver regras claras, efeitos funcionais e testes.
>
> Não crie dezenas de combinações apenas para aumentar números no catálogo.
>
> 4.3. Baús, recompensas e saque
>
> Aprimore a integração dos baús já existentes.
>
> Avalie:
>
> - Identidade visual por raridade.
> - Apresentação das opções.
> - Clareza dos efeitos.
> - Relação entre risco e recompensa.
> - Interação com classe e subclasse.
> - Interação com equipamentos e relíquias.
> - Recompensas de elites e chefes.
>
> O jogador precisa entender o que está recebendo e como aquilo afeta sua build.
>
> As recompensas não podem interromper indevidamente a sequência de level-up, pausa ou combate.
>
> 4.4. Progressão entre partidas
>
> A progressão permanente é um dos pilares de longo prazo do projeto.
>
> Aprimore a integração entre:
>
> - Ecos.
> - Recursos permanentes.
> - Desbloqueios.
> - Melhorias permanentes.
> - Personagens e classes.
> - Equipamentos.
> - Estatísticas.
> - Recompensas de vitória e derrota.
>
> Não remova nem substitua a progressão permanente já existente.
>
> Não transforme o sistema em uma sequência de melhorias exclusivamente numéricas.
>
> Procure criar objetivos de longo prazo e escolhas significativas, sem tornar a evolução dependente de grind excessivo.
>
> Preserve a compatibilidade dos saves existentes.
>
> 5. MUNDO E EXPERIÊNCIA DE JOGO
>
> Avance na direção da vertical slice prevista no roadmap.
>
> Avalie a integração de:
>
> - Uma região ou estágio de referência.
> - Identidade visual própria.
> - Obstáculos e perigos.
> - Eventos de combate.
> - Inimigos coerentes com a região.
> - Um encontro de chefe com padrões legíveis.
> - Recompensas específicas.
> - Elementos de ambientação e áudio.
>
> Não crie uma região que seja apenas uma mudança de cor no chão.
>
> A região deve oferecer identidade, desafios e decisões de combate.
>
> Aproveite os sistemas existentes sempre que possível.
>
> Não copie nomes, personagens, mapas, imagens ou conteúdo de outras franquias.
>
> Se arte final exigir recursos que não existem, implemente uma solução original e coerente com o estilo atual, sem introduzir dependências pagas.
>
> 6. ACESSIBILIDADE E QUALIDADE DE VIDA
>
> Aproveite a revisão do HUD para introduzir melhorias úteis:
>
> - Opção de escala da interface.
> - Legibilidade de textos.
> - Contraste suficiente.
> - Redução de efeitos visuais.
> - Opção de reduzir tremor.
> - Informações que não dependam apenas de cores.
> - Tamanho adequado dos controles.
> - Feedback claro para interações.
> - Mensagens que não desapareçam antes de poderem ser lidas.
>
> As opções precisam funcionar e ser salvas corretamente.
>
> Não adicione configurações decorativas sem efeito real.
>
> 7. DESEMPENHO E ARQUITETURA
>
> O jogo precisa continuar adequado a smartphones.
>
> Respeite obrigatoriamente:
>
> - Godot 4.7.2.
> - GDScript.
> - Compatibility Renderer.
> - Exportação Web sem threads.
> - GitHub Pages.
> - Arrays e MultiMesh para entidades repetidas.
> - Limites e arquitetura existentes de inimigos, projéteis e efeitos.
> - Sistemas pausáveis.
> - Save versionado com migrações.
>
> Não crie um nó individual para cada inimigo, orbe, projétil ou efeito repetido.
>
> Não introduza dependências externas no jogo publicado.
>
> Não use CDN, serviços externos, APIs pagas ou ferramentas que possam gerar cobrança.
>
> Não altere a infraestrutura de publicação sem necessidade.
>
> Não reescreva sistemas inteiros quando uma evolução localizada for suficiente.
>
> 8. TESTES OBRIGATÓRIOS
>
> A entrega não pode ser considerada pronta apenas porque o jogo abre.
>
> Amplie os testes automatizados para verificar os novos comportamentos.
>
> 8.1. Testes do HUD
>
> Crie ou amplie testes para:
>
> - Resolução 320 × 568.
> - Resolução 360 × 640.
> - Resolução 390 × 844.
> - Resolução 412 × 915.
> - Resolução 720 × 1280.
> - Resolução 915 × 412.
> - Resolução 1366 × 768.
>
> Verifique:
>
> - Ausência de elementos fora da tela.
> - Ausência de sobreposição indevida.
> - Legibilidade.
> - Barras corretamente dimensionadas.
> - Informações de poderes acessíveis.
> - HUD durante combate intenso.
> - HUD com chefe ativo.
> - HUD com grande quantidade de poderes.
> - HUD durante level-up e pausa.
> - HUD em resultados e derrota.
>
> Não valide apenas a tela inicial. Teste durante uma partida real ou em uma cena de teste representativa.
>
> 8.2. Testes de navegador
>
> Use Playwright e os recursos já disponíveis no projeto.
>
> Valide:
>
> - Desktop.
> - Smartphone em retrato.
> - Smartphone em paisagem.
> - Diferentes proporções.
> - Interação por toque emulado.
> - Joystick.
> - Esquiva.
> - Pausa.
> - Level-up.
> - Baús.
> - Resultados.
> - Ausência de erros de JavaScript e carregamento.
>
> Teste tanto a build QA quanto a build de produção.
>
> A build de produção não pode conter a ponte de testes.
>
> 8.3. Testes de jogo
>
> Execute:
>
> - "gdlint".
> - "gdformat --check".
> - Importação do projeto.
> - Suítes automatizadas.
> - Smoke test.
> - Smoke test de expansão.
> - Simulação prolongada de 300 segundos.
> - Testes de equilíbrio relevantes.
> - Testes de save e migração.
> - Testes de geração da Wiki.
> - Testes de montagem do site.
>
> Registre os comandos e os resultados reais.
>
> Não declare sucesso quando um teste não foi executado.
>
> 8.4. Desempenho
>
> Verifique o comportamento com hordas grandes, efeitos, projéteis, orbes e habilidades simultâneas.
>
> Compare com a versão anterior.
>
> Registre:
>
> - Quantidade de entidades.
> - Tempo de processamento.
> - FPS quando disponível.
> - Consumo de recursos quando mensurável.
> - Gargalos encontrados.
> - Melhorias realizadas.
>
> Não invente medições de celular físico.
>
> A emulação de navegador não substitui testes em aparelho real. O proprietário fará essa validação posteriormente.
>
> 9. DOCUMENTAÇÃO E WIKI
>
> Atualize a documentação técnica de acordo com o que realmente foi implementado.
>
> Atualize:
>
> - "docs/TECNICO.md".
> - "docs/IA/ESTADO_ATUAL.md".
> - "docs/IA/CONTINUIDADE.md".
> - "docs/IA/MAPA_DO_PROJETO.md".
> - "docs/IA/ENTREGA_PARA_CHATGPT.md".
> - "docs/ROADMAP.md", se a etapa tiver sido efetivamente concluída.
> - "docs/design/DOCUMENTO_MESTRE_SISTEMAS.md".
> - Catálogos afetados.
> - Relatório técnico da nova versão.
> - Decisões técnicas, se necessárias.
> - Changelog técnico correspondente.
>
> Registre os estados de design, implementação e validação separadamente.
>
> Não marque mecânicas como aprovadas pelo proprietário sem autorização.
>
> Não marque como validadas funcionalidades que passaram apenas por testes automatizados.
>
> Respeite a divisão de responsabilidades definida no "AGENTS.md".
>
> Não reescreva os artigos editoriais da Wiki ("wiki-src/**/*.md") nem o changelog editorial que são responsabilidade do ChatGPT.
>
> Entregue as informações técnicas em "docs/IA/ENTREGA_PARA_CHATGPT.md" para atualização editorial posterior.
>
> Preserve os marcadores e estruturas exigidos pelos geradores da Wiki, inclusive "{{artigos}}" quando aplicável.
>
> 10. VERSIONAMENTO E ENTREGA
>
> Crie uma nova versão alpha coerente com o estado atual do projeto. Sugestão: 0.7-alpha, desde que o histórico e os arquivos de versão confirmem essa sequência.
>
> Crie uma branch a partir da "main".
>
> Nome sugerido:
>
> "etapa-0-7-vertical-slice-mobile"
>
> Desenvolva a etapa nessa branch.
>
> Não faça commits diretamente na "main".
>
> Não faça merge.
>
> Ao concluir:
>
> 1. Execute todos os testes.
> 2. Corrija falhas.
> 3. Exporte a build Web QA.
> 4. Exporte a build Web de produção.
> 5. Verifique ambas.
> 6. Gere a Wiki candidata conforme a infraestrutura existente.
> 7. Abra um Pull Request para "main".
> 8. Aguarde o CI.
> 9. Verifique a prévia jogável e a Wiki candidata.
> 10. Registre os links no relatório e no PR.
>
> O proprietário precisa receber um Pull Request pronto para revisão e uma prévia funcional.
>
> Não declare a etapa publicada antes do merge e da publicação oficial.
>
> 11. CUSTO E INFRAESTRUTURA
>
> Não adicione serviços pagos.
>
> Não use:
>
> - BrowserStack.
> - LambdaTest.
> - Codespaces.
> - Runners pagos.
> - APIs pagas.
> - Hospedagem externa.
> - Bancos externos.
> - Serviços de telemetria.
> - Novos serviços que exijam cadastro ou cobrança.
>
> Utilize a infraestrutura gratuita que já existe.
>
> Evite executar workflows redundantes. Aproveite os testes e a estrutura atuais.
>
> 12. AUTONOMIA E EXECUÇÃO
>
> Não pare depois de apresentar um plano.
>
> Faça primeiro a leitura e a análise técnica, depois implemente a etapa.
>
> Você tem autonomia para tomar decisões técnicas dentro do escopo autorizado.
>
> Se encontrar uma proposta do Documento Mestre que ainda não foi aprovada, não a trate automaticamente como requisito autorizado. Utilize os sistemas já aprovados e implementados, e registre novas propostas separadamente.
>
> Não interrompa o trabalho por detalhes que possam ser resolvidos tecnicamente.
>
> Se uma funcionalidade não puder ser implementada com segurança, registre o motivo e avance nas demais.
>
> Não reduza o escopo silenciosamente.
>
> Se precisar dividir a execução em subetapas internas, faça isso dentro da mesma entrega integrada, sem deixar o HUD responsivo para depois.
>
> 13. RESPOSTA FINAL OBRIGATÓRIA
>
> Ao terminar, apresente:
>
> 1. Número e link do Pull Request.
> 2. Resumo das funcionalidades implementadas.
> 3. Mudanças realizadas no HUD mobile.
> 4. Resoluções testadas.
> 5. Resultado de cada conjunto de testes.
> 6. Resultado da simulação prolongada.
> 7. Resultado dos testes de desempenho.
> 8. Link da prévia jogável.
> 9. Link da Wiki candidata.
> 10. Arquivos de documentação atualizados.
> 11. Limitações conhecidas.
> 12. Pendências que realmente dependem do proprietário.
>
> Não diga que concluiu algo que não foi executado.
>
> OBJETIVO FINAL: entregar uma evolução perceptível de Crônicas de Eudora, com uma experiência mobile muito melhor, sistemas de jogo mais integrados e uma vertical slice que aproxime o projeto de um RPG de ação completo. Não quero apenas uma interface que caiba na tela. Quero um jogo melhor.

- **Resultado:** relatório em `docs/versoes/0.7-alpha/RELATORIO.md`.

## 0.8-alpha — Seleção corrigida, menu no celular e regiões

- **Data:** 04/12/2026
- **PR:** #28 (integrado no commit `a427fdd` e publicado).
- **Situação do texto:** transcrição literal recuperada da conversa com o Claude Code. Registrada na 0.9-alpha, porque não havia sido arquivada antes.
- **Prompt:**

> CRÔNICAS DE EUDORA | PRÓXIMA ETAPA DE DESENVOLVIMENTO
>
> Versão-alvo: 0.8-alpha
>
> Expansão sistêmica, combate, personagens, arsenal, progressão, recompensas e experiência mobile
>
> Você está trabalhando no repositório oficial ederkm40/Cronicas-de-Eudora.
>
> A versão 0.7-alpha já foi integrada à "main" e publicada. Sua missão agora é desenvolver uma nova etapa de expansão do jogo, aproveitando o máximo possível dos recursos disponíveis no projeto, sem comprometer a estabilidade, a arquitetura ou o conteúdo existente.
>
> Não quero uma atualização tímida. Quero uma expansão substancial, integrada e efetivamente jogável.
>
> Não se limite a corrigir os problemas apontados. Faça uma auditoria do projeto, identifique oportunidades de melhoria e implemente o máximo de melhorias coerentes que puder nesta etapa.
>
> ---
>
> 1. REGRAS INEGOCIÁVEIS
>
> 1. Antes de implementar, audite a "main", a arquitetura atual, os sistemas existentes, os dados, as cenas, os scripts, os testes, os saves e a Wiki.
> 2. Não recrie sistemas que já funcionam. Amplie e integre os existentes.
> 3. Não remova funcionalidades, conteúdos, personagens, classes, subclasses, armas, itens, biomas ou progressões já implementados.
> 4. Não faça alterações destrutivas nos saves. Crie migrações retrocompatíveis quando necessário.
> 5. Não substitua sistemas funcionais por protótipos simplificados.
> 6. Não entregue botões sem funcionamento, opções decorativas, recompensas falsas ou funcionalidades apenas visuais.
> 7. Não use dados fictícios para simular funcionalidades implementadas.
> 8. Não adicione serviços pagos, APIs pagas ou dependências que gerem custos sem autorização.
> 9. Preserve a compatibilidade Web, Android, iOS e desktop dentro das capacidades atuais do projeto.
> 10. Preserve o Godot 4.7.2, GDScript e o renderizador Compatibility. O jogo continua sendo 3D com câmera ortográfica e aparência isométrica.
> 11. Preserve os controles atuais: joystick flutuante, ataques automáticos, esquiva por duplo toque direcional e suporte a teclado.
> 12. Não faça commits diretamente na "main".
> 13. Trabalhe em uma branch própria e entregue tudo por Pull Request.
> 14. Não faça merge, não publique e não integre automaticamente.
> 15. Não declare testes aprovados sem executá-los.
> 16. Não considere uma funcionalidade implementada apenas porque existe documentação, uma definição JSON ou uma tela.
> 17. Preserve os status de desenvolvimento. Mecânicas novas ainda não aprovadas pelo responsável pelo projeto devem permanecer identificadas como "PROPOSTO_NAO_APROVADO", quando aplicável.
>
> Prioridade: entregar sistemas reais, integrados, testados e jogáveis. Não gastar a maior parte do esforço apenas criando documentação ou reorganizando arquivos.
>
> ---
>
> 2. CORREÇÕES OBRIGATÓRIAS DA INTERFACE
>
> Existem dois defeitos concretos na tela de seleção que precisam ser resolvidos.
>
> 2.1. Seleção de personagens
>
> Na tela de personagens, quando seleciono outra classe, o destaque visual muda corretamente, mas o painel superior continua exibindo os dados do Personagem padrão.
>
> Exemplo observado:
>
> - O Mago aparece selecionado na lista.
> - O painel superior continua mostrando Personagem padrão.
> - Os atributos exibidos continuam sendo os do personagem padrão.
>
> Isso precisa ser corrigido na origem.
>
> Requisitos:
>
> - O painel de resumo deve refletir imediatamente o personagem realmente selecionado.
> - Atualizar nome, classe, descrição, vida, velocidade, arma inicial, habilidade, especialização, atributos e demais informações disponíveis.
> - Exibir corretamente a identidade e as características da classe escolhida.
> - Se o personagem selecionado estiver bloqueado, apresentar informações corretas sobre desbloqueio e custo em Ecos.
> - Diferenciar visualmente personagem selecionado, desbloqueado e bloqueado.
> - Atualizar a seleção corretamente quando o usuário voltar à tela, navegar entre menus ou alterar sua escolha.
> - Garantir que a classe escolhida seja a classe realmente utilizada ao iniciar a partida.
>
> Investigue também o valor aparentemente incorreto de "Vida: 0" e "Velocidade: 0,0 m/s" exibido no Personagem padrão. Determine se são valores intencionais ou um defeito de carregamento dos atributos. Corrija o problema sem inventar atributos.
>
> 2.2. Seleção de missões
>
> Na tela de missões ocorre o mesmo problema.
>
> Exemplo observado:
>
> - A missão Exterminador de elites está selecionada.
> - O painel superior continua mostrando Partida padrão.
>
> Requisitos:
>
> - O resumo superior deve acompanhar imediatamente a missão selecionada.
> - Atualizar nome, descrição, objetivo, condições, recompensas, progresso e demais informações disponíveis.
> - Mostrar claramente os requisitos e as condições de conclusão.
> - Diferenciar missão selecionada, disponível, concluída e bloqueada.
> - Garantir que a missão selecionada seja a missão efetivamente iniciada.
> - Preservar a seleção ao navegar entre menus, quando apropriado.
> - Atualizar corretamente o painel após desbloqueios, conclusão e retorno ao menu.
>
> 2.3. Corrigir a arquitetura do problema
>
> Não resolva os dois defeitos com remendos individuais de interface.
>
> Investigue a origem do estado utilizado pelas telas.
>
> Implemente ou aperfeiçoe uma fonte de estado consistente para seleção de personagens e missões.
>
> A interface deve consumir os dados do item selecionado, e não continuar consultando os dados padrão.
>
> Verifique:
>
> - Eventos de seleção.
> - Atualização de estado.
> - Referências a objetos e identificadores.
> - Dados carregados dos catálogos.
> - Sincronização entre menu, seleção e início da partida.
> - Atualização dos painéis de resumo.
> - Comportamento após retornar de outras telas.
> - Carregamento e persistência das escolhas.
>
> Crie testes automatizados que reproduzam exatamente os dois defeitos e comprovem que foram resolvidos.
>
> ---
>
> 3. REVISÃO COMPLETA DA EXPERIÊNCIA MOBILE
>
> A interface precisa funcionar corretamente em smartphones, não apenas caber parcialmente na tela.
>
> O projeto já possui melhorias responsivas da versão anterior. Não descarte o que funciona. Faça uma auditoria abrangente de todas as telas.
>
> Priorize:
>
> - 320 × 568
> - 360 × 640
> - 390 × 844
> - 412 × 915
> - 720 × 1280
> - 915 × 412
> - 1366 × 768
>
> Verifique retrato, paisagem, tablets e desktop.
>
> Telas obrigatórias para auditoria
>
> - Menu principal.
> - Seleção de personagens.
> - Seleção de missões.
> - Seleção de biomas e dificuldades.
> - Hangar ou telas de preparação, quando existentes.
> - Inventário.
> - Equipamentos.
> - Arsenal.
> - Coleções.
> - Baús e recompensas.
> - Level-up.
> - Pausa.
> - Configurações.
> - HUD durante a partida.
> - Painéis de chefes e eventos.
> - Resultados da partida.
> - Progressão permanente.
>
> Melhorias desejadas
>
> - Eliminar informações cortadas ou fora da área visível.
> - Evitar que botões importantes fiquem escondidos.
> - Melhorar espaçamento, tipografia e hierarquia visual.
> - Evitar textos excessivamente longos que empurrem informações essenciais.
> - Tornar listas extensas mais fáceis de navegar.
> - Usar rolagem adequada em painéis.
> - Respeitar áreas seguras do dispositivo.
> - Evitar sobreposição entre controles e informações.
> - Manter informações essenciais acessíveis durante a partida.
> - Melhorar o aproveitamento do espaço vertical.
> - Garantir que modais e painéis possam ser fechados e acessados facilmente.
> - Não reduzir tudo indiscriminadamente para fazer caber na tela.
>
> A interface deve parecer planejada para smartphones, e não uma versão desktop espremida.
>
> ---
>
> 4. EXPANSÃO DOS PERSONAGENS, CLASSES E SUBCLASSES
>
> O jogo já possui um catálogo amplo, incluindo 12 classes e 36 subclasses. Não quero que você simplesmente aumente números no catálogo.
>
> Quero que audite a implementação real e aprofunde a identidade e a jogabilidade de cada classe.
>
> Para cada classe, verifique:
>
> - Identidade de combate.
> - Atributos iniciais.
> - Recurso próprio, quando aplicável.
> - Arma inicial.
> - Ataque básico.
> - Habilidades ativas e passivas.
> - Especializações.
> - Sinergias.
> - Evoluções.
> - Resistências e vulnerabilidades.
> - Interações elementais.
> - Progressão e maestria.
> - Equipamentos compatíveis.
> - Relíquias e itens relevantes.
>
> Subclasses
>
> As 36 subclasses precisam apresentar diferenças reais de gameplay.
>
> Cada uma deve ter, conforme sua proposta:
>
> - Identidade própria.
> - Especialização de combate.
> - Alterações ou aprimoramentos de habilidades.
> - Interações com armas.
> - Interações com elementos.
> - Sinergias específicas.
> - Progressão própria.
> - Efeitos visuais e sonoros identificáveis.
>
> Evite subclasses que sejam apenas a mesma classe com números diferentes.
>
> Personagens
>
> Aprofunde a estrutura dos personagens jogáveis, considerando:
>
> - Identidade visual.
> - Animações e movimentação.
> - Combate.
> - Relação com classe e subclasses.
> - Atributos.
> - Progressão.
> - Equipamentos.
> - Personalidade de gameplay.
> - Efeitos visuais e sonoros.
>
> Não invente biografias, histórias ou características narrativas definitivas sem aprovação. Estruture o sistema para receber esses conteúdos e preserve as definições já aprovadas.
>
> ---
>
> 5. EXPANSÃO DO ARSENAL E SISTEMA DE COMBATE
>
> Quero ampliar substancialmente a variedade de ataques e estratégias.
>
> Faça uma auditoria das armas existentes e identifique lacunas de variedade.
>
> Explore categorias como:
>
> - Espadas e lâminas.
> - Machados.
> - Lanças.
> - Adagas.
> - Arcos.
> - Bestas.
> - Cajados.
> - Grimórios.
> - Varinhas.
> - Armas de fogo ou arcanotécnicas, caso sejam coerentes com o universo.
> - Armas mágicas.
> - Armas de invocação.
> - Armas de controle de área.
> - Armas defensivas e híbridas.
>
> Não se limite a essas categorias. Aproveite o potencial do universo de Eudora.
>
> Cada arma precisa ter identidade funcional
>
> Considere:
>
> - Padrão de ataque.
> - Alcance.
> - Velocidade.
> - Dano.
> - Área de efeito.
> - Perfuração.
> - Projéteis.
> - Recarga.
> - Efeitos secundários.
> - Evoluções.
> - Sinergias.
> - Interações elementais.
> - Melhorias possíveis.
> - Raridade.
> - Efeitos visuais e sonoros.
>
> As armas precisam produzir estilos de jogo distintos.
>
> Combinações e evoluções
>
> Amplie o sistema de combinações entre:
>
> - Armas.
> - Elementos.
> - Habilidades.
> - Relíquias.
> - Passivas.
> - Estados.
> - Reações elementais.
>
> Crie oportunidades para builds diferentes e combinações interessantes.
>
> Evite combinações que sejam apenas multiplicadores de dano sem identidade mecânica.
>
> Proteções e defesa
>
> Aprofunde as possibilidades defensivas:
>
> - Escudos.
> - Barreiras.
> - Armaduras.
> - Redução de dano.
> - Resistências elementais.
> - Absorção.
> - Cura.
> - Regeneração.
> - Evasão.
> - Contra-ataques.
> - Proteção temporária.
> - Invulnerabilidade condicionada.
> - Controle de inimigos.
> - Defesa por invocação.
>
> Esses sistemas devem estar conectados às classes, subclasses, equipamentos e elementos.
>
> ---
>
> 6. ELEMENTOS, ESTADOS E REAÇÕES
>
> O jogo já possui um sistema elemental amplo.
>
> Audite os elementos, estados e reações existentes antes de adicionar novos conteúdos.
>
> Aprofunde a integração entre os elementos:
>
> - Fogo.
> - Água.
> - Gelo.
> - Terra.
> - Vento.
> - Raio.
> - Luz.
> - Sombra.
> - Veneno.
> - Sangue.
> - Arcano.
> - Físico.
>
> Não trate cada elemento apenas como um tipo diferente de dano.
>
> Explore efeitos mecânicos como:
>
> - Queimadura.
> - Congelamento.
> - Lentidão.
> - Choque.
> - Atordoamento.
> - Envenenamento.
> - Sangramento.
> - Vulnerabilidade.
> - Marcas.
> - Corrupção.
> - Proteção elemental.
> - Reações em cadeia.
>
> As reações devem produzir consequências de gameplay perceptíveis.
>
> Exemplos de possibilidades para investigar e estruturar:
>
> - Água potencializando interações com raio.
> - Gelo controlando grupos de inimigos.
> - Fogo criando dano contínuo e áreas perigosas.
> - Terra oferecendo controle e proteção.
> - Vento modificando deslocamento e alcance.
> - Luz e sombra oferecendo interações distintas.
> - Veneno e sangue explorando dano progressivo e efeitos acumulativos.
> - Arcano alterando ou amplificando outras manifestações.
>
> Esses exemplos são direções de exploração, não autorização para ignorar o balanceamento ou o cânone.
>
> ---
>
> 7. BAÚS, LOOT E RECOMPENSAS DURANTE AS PARTIDAS
>
> Quero que os baús sejam uma parte importante da experiência.
>
> Audite os baús já implementados e amplie o sistema.
>
> Considere:
>
> - Baús comuns.
> - Baús raros.
> - Baús épicos.
> - Baús lendários.
> - Baús de chefes.
> - Baús de eventos.
> - Baús regionais.
> - Baús de risco e recompensa.
> - Baús secretos.
> - Recompensas condicionadas a desafios.
>
> Recompensas
>
> Os baús podem oferecer, conforme raridade e contexto:
>
> - Armas.
> - Evoluções de armas.
> - Habilidades.
> - Poderes.
> - Relíquias.
> - Equipamentos.
> - Melhorias defensivas.
> - Passivas.
> - Recursos.
> - Ecos.
> - Recompensas especiais de bioma.
>
> Quero escolhas interessantes, não apenas uma recompensa aleatória sem impacto.
>
> Explore:
>
> - Opções múltiplas de recompensa.
> - Escolhas com consequências.
> - Sinergias com a build atual.
> - Recompensas específicas de classe.
> - Recompensas específicas de elemento.
> - Itens raros e únicos.
> - Evoluções condicionadas.
> - Recompensas por desempenho.
> - Recompensas por exploração.
>
> Integração com a partida
>
> O sistema precisa funcionar de verdade:
>
> 1. O baú aparece ou é disponibilizado.
> 2. O jogador consegue identificá-lo.
> 3. O jogador consegue alcançá-lo e coletá-lo.
> 4. A interface apresenta as recompensas.
> 5. A escolha é aplicada à build.
> 6. O inventário ou a progressão recebe o que for permanente.
> 7. A recompensa aparece corretamente nos resultados e registros.
>
> Não permitir duplicação indevida de recompensas nem perda de itens por fechamento de telas ou interrupção da partida.
>
> ---
>
> 8. PROGRESSÃO PERMANENTE E ECONOMIA
>
> A progressão não deve terminar quando a partida acaba.
>
> Audite a utilização atual dos Ecos e os sistemas permanentes.
>
> Aprofunde a conexão entre:
>
> - Ecos.
> - Desbloqueio de personagens.
> - Desbloqueio de classes.
> - Maestria.
> - Equipamentos.
> - Coleções.
> - Relíquias.
> - Conquistas.
> - Bestiário.
> - Missões.
> - Recompensas.
> - Progressão permanente.
>
> Crie uma estrutura que incentive novas partidas sem tornar a evolução excessivamente lenta ou obrigatória.
>
> Evite:
>
> - Custos desproporcionais.
> - Recompensas insignificantes.
> - Progressão baseada exclusivamente em repetição.
> - Desbloqueios que não tenham impacto real.
> - Perda de recursos por erros de persistência.
>
> Preserve os dados dos jogadores e a compatibilidade dos saves.
>
> ---
>
> 9. INIMIGOS, ELITES E CHEFES
>
> Aproveite os sistemas existentes para ampliar a variedade de confrontos.
>
> Audite os inimigos e seus comportamentos.
>
> Explore:
>
> - Novos arquétipos de inimigos.
> - Comportamentos diferentes por bioma.
> - Inimigos que trabalham em conjunto.
> - Inimigos que pressionam o jogador.
> - Inimigos de suporte.
> - Inimigos de controle de área.
> - Inimigos resistentes.
> - Inimigos especializados contra determinadas estratégias.
> - Elites com habilidades próprias.
> - Chefes com fases e padrões distintos.
>
> Chefes
>
> Quero confrontos mais interessantes e memoráveis.
>
> Considere:
>
> - Múltiplas fases.
> - Mudanças de comportamento.
> - Ataques telegrafados.
> - Áreas de perigo.
> - Invocação de inimigos.
> - Alterações no cenário.
> - Resistências e vulnerabilidades.
> - Interações com elementos.
> - Recompensas especiais.
>
> Não transforme chefes em inimigos comuns com muita vida.
>
> A dificuldade deve vir também dos padrões e das decisões exigidas do jogador.
>
> ---
>
> 10. BIOMAS, EVENTOS E EXPLORAÇÃO
>
> O jogo já possui vários biomas e o Brejo Sombrio recebeu conteúdo regional na versão 0.7-alpha.
>
> Amplie a variedade e a identidade dos cenários.
>
> Audite:
>
> - Ambientação.
> - Inimigos.
> - Chefes.
> - Eventos.
> - Baús.
> - Relíquias.
> - Recompensas.
> - Efeitos ambientais.
> - Áudio.
> - Elementos interativos.
>
> Quero que os biomas tenham características que influenciem a partida.
>
> Explore:
>
> - Eventos regionais.
> - Desafios especiais.
> - Pontos de interesse.
> - Baús escondidos.
> - Objetivos opcionais.
> - Inimigos exclusivos.
> - Modificadores ambientais.
> - Recompensas de exploração.
> - Interações com habilidades e elementos.
>
> Não concentre toda a expansão em apenas um bioma se a arquitetura permitir distribuir melhorias de forma consistente.
>
> ---
>
> 11. HUD, FEEDBACK E EXPERIÊNCIA DE COMBATE
>
> A HUD da versão 0.7-alpha já recebeu melhorias. Preserve sua estrutura funcional e aprofunde o feedback.
>
> Durante a partida, o jogador precisa entender rapidamente:
>
> - Vida.
> - Recursos da classe.
> - Nível.
> - XP.
> - Tempo.
> - Eliminações.
> - Objetivo atual.
> - Progresso da missão.
> - Estado de eventos.
> - Chefe e suas fases.
> - Efeitos ativos.
> - Habilidades.
> - Build atual.
>
> Melhore o feedback visual para:
>
> - Dano recebido.
> - Dano crítico.
> - Cura.
> - Bloqueio.
> - Esquiva.
> - Aplicação de estados.
> - Reações elementais.
> - Evolução de arma.
> - Ativação de sinergias.
> - Conclusão de objetivos.
> - Coleta de baús.
> - Recompensas raras.
>
> Não polua a tela com números e efeitos excessivos.
>
> As configurações de acessibilidade já existentes devem continuar funcionando.
>
> ---
>
> 12. DIREÇÃO VISUAL, ANIMAÇÕES, EFEITOS E ÁUDIO
>
> Aproveite o máximo possível da capacidade do Godot sem comprometer desempenho.
>
> Audite os recursos visuais atuais e identifique onde há placeholders ou efeitos genéricos.
>
> Melhore, quando possível:
>
> - Animações de personagens.
> - Animações de ataques.
> - Projéteis.
> - Impactos.
> - Explosões.
> - Magias.
> - Invocações.
> - Efeitos elementais.
> - Efeitos de dano.
> - Efeitos de cura.
> - Efeitos de evolução.
> - Efeitos de baús.
> - Chefes e elites.
> - Cenários e elementos ambientais.
>
> Evite que todas as habilidades sejam representadas por esferas ou efeitos visualmente indistinguíveis.
>
> Cada classe, arma, elemento e chefe deve ganhar identidade visual progressivamente.
>
> Aprimore também o áudio:
>
> - Ataques.
> - Impactos.
> - Magias.
> - Reações elementais.
> - Baús.
> - Eventos.
> - Chefes.
> - Interface.
> - Ambiência dos biomas.
>
> Respeite a configuração de redução de efeitos e acessibilidade.
>
> Não introduza recursos externos pagos.
>
> ---
>
> 13. ARQUITETURA E QUALIDADE TÉCNICA
>
> Faça uma auditoria da arquitetura atual.
>
> Verifique:
>
> - Sistemas de dados.
> - Catálogos JSON.
> - Integração entre classes e armas.
> - Sistema de habilidades.
> - Sistema de efeitos.
> - Sistema de baús.
> - Inventário.
> - Persistência.
> - Progressão.
> - Eventos.
> - Inimigos.
> - Chefes.
> - HUD.
> - Menus.
> - Performance.
> - Compatibilidade Web.
>
> Evite lógica duplicada e dependências desnecessárias.
>
> Priorize estruturas orientadas a dados quando isso melhorar a manutenção e expansão.
>
> Garanta que os sistemas novos não criem dependências rígidas entre classes, armas, elementos e biomas.
>
> Verifique especialmente:
>
> - Identificadores únicos.
> - Referências inválidas.
> - Dados ausentes.
> - Valores padrão.
> - Compatibilidade de versões.
> - Carregamento de saves antigos.
> - Persistência de recompensas.
> - Estados inconsistentes entre menus e partida.
>
> Não esconda erros com valores padrão artificiais.
>
> ---
>
> 14. TESTES E VALIDAÇÃO OBRIGATÓRIOS
>
> Não quero apenas testes unitários superficiais.
>
> Execute uma bateria ampla de validação.
>
> Testes de seleção
>
> - Selecionar todas as classes disponíveis.
> - Confirmar atualização do painel de resumo.
> - Selecionar personagens bloqueados.
> - Confirmar custos e requisitos.
> - Alterar a seleção repetidamente.
> - Sair e retornar à tela.
> - Iniciar partida com diferentes personagens.
> - Selecionar diferentes missões.
> - Confirmar atualização do resumo.
> - Iniciar cada missão testada e verificar o objetivo real.
>
> Testes de gameplay
>
> - Combate com classes diferentes.
> - Armas diferentes.
> - Subclasses.
> - Elementos.
> - Reações.
> - Evoluções.
> - Sinergias.
> - Baús.
> - Recompensas.
> - Inventário.
> - Chefes.
> - Eventos.
> - Progressão permanente.
> - Conclusão e derrota.
>
> Testes de interface
>
> Execute Playwright ou os mecanismos já disponíveis no projeto.
>
> Testar as resoluções:
>
> - 320 × 568.
> - 360 × 640.
> - 390 × 844.
> - 412 × 915.
> - 720 × 1280.
> - 915 × 412.
> - 1366 × 768.
>
> Verificar:
>
> - Conteúdo fora da tela.
> - Rolagem.
> - Botões inacessíveis.
> - Sobreposição.
> - Painéis cortados.
> - Modais.
> - Seleções.
> - HUD.
> - Orientação retrato e paisagem.
>
> Testes de estabilidade
>
> - Testes automatizados existentes.
> - gdlint.
> - gdformat.
> - Importação no Godot.
> - Smoke tests.
> - Simulações de partidas.
> - Simulações de pelo menos 5 minutos.
> - Testes de persistência.
> - Migração de saves.
> - Exportação Web.
> - Testes de produção.
> - Verificação da Wiki e do site.
>
> Mantenha os testes anteriores. Não diminua a cobertura para facilitar a aprovação.
>
> Quando um teste não puder ser executado, registre claramente o motivo. Não o marque como aprovado.
>
> ---
>
> 15. WIKI, DOCUMENTAÇÃO E CONTINUIDADE
>
> A Wiki oficial é parte do produto.
>
> Atualize os conteúdos correspondentes à nova versão:
>
> - Personagens.
> - Classes.
> - Subclasses.
> - Armas.
> - Habilidades.
> - Elementos.
> - Reações.
> - Equipamentos.
> - Baús.
> - Recompensas.
> - Progressão.
> - Inimigos.
> - Chefes.
> - Biomas.
> - Eventos.
> - Controles.
> - Interface.
> - Configurações.
> - Sistemas técnicos.
> - Changelog.
> - Testes.
> - Versões.
> - Roadmap.
> - Problemas conhecidos.
>
> Atualize também:
>
> - README.
> - "docs/CHANGELOG.md".
> - Documentação técnica.
> - Documentação de continuidade para IA.
> - Índices e catálogos da Wiki.
> - "site.json".
> - Dashboard de desenvolvimento.
> - Status das funcionalidades.
>
> Preserve os conteúdos existentes e os placeholders utilizados pelo gerador da Wiki.
>
> Não declare um sistema como implementado ou publicado se ele estiver apenas planejado.
>
> A versão 0.8-alpha só deve aparecer como publicada depois da integração e publicação oficial.
>
> ---
>
> 16. FLUXO DE EXECUÇÃO E ENTREGA
>
> Trabalhe em uma branch exclusiva para esta etapa.
>
> Antes de implementar:
>
> 1. Audite a "main".
> 2. Identifique os sistemas já existentes.
> 3. Faça um diagnóstico dos problemas e oportunidades.
> 4. Monte um plano interno de implementação.
> 5. Identifique dependências e riscos.
> 6. Preserve os sistemas e conteúdos existentes.
>
> Depois, implemente o escopo de forma integrada.
>
> Não pare depois de apresentar o plano. Execute o trabalho.
>
> Não me peça aprovação a cada pequena decisão técnica. Tome decisões de engenharia coerentes com o projeto.
>
> Entretanto, não invente decisões narrativas ou de cânone que dependam da minha aprovação.
>
> Quando encontrar algo que não possa ser implementado com segurança, documente o motivo e continue com as demais entregas.
>
> Pull Request
>
> Abra um único PR principal para a etapa, salvo necessidade técnica justificada.
>
> O PR deve apresentar:
>
> - Resumo das implementações.
> - Sistemas modificados.
> - Novos conteúdos.
> - Correções.
> - Evidências de testes.
> - Resultados de performance.
> - Migrações de save.
> - Atualizações da Wiki.
> - Limitações conhecidas.
> - Itens ainda propostos.
> - Instruções para testar.
>
> Não faça merge.
>
> Não publique a nova versão.
>
> Aguarde minha avaliação.
>
> ---
>
> 17. CRITÉRIOS DE ACEITAÇÃO
>
> A etapa só estará pronta para minha avaliação quando:
>
> 1. Os dois defeitos de seleção estiverem corrigidos e cobertos por testes.
> 2. Os painéis de personagens e missões exibirem os dados efetivamente selecionados.
> 3. A escolha feita nos menus for respeitada ao iniciar a partida.
> 4. A auditoria mobile estiver concluída e os problemas encontrados corrigidos.
> 5. Os sistemas expandidos estiverem efetivamente integrados ao gameplay.
> 6. As novas armas, habilidades, efeitos e recompensas funcionarem.
> 7. A progressão e os saves estiverem preservados.
> 8. Não houver regressões nos sistemas anteriores.
> 9. Os testes automatizados e de navegador estiverem executados.
> 10. A exportação Web estiver funcional.
> 11. A Wiki e a documentação estiverem sincronizadas com o que realmente foi implementado.
> 12. O PR estiver pronto para revisão, sem merge automático.
>
> ---
>
> 18. RELATÓRIO FINAL
>
> Ao terminar, apresente um relatório objetivo e verificável contendo:
>
> - Branch criada.
> - PR aberto.
> - Commit principal.
> - Funcionalidades implementadas.
> - Funcionalidades aprimoradas.
> - Correções realizadas.
> - Quantidade de testes executados.
> - Quantidade de testes aprovados, falhos e ignorados.
> - Resultados dos testes mobile.
> - Resultado da exportação.
> - Resultado dos testes de produção, quando aplicável.
> - Situação da Wiki.
> - Situação dos saves.
> - Problemas conhecidos.
> - Funcionalidades que ficaram pendentes.
> - O que está efetivamente pronto para avaliação.
>
> Não diga que terminou se ainda houver etapas essenciais pendentes.
>
> OBJETIVO FINAL: transformar a versão 0.7-alpha em uma versão 0.8-alpha significativamente mais completa, com maior profundidade de gameplay, mais possibilidades de builds, melhor experiência mobile, sistemas integrados e uma base técnica preparada para continuar crescendo.
>
> Quero uma expansão de verdade. Aproveite a capacidade do Claude Code, investigue o projeto inteiro e implemente o máximo possível sem sacrificar qualidade, estabilidade ou identidade de Crônicas de Eudora.

- **Resultado:** relatório em `docs/versoes/0.8-alpha/RELATORIO.md`.

## 0.9-alpha — A Arte dos Mortos

- **Data:** 04/12/2026
- **Branch:** `claude/bold-clarke-aixtws`. O Pull Request é aberto ao fim da etapa (ver o relatório da 0.9-alpha).
- **Situação do texto:** transcrição literal da solicitação completa, copiada da conversa com o Claude Code.
- **Prompt:**

> CRÔNICAS DE EUDORA
> ETAPA 0.9-ALPHA: A ARTE DOS MORTOS
> Expansão massiva de gameplay, pesquisa aprofundada das referências, necromancia, builds, equipamentos, inimigos, chefes e mundo
> Você está trabalhando no repositório oficial de Crônicas de Eudora.
> Esta solicitação autoriza o desenvolvimento de uma nova etapa completa de gameplay.
> Não quero uma implementação tímida, um pequeno conjunto de habilidades ou apenas uma demonstração técnica.
> Quero uma evolução substancial do jogo, explorando sua capacidade de analisar, pesquisar, projetar, programar, testar, balancear, revisar, documentar e integrar sistemas complexos.
> Não entregue apenas um planejamento. Faça a auditoria, a pesquisa das referências, o planejamento interno, a implementação, os testes, as correções, a documentação e abra o Pull Request.
> Nome da etapa:
> 0.9-alpha: A Arte dos Mortos
> A necromancia e as invocações serão o grande destaque, mas a expansão deve aprofundar o jogo inteiro.
> 1. DIRETRIZ PERMANENTE: JOGOS DE INSPIRAÇÃO
> Crônicas de Eudora não deve ser desenvolvido olhando exclusivamente para jogos Survivors-like.
> Nossa proposta combina combate de hordas, ARPG, roguelite, construção profunda de personagens, itens, equipamentos, habilidades, sinergias e progressão.
> As referências abaixo são parte da filosofia permanente do projeto. Elas devem orientar todas as etapas futuras, não apenas esta expansão.
> 1.1 Vampire Survivors
> Wiki principal: https://vampire.survivors.wiki/
> Páginas importantes:
>
> * Personagens: https://vampire.survivors.wiki/w/Character
> * Armas: https://vampire.survivors.wiki/w/Weapon
> * Evoluções: https://vampire.survivors.wiki/w/Evolution
> * Itens passivos: https://vampire.survivors.wiki/w/Passive_items
> * Relíquias: https://vampire.survivors.wiki/w/Relics
> * Arcanas: https://vampire.survivors.wiki/w/Arcana
> * Inimigos: https://vampire.survivors.wiki/w/Enemy
> * Estágios: https://vampire.survivors.wiki/w/Stages
> * Coleção: https://vampire.survivors.wiki/w/Collection
>
> Estudar especialmente:
>
> * Ritmo e estrutura das partidas.
> * Sobrevivência contra grandes hordas.
> * Diversidade de armas e comportamentos.
> * Evoluções, uniões e combinações.
> * Passivas e modificadores globais.
> * Relíquias que desbloqueiam sistemas ou funcionalidades.
> * Arcanas que alteram o funcionamento de armas e builds.
> * Diversidade de inimigos e chefes.
> * Estágios, eventos, ondas e recompensas.
> * Desbloqueios, coleções e progressão.
>
> 1.2 Diablo IV
> Wiki comunitária: https://www.purediablo.com/diablo4/Diablo_4_Wiki
> Base estruturada de dados: https://d4guides.gg/en/database
> Necromante: https://d4guides.gg/en/database/classes/necromancer
> Habilidades do Necromante: https://www.purediablo.com/diablo4/Necromancer_Skills
> Habilidades relacionadas a cadáveres: https://www.purediablo.com/diablo4/Necromancer_Corpse_Skills
> Página oficial do jogo: https://diablo4.blizzard.com/pt-br
> Estudar especialmente:
>
> * Classes e identidade de cada uma.
> * Árvores e especializações de habilidades.
> * Passivas e modificadores.
> * Itens únicos.
> * Poderes lendários e aspectos.
> * Afixos, temperagem e modificadores de equipamentos.
> * Sistemas de especialização de invocações.
> * Recursos de classe.
> * Mecânicas de cadáveres, essência, sangue, osso e sombra.
> * Inimigos, elites, chefes e recompensas.
> * Progressão e construção de personagens.
>
> Dar atenção especial ao Necromante, sem limitar o estudo às suas mecânicas.
> 1.3 Path of Exile
> Wiki comunitária principal: https://www.poewiki.net/
> Páginas importantes:
>
> * Lista de habilidades: https://www.poewiki.net/wiki/List_of_skill_gems
> * Itens únicos: https://www.poewiki.net/wiki/Unique_item
> * Lacaios: https://www.poewiki.net/wiki/Minion
> * Mecânicas de jogo: https://www.poewiki.net/wiki/Category:Game_mechanics
>
> Estudar especialmente:
>
> * Gemas de habilidades ativas.
> * Gemas de suporte.
> * Modificadores que alteram o funcionamento das habilidades.
> * Lacaios, espectros e invocações.
> * Auras e maldições.
> * Totens, armadilhas e outras formas de combate indireto.
> * Itens únicos que habilitam builds.
> * Afixos e modificadores.
> * Joias, passivas e especializações.
> * Categorias de equipamentos.
> * Efeitos, conversões e interações de dano.
> * Progressão de builds e crafting.
>
> 1.4 Path of Exile 2
> Wiki principal: https://www.poe2wiki.net/
> Páginas importantes:
>
> * Visão geral: https://www.poe2wiki.net/wiki/Path_of_Exile_2_Wiki
> * Lacaios: https://www.poe2wiki.net/wiki/Minion
> * Habilidades: https://www.poe2wiki.net/wiki/Skill
> * Gemas de suporte: https://www.poe2wiki.net/wiki/Support_skill_gem
> * Itens únicos: https://www.poe2wiki.net/wiki/Unique_item
>
> Base complementar de consulta de lacaios: https://poe2db.tw/us/Minions
> Estudar especialmente:
>
> * Habilidades e gemas de suporte.
> * Modificadores que mudam comportamentos.
> * Invocações persistentes e temporárias.
> * Companheiros.
> * Diferentes arquétipos de lacaios.
> * Reserva e consumo de recursos.
> * Interações entre lacaios.
> * Ressurreição e recuperação de unidades.
> * Efeitos de morte.
> * Itens e modificadores específicos.
> * Especializações e progressão.
> * Combinações entre habilidades e equipamentos.
>
> 1.5 Sobreviventes de Eldora
> Esta é uma referência interna adicional já discutida com o proprietário.
> Não foi identificado um endereço público confiável de Wiki para esse projeto.
> Portanto:
>
> * Consulte os materiais internos que estiverem disponíveis e que tenham sido fornecidos pelo proprietário.
> * Aproveite ideias, efeitos, itens, sistemas e experiências já conhecidos.
> * Não invente um endereço de Wiki.
> * Não misture o universo, o nome, os arquivos ou a identidade desse projeto com Crônicas de Eudora.
> * Não substitua essa referência por outro jogo.
>
> Caso os materiais internos não estejam acessíveis, registre a limitação sem bloquear o restante da expansão.
> 2. PESQUISA OBRIGATÓRIA DAS WIKIS: EXTRair O MÁXIMO DE INFORMAÇÃO ÚTIL
> Não quero que as wikis sejam consultadas superficialmente.
> Quero uma pesquisa organizada e aprofundada, aproveitando ao máximo as informações disponíveis publicamente.
> Você deve estudar os sistemas e também a escala e a diversidade de conteúdo desses jogos.
> A pesquisa é uma tarefa de design e planejamento, não uma tentativa de copiar os catálogos de outros jogos.
> 2.1 Faça um levantamento quantitativo
> Para cada referência, levante as quantidades de conteúdo que conseguir confirmar.
> Organize os resultados por categoria, separando o jogo-base, expansões/DLCs, temporadas, conteúdo removido, variantes e conteúdo ainda não lançado.
> Vampire Survivors
> Levantar:
>
> * Personagens jogáveis.
> * Armas básicas.
> * Armas evoluídas.
> * Uniões e combinações.
> * Armas especiais.
> * Itens passivos.
> * PowerUps.
> * Pickups.
> * Relíquias.
> * Arcanas.
> * Darkanas.
> * Inimigos.
> * Entradas do bestiário.
> * Chefes.
> * Estágios.
> * DLCs e expansões.
> * Desbloqueios e colecionáveis.
>
> Diablo IV
> Levantar:
>
> * Classes.
> * Habilidades ativas.
> * Melhorias de habilidades.
> * Habilidades passivas.
> * Especializações.
> * Itens únicos.
> * Itens míticos.
> * Aspectos lendários.
> * Afixos.
> * Receitas de temperagem.
> * Gemas.
> * Runas.
> * Glifos.
> * Tabuleiros e nós de progressão.
> * Mercenários e sistemas auxiliares.
> * Chefes.
> * Inimigos.
> * Masmorras.
> * Regiões.
> * Materiais.
> * Moedas e recompensas.
>
> Dar atenção especial aos dados específicos do Necromante.
> Path of Exile
> Levantar:
>
> * Gemas de habilidades.
> * Gemas de suporte.
> * Variantes de habilidades.
> * Itens únicos.
> * Equipamentos-base.
> * Afixos.
> * Joias.
> * Joias de grupos e modificadores especiais.
> * Frascos.
> * Habilidades de lacaios.
> * Tipos de lacaios.
> * Auras.
> * Maldições.
> * Totens.
> * Armadilhas.
> * Passivas.
> * Classes e ascendências.
> * Monstros.
> * Chefes.
> * Mapas.
> * Mecânicas de ligas.
> * Sistemas de crafting e progressão.
>
> Path of Exile 2
> Levantar:
>
> * Gemas de habilidades.
> * Gemas de suporte.
> * Gemas meta.
> * Habilidades persistentes.
> * Habilidades de companheiros.
> * Lacaios.
> * Variações de lacaios.
> * Itens únicos.
> * Relíquias únicas.
> * Equipamentos-base.
> * Modificadores.
> * Afixos.
> * Joias.
> * Classes e ascendências.
> * Passivas.
> * Monstros.
> * Chefes.
> * Mapas.
> * Mecânicas de progressão.
>
> Não ignore categorias só porque não foram citadas acima. Explore as estruturas de navegação das wikis e identifique outras categorias úteis.
> 2.2 Explore as páginas de categorias
> Não fique apenas nas páginas principais.
> Utilize:
>
> * Índices de categorias.
> * Listas completas.
> * Páginas de equipamentos.
> * Páginas de habilidades.
> * Páginas de monstros.
> * Listas de chefes.
> * Páginas de sistemas.
> * Páginas de modificadores.
> * Tabelas de evolução.
> * Relações entre habilidades e itens.
> * Páginas de mecânicas avançadas.
> * APIs públicas das wikis, quando disponíveis e permitidas.
>
> Quando uma Wiki permitir navegar por subcategorias, utilize essa organização para construir um inventário abrangente.
> Não tente contornar bloqueios, autenticação ou controles de acesso. Quando uma página estiver indisponível, procure uma fonte pública alternativa e registre a limitação.
> 2.3 Registre patch, data e origem dos números
> A quantidade de conteúdo de um jogo muda constantemente.
> Para cada número encontrado, registre:
>
> * Jogo.
> * Categoria.
> * Quantidade.
> * Versão ou patch.
> * Data da consulta.
> * URL da fonte.
> * Critério de contagem.
> * Inclusões e exclusões.
> * Observações sobre variantes e conteúdo sazonal.
>
> Não misture, por exemplo, itens-base com suas variantes e depois apresente o resultado como uma quantidade de itens únicos sem explicar o critério.
> Quando duas fontes apresentarem números diferentes, investigue a diferença.
> Não escolha o número maior simplesmente para apresentar um catálogo mais impressionante.
> Não utilize números desatualizados como se fossem dados atuais.
> Se a Wiki não disponibilizar uma contagem fechada, faça a contagem a partir das listas acessíveis e informe o método utilizado.
> 2.4 Referências quantitativas iniciais já identificadas
> Estas informações servem como ponto de partida da pesquisa. Não substituem uma nova conferência nas fontes.
>
> * Vampire Survivors apresenta 225 personagens, 34 itens passivos, 392 entradas no bestiário e 22 Arcanas regulares, além de outras categorias de cartas e relíquias.
> * A base consultada de Diablo IV apresenta 184 habilidades, 35 itens únicos e 39 aspectos para o Necromante; a base geral também cataloga centenas de itens, aspectos e modificadores.
> * Path of Exile documenta um catálogo de grande escala de itens únicos e centenas de habilidades e modificadores. As contagens variam conforme versão e critério de inclusão.
> * Path of Exile 2 separa gemas de habilidade, suporte e meta, além de diferentes famílias de lacaios. As fontes consultadas apresentam divergências de contagem de itens únicos conforme a página e o critério utilizado.
>
> A pesquisa deve atualizar esses números. Não os transforme em metas obrigatórias para Crônicas de Eudora.
> 2.5 Estudo específico de invocações
> Esta parte merece atenção especial.
> Analise todas as mecânicas de invocação que puder encontrar.
> Para cada arquétipo, procure identificar:
>
> * Função principal.
> * Dano e defesa.
> * Alcance.
> * Velocidade.
> * Comportamento.
> * Alvo prioritário.
> * Duração.
> * Limite simultâneo.
> * Custo de invocação.
> * Recurso utilizado.
> * Manutenção.
> * Forma de evolução.
> * Interação com outras unidades.
> * Interação com habilidades.
> * Interação com equipamentos.
> * Interação com a morte do inimigo.
> * Interação com a morte do próprio lacaio.
> * Formas de ressuscitar, renovar ou substituir unidades.
> * Modificadores que mudam sua função.
>
> Estude especialmente a diferença entre:
>
> * Invocações permanentes.
> * Invocações temporárias.
> * Invocações com duração condicionada.
> * Unidades criadas por morte de inimigos.
> * Companheiros.
> * Guardiões.
> * Lacaios explosivos.
> * Unidades de suporte.
> * Unidades que fortalecem outras.
> * Invocações que consomem recursos.
> * Invocações que produzem recursos.
>
> Não se limite a esqueletos, zumbis e espectros.
> Procure ideias de criaturas e comportamentos que possam criar estilos de jogo muito diferentes.
> 2.6 Estudo de itens, relíquias e poderes
> Quero uma pesquisa particularmente aprofundada nesta área.
> Extraia as estruturas e padrões de:
>
> * Itens comuns.
> * Itens raros.
> * Itens lendários.
> * Itens únicos.
> * Relíquias.
> * Artefatos.
> * Afixos.
> * Modificadores condicionais.
> * Poderes de classe.
> * Poderes globais.
> * Habilidades passivas.
> * Habilidades ativas.
> * Evoluções.
> * Combinações.
> * Conjuntos.
> * Efeitos de equipamentos.
> * Recompensas especiais.
> * Itens que transformam builds.
>
> Classifique os efeitos por função, por exemplo:
>
> * Dano direto.
> * Dano contínuo.
> * Dano em área.
> * Crítico.
> * Ataque adicional.
> * Projétil adicional.
> * Perfuração.
> * Ricochete.
> * Explosão.
> * Conversão elemental.
> * Congelamento.
> * Queimadura.
> * Envenenamento.
> * Maldição.
> * Roubo de vida.
> * Escudo.
> * Regeneração.
> * Redução de dano.
> * Aumento de atributos.
> * Modificação de cooldown.
> * Alteração de duração.
> * Alteração de alcance.
> * Alteração de quantidade de projéteis.
> * Alteração de quantidade de invocações.
> * Aumento ou redução de custo.
> * Geração ou consumo de recursos.
> * Efeitos por abate.
> * Efeitos por morte.
> * Efeitos por acerto.
> * Efeitos por crítico.
> * Efeitos por condição.
> * Transformação de habilidades.
> * Alteração de comportamento de inimigos ou invocações.
>
> Identifique especialmente modificadores que alteram as regras de uma habilidade, não apenas seus números.
> 2.7 Transforme a pesquisa em ideias originais
> Não faça somente um catálogo de referência.
> Para cada categoria estudada, responda:
>
> 1. O que torna essa mecânica interessante?
> 2. Qual problema de gameplay ela resolve?
> 3. Que decisão ela oferece ao jogador?
> 4. Como cria variedade de builds?
> 5. Como pode interagir com sistemas já existentes?
> 6. Como poderia ser adaptada ao ritmo de Crônicas de Eudora?
> 7. Qual seria uma versão original dessa mecânica?
> 8. Qual seria seu custo de implementação e risco de balanceamento?
>
> Crie uma matriz de oportunidades com as melhores ideias identificadas.
> Classifique-as por:
>
> * Impacto no gameplay.
> * Originalidade para Crônicas de Eudora.
> * Reutilização dos sistemas existentes.
> * Viabilidade técnica.
> * Risco de balanceamento.
> * Prioridade.
>
> Não implemente automaticamente todas as ideias encontradas. Escolha as que realmente melhoram o jogo e respeite os estados de design.
> 2.8 Entregáveis da pesquisa
> Crie os seguintes documentos:
> Permanente:
> `docs/design/REFERENCIAS_DE_INSPIRACAO.md`
> Deve conter as cinco referências, links, objetivos, princípios de design e regra permanente de consulta.
> Pesquisa aprofundada desta etapa:
> `docs/versoes/0.9-alpha/ESTUDO_COMPARATIVO_REFERENCIAS.md`
> Deve conter:
>
> * Fontes consultadas.
> * Data e patch de cada referência.
> * Inventário quantitativo por categoria.
> * Critérios de contagem.
> * Divergências identificadas.
> * Mecânicas estudadas.
> * Exemplos de padrões de design.
> * Oportunidades para Crônicas de Eudora.
> * Ideias selecionadas para implementação.
> * Ideias não selecionadas e justificativas.
>
> Catálogo de oportunidades:
> Integre as ideias relevantes ao Documento Mestre de Sistemas e aos catálogos existentes. Não crie catálogos paralelos sem necessidade.
> Wiki:
> Crie uma página permanente sobre referências de inspiração, com links para as fontes e explicação dos princípios adotados.
> O objetivo é que o estudo possa ser consultado por Claude Code, ChatGPT e outras IAs que continuarem o projeto.
> 3. COMO AS REFERÊNCIAS DEVEM INFLUENCIAR O JOGO
> Alguns padrões merecem atenção especial:
> Vampire Survivors
> Estudar como armas, passivas e relíquias criam interações e como uma escolha pode transformar o funcionamento de outra.
> Aplicar essa filosofia às combinações durante as runs, evolução de armas, coleções, descobertas e recompensas.
> Diablo IV
> Estudar como a identidade de classe pode ser preservada mesmo com várias construções diferentes.
> No Necromante, observar a personalização dos tipos de guerreiros, magos e golens, o uso de essência e cadáveres, o sacrifício de unidades e os modificadores de itens.
> Path of Exile
> Estudar a modularidade das habilidades, suportes, modificadores e itens únicos.
> Uma habilidade deve poder adquirir características inesperadas quando combinada com outros sistemas.
> Path of Exile 2
> Estudar a diferenciação de lacaios, companheiros, invocações persistentes, invocações temporárias e modificadores de suporte.
> Observar como a morte, a duração e os efeitos de uma unidade podem fazer parte da própria estratégia.
> Sobreviventes de Eldora
> Resgatar as ideias e os sistemas conhecidos pelo proprietário a partir dos materiais internos disponíveis.
> Não copiar conteúdo. Traduzir princípios, identificar oportunidades e criar uma identidade própria.
> 4. PRIMEIRA TAREFA: AUDITORIA COMPLETA DO REPOSITÓRIO
> Antes de implementar, faça uma leitura real do estado atual do projeto.
> A branch principal possui a versão oficial 0.8-alpha. Confirme o estado atual do repositório e trabalhe sobre a `main` mais recente.
> Consulte obrigatoriamente:
>
> * `AGENTS.md`
> * `CLAUDE.md`
> * `README.md`
> * `docs/IA/CONTINUIDADE.md`
> * `docs/TECNICO.md`
> * `docs/ROADMAP.md`
> * `docs/CHANGELOG.md`
> * `docs/design/DOCUMENTO_MESTRE_SISTEMAS.md`
> * `docs/design/catalogos/`
> * `docs/decisoes/`
> * `docs/versoes/`
> * `data/`
> * `scripts/`
> * `tests/`
> * `wiki-src/`
>
> Não confie cegamente nos números dos documentos antigos. O código e os dados atuais são a fonte de verdade da implementação.
> Faça um inventário de:
>
> 1. Classes e subclasses.
> 2. Personagens.
> 3. Armas, habilidades e passivas.
> 4. Evoluções e comportamentos de armas.
> 5. Elementos, estados e reações.
> 6. Invocações e necromancia já existentes.
> 7. Equipamentos, afixos, conjuntos, itens únicos e relíquias.
> 8. Baús, essências e recompensas.
> 9. Inimigos, elites e chefes.
> 10. Biomas, regiões e eventos.
> 11. Progressão durante e depois das partidas.
> 12. Save, migrações e persistência.
> 13. Sistemas de balanceamento e testes.
> 14. Interface e controles mobile.
>
> Compare os dados atuais de Eudora com a pesquisa das referências.
> Identifique duplicações, sistemas incompletos, dados não integrados e oportunidades de expansão.
> Não crie sistemas paralelos quando for possível ampliar os existentes.
> Respeite a arquitetura atual, incluindo `ContentDB`, `ContentValidator`, `SkillRuntime`, `ClassMechanics`, `RunExpansion`, `EnemyManager`, `EnemyRenderer`, `StatSheet` e componentes relacionados.
> Se a arquitetura tiver mudado, siga a implementação atual.
> 5. OBJETIVO CENTRAL: NECROMANCIA DE VERDADE
> Quero que a necromancia seja uma possibilidade real de construção de personagem, com profundidade comparável à encontrada nos grandes ARPGs.
> Não quero apenas uma habilidade que cria um esqueleto para atacar automaticamente.
> Quero um conjunto de mecânicas que permita desenvolver diferentes estilos de necromante e builds especializadas em invocação.
> 5.1 Variedade de invocações
> Desenvolva uma variedade de criaturas com identidade visual, comportamento, função e atributos diferentes.
> Explore:
>
> * Guerreiros esqueletos.
> * Arqueiros esqueletos.
> * Magos espectrais.
> * Espectros.
> * Guardiões mortos-vivos.
> * Criaturas amaldiçoadas.
> * Invocações de elite.
> * Companheiros espirituais.
> * Criaturas de suporte.
> * Unidades que fortalecem outras.
> * Unidades que consomem recursos.
> * Unidades que geram recursos.
>
> Não se limite a essa lista.
> Cada invocação precisa ter propósito mecânico. Não crie apenas modelos visuais diferentes com os mesmos atributos.
> 5.2 Comportamento das invocações
> Implemente:
>
> * Aquisição e prioridade de alvos.
> * Alcance de ataque.
> * Distância de perseguição.
> * Movimento e posicionamento.
> * Retorno ao personagem.
> * Proteção do personagem.
> * Ataques especiais.
> * Morte e desaparecimento.
> * Duração e manutenção.
> * Limite simultâneo.
> * Evolução.
> * Interações com outras unidades.
>
> Os comportamentos devem ser autônomos e adequados ao jogo mobile.
> Evite adicionar uma grande quantidade de botões e comandos.
> 5.3 Evolução das invocações
> Explore:
>
> * Dano.
> * Resistência.
> * Quantidade.
> * Velocidade.
> * Ataques em área.
> * Elementos.
> * Explosões na morte.
> * Auras compartilhadas.
> * Evolução para formas avançadas.
> * Interações entre diferentes tipos de unidade.
> * Modificadores de comportamento.
>
> Uma invocação pode ser fraca individualmente, mas muito eficiente em grupo. Outra pode ser extremamente poderosa, porém limitada.
> Crie escolhas com vantagens e desvantagens reais.
> 5.4 Sistema de almas
> Avalie e implemente um sistema de almas ou fragmentos espirituais com utilidade concreta.
> Possibilidades:
>
> * Almas obtidas ao derrotar inimigos.
> * Consumo para invocar criaturas.
> * Conversão em energia ou melhorias.
> * Habilidades dependentes das almas acumuladas.
> * Interações entre morte, invocação e recuperação de recursos.
> * Almas especiais de elites ou chefes.
>
> O sistema precisa estar integrado à economia da partida.
> Não crie uma segunda moeda sem função clara.
> 5.5 Necromancia avançada
> Explore:
>
> * Reanimação temporária de inimigos derrotados.
> * Fragmentos de almas de elites.
> * Invocações especiais.
> * Sacrifício de unidades.
> * Explosões de cadáveres ou equivalentes originais.
> * Maldições.
> * Rituais.
> * Habilidades de grande impacto.
> * Ressurreição excepcional, rara e limitada.
>
> A ressurreição não pode criar ciclos infinitos ou unidades sem controle.
> 5.6 Builds de necromancia
> Crie diferentes estilos:
>
> * Exército de invocações.
> * Comandante espectral.
> * Ceifador de almas.
> * Sacrifício profano.
> * Mestre das maldições.
> * Necromante elemental.
> * Outras propostas originais encontradas na pesquisa.
>
> Duas pessoas da mesma classe devem poder criar personagens com estratégias muito diferentes.
> 6. EXPANSÃO DAS 12 CLASSES E 36 SUBCLASSES
> A necromancia não deve ser um sistema isolado.
> Audite as 12 classes e 36 subclasses existentes.
> Identifique:
>
> * Classes com afinidade natural com invocações.
> * Classes que podem utilizar invocações como suporte.
> * Classes que podem combater ao lado de unidades invocadas.
> * Classes que podem interagir com almas, espíritos e maldições.
> * Oportunidades de combinações elementais.
> * Habilidades redundantes ou pouco interessantes.
>
> Expanda as possibilidades sem retirar a identidade das classes.
> Não transforme todas as classes em necromantes.
> Não torne subclasses existentes obsoletas.
> Não repita mecânicas apenas para aumentar o catálogo.
> Avalie novas habilidades, passivas, recursos, especializações e sinergias.
> 7. EXPANSÃO DO ARSENAL E DAS HABILIDADES
> Audite as armas e evoluções existentes.
> Explore:
>
> * Foices e armas de ceifador.
> * Grimórios e tomos arcanos.
> * Totens e altares.
> * Projéteis espectrais.
> * Correntes espirituais.
> * Rituais de área.
> * Explosões de energia.
> * Armas que invoquem criaturas.
> * Habilidades que alterem o comportamento de invocações.
> * Armas com evoluções dependentes de relíquias e passivas.
>
> Não fique restrito à necromancia.
> Amplie também a diversidade do arsenal geral.
> As novas armas devem ter comportamentos distintos, identidade visual e integração real.
> Utilize a arquitetura orientada a dados. Não crie um script independente para cada habilidade sem necessidade arquitetural.
> Crie evoluções que possam depender de combinações entre armas, passivas, classe, subclasses, elementos e equipamentos.
> 8. SINERGIAS E INTERAÇÕES ENTRE SISTEMAS
> Não limite sinergias a bônus numéricos simples.
> Explore combinações que alterem o comportamento das habilidades.
> Exemplos conceituais:
>
> * Invocações que herdam propriedades elementais.
> * Raios que saltam entre inimigos atingidos por uma invocação.
> * Explosões causadas pela morte de unidades.
> * Criaturas que deixam áreas de veneno.
> * Espectros que congelam inimigos.
> * Ataques que recuperam almas.
> * Relíquias que alteram o limite de invocações.
> * Armas que fortalecem unidades em condições específicas.
> * Maldições que aumentam dano e risco.
> * Habilidades que transformam uma build.
>
> Explore interações entre os elementos existentes.
> Não invente novos elementos sem uma identidade e mecânicas que justifiquem sua inclusão.
> As sinergias devem funcionar no código, dados, interface, balanceamento e Wiki.
> 9. EQUIPAMENTOS, RELÍQUIAS, AFIXOS E CONJUNTOS
> Aproveite os sistemas existentes.
> Amplie a variedade de itens capazes de transformar builds.
> Desenvolva:
>
> * Equipamentos que fortalecem invocações.
> * Itens que reduzem quantidade e aumentam poder.
> * Relíquias que convertem dano em recuperação de almas.
> * Itens que produzem efeitos quando uma invocação morre.
> * Conjuntos que recompensam combinações de habilidades.
> * Afixos que alteram comportamento, alcance, duração e frequência.
> * Itens únicos com mecânicas próprias.
> * Relíquias que modificam regras de habilidades.
> * Recompensas específicas de biomas, eventos e chefes.
>
> Não transforme todos os itens em aumentos percentuais.
> Cada item precisa ter identidade, raridade, propriedades coerentes, funcionamento real, descrição correta e integração com inventário, recompensas, interface e Wiki.
> Não adicione itens apenas ao catálogo sem efeito no jogo.
> 10. BAÚS, LOOT E RECOMPENSAS DURANTE AS RUNS
> Amplie o sistema existente.
> Explore:
>
> * Baús especiais.
> * Escolhas entre habilidades, relíquias e recursos.
> * Recompensas ligadas a risco.
> * Recompensas de elites e chefes.
> * Itens com efeitos condicionais.
> * Recompensas específicas de builds.
> * Eventos que alterem oportunidades de loot.
> * Descobertas raras.
> * Recompensas de exploração.
>
> As escolhas precisam ter consequências reais.
> Evite oferecer três itens praticamente iguais.
> A interface deve ser clara e funcionar em smartphones pequenos.
> 11. NOVOS INIMIGOS, ELITES E CHEFES
> A expansão deve alterar a experiência dos confrontos.
> Crie inimigos com comportamentos diferentes, não apenas novas aparências.
> Explore:
>
> * Inimigos que protegem outros.
> * Inimigos que invocam reforços.
> * Inimigos que drenam recursos.
> * Unidades de longo alcance.
> * Inimigos que atacam invocações.
> * Inimigos que se fortalecem em grupo.
> * Elites com modificadores combinados.
> * Resistências e vulnerabilidades.
> * Ataques que exijam movimentação.
> * Unidades que alterem a formação da horda.
>
> Não crie inimigos que simplesmente anulem uma classe ou estratégia.
> Chefes
> Crie novos confrontos ou amplie os existentes.
> Cada chefe deve possuir:
>
> * Identidade visual.
> * Padrões de ataque.
> * Fases.
> * Janelas de vulnerabilidade.
> * Ataques em área.
> * Interações com ambiente.
> * Respostas às estratégias do jogador.
> * Recompensas diferenciadas.
>
> Evite chefes que sejam apenas grandes inimigos com muita vida.
> Estude a qualidade dos confrontos de Diablo IV e Path of Exile 2, adaptando-a ao ritmo de partidas curtas e ao controle mobile.
> 12. EXPANSÃO DO MUNDO: NOVO BIOMA JOGÁVEL
> Desenvolva pelo menos um novo bioma completo, integrado aos sistemas existentes.
> Crie uma ambientação original ligada à expansão.
> Explore conceitos como:
>
> * Necrópoles esquecidas.
> * Cidades subterrâneas.
> * Criptas antigas.
> * Florestas corrompidas.
> * Territórios de espíritos.
> * Ruínas de antigos impérios.
> * Santuários de necromantes.
>
> O bioma deve incluir:
>
> * Identidade ambiental.
> * Cenário e elementos visuais.
> * Inimigos próprios.
> * Elites.
> * Chefe regional.
> * Evento ou mecânica regional.
> * Perigos ambientais.
> * Recompensas.
> * Relíquias ou itens temáticos.
> * Missões.
> * Integração com progressão.
> * Registro completo na Wiki.
>
> Não basta trocar a cor do cenário.
> Quero uma região memorável e reconhecível.
> 13. PROGRESSÃO PERMANENTE E LONGO PRAZO
> Preserve e aprofunde:
>
> * Maestria.
> * Conquistas.
> * Bestiário.
> * Coleções.
> * Cosméticos.
> * Recompensas em Ecos.
> * Equipamentos persistentes.
> * Missões e desbloqueios.
>
> A longo prazo, queremos uma economia com ouro e recursos valiosos para progressão permanente significativa.
> Considere desbloqueios de:
>
> * Novas invocações.
> * Habilidades.
> * Relíquias.
> * Equipamentos.
> * Cosméticos.
> * Conteúdos.
> * Desafios.
>
> Não baseie toda a progressão em aumentar vida e dano indefinidamente.
> A progressão deve acrescentar opções e profundidade.
> Não destrua saves existentes.
> Se houver alteração necessária no formato de save, implemente migração segura, testada e retrocompatível.
> Só incremente a versão do save quando houver alteração real que exija isso.
> 14. EVOLUÇÃO AUDIOVISUAL E IDENTIDADE VISUAL
> Quero que a expansão seja visualmente perceptível.
> As novas criaturas devem ser reconhecíveis.
> Evite que todos os projéteis, invocações e inimigos sejam esferas genéricas ou formas indistinguíveis.
> Explore:
>
> * Silhuetas diferentes.
> * Materiais e cores.
> * Animações de ataque.
> * Efeitos de invocação.
> * Efeitos de morte.
> * Partículas.
> * Explosões.
> * Rituais.
> * Indicadores de perigo.
> * Efeitos de habilidades.
> * Feedback de acertos.
>
> O jogador precisa entender o que está acontecendo durante batalhas cheias de inimigos.
> Respeite o estilo visual atual.
> Não introduza assets externos sem verificar licenças e compatibilidade.
> Não utilize serviços pagos ou dependências comerciais novas.
> Priorize recursos existentes e soluções próprias.
> Registre origem e licença de qualquer asset externo. CC0 é preferível.
> 15. INTERFACE E EXPERIÊNCIA MOBILE
> O jogo é mobile-first, mas precisa funcionar bem em computadores.
> Preserve:
>
> * Joystick flutuante.
> * Configuração destro/canhoto.
> * Joystick fixo ou flutuante.
> * Ajustes de tamanho e posição.
> * Esquiva por duplo toque direcional.
> * Ataques automáticos.
> * Teclado no computador.
> * HUD adaptável.
>
> Não transforme a tela em um painel cheio de botões.
> Exiba informações de invocações, recursos, habilidades, relíquias e builds sem esconder a área de combate.
> Painéis de escolha e recompensa precisam continuar legíveis em celulares pequenos.
> Teste celular em retrato, celular em paisagem, tablet e desktop.
> Respeite as configurações de acessibilidade.
> 16. DESEMPENHO E ARQUITETURA
> O aumento de unidades e efeitos simultâneos torna o desempenho parte central da implementação.
> Audite:
>
> * Processamento de invocações.
> * Aquisição de alvos.
> * Movimentação.
> * Colisões.
> * Efeitos visuais.
> * Projéteis.
> * Remoção de unidades.
> * Gestão de memória.
> * Eventos de morte, acerto e reação.
> * Atualizações do HUD.
>
> Avalie pooling, processamento em lote, atualizações escalonadas e soluções compatíveis.
> Evite cálculos desnecessários para cada unidade em todos os quadros.
> Evite referências inválidas, processamento duplicado, vazamentos e ciclos de criação de invocações.
> Não coloque novamente todo o sistema dentro do `EnemyManager`.
> Separe responsabilidades quando isso trouxer benefícios reais.
> Mantenha compatibilidade com:
>
> * Godot 4.7.2.
> * GDScript.
> * Compatibility Renderer.
> * Exportação Web.
> * Ausência de threads no build Web.
> * Navegadores mobile e desktop.
>
> Não converta o projeto 3D isométrico em jogo 2D.
> Não adicione dependências pagas, APIs pagas ou serviços externos obrigatórios.
> 17. TESTES E BALANCEAMENTO
> Não considere uma funcionalidade pronta apenas porque o jogo abriu.
> Crie testes específicos e valide integração com sistemas antigos.
> Testes de invocação
> Inclua:
>
> * Criação e remoção.
> * Limite máximo.
> * Duração.
> * Alvos.
> * Comportamentos.
> * Ataques.
> * Morte e limpeza.
> * Recuperação e consumo de almas.
> * Evoluções.
> * Sinergias.
> * Interações elementais.
> * Equipamentos.
> * Relíquias.
> * Baús.
> * Chefes.
> * Recompensas.
> * Save e carregamento.
> * Migração, quando necessária.
>
> Matriz de compatibilidade
> Teste as interações relevantes com as 12 classes e 36 subclasses.
> Não faça uma expansão que funcione apenas com uma única classe.
> Testes de partida
> Mantenha smoke tests completos.
> Inclua simulações prolongadas de cinco minutos e cenários com grande quantidade de unidades simultâneas.
> Compare o balanceamento entre versão anterior e nova usando o mesmo plano e as mesmas sementes sempre que possível.
> Avalie:
>
> * Dano causado.
> * Dano recebido.
> * Sobrevivência.
> * Eficiência das invocações.
> * Tempo para derrotar chefes.
> * Recursos.
> * Frequência de habilidades.
> * Evolução das builds.
> * Estratégias dominantes.
>
> Uma build pode ser forte, mas não deve tornar todas as demais inúteis.
> Não ajuste números apenas para fazer os testes passarem.
> Navegador
> Execute Playwright na build de QA e produção, em computador e perfis mobile emulados, retrato e paisagem.
> Confira HUD, menus, escolhas, baús, partidas, resultados e novas mecânicas.
> Emulação não é teste em aparelho físico.
> O teste humano em celular físico continua adiado pelo proprietário e não deve bloquear a conclusão.
> 18. DOCUMENTAÇÃO PERMANENTE DAS INSPIRAÇÕES
> Além dos estudos desta etapa, estabeleça a referência permanente.
> Atualize:
> `docs/design/REFERENCIAS_DE_INSPIRACAO.md`
> Deve conter:
>
> * As cinco referências.
> * Links das wikis e fontes complementares.
> * Categorias importantes.
> * Princípios de design.
> * Regras de consulta.
> * Cuidados com direitos autorais.
>
> `README.md`
> Crie uma seção visível chamada Referências de inspiração.
> Deixe claro que elas integram a filosofia de desenvolvimento do jogo.
> Wiki oficial
> Crie uma página de referência dentro da área de desenvolvimento, com links, objetivos e princípios.
> Inclua um acesso claro a partir do painel de desenvolvimento.
> Documento Mestre
> Registre as referências e suas relações com os sistemas de Eudora.
> Instruções de IA
> Atualize `AGENTS.md`, `CLAUDE.md` e os documentos de continuidade apropriados.
> Toda IA que assumir o projeto deverá ser instruída a consultar as referências antes de planejar uma nova etapa de gameplay.
> Continuidade para ChatGPT
> O estudo comparativo e a documentação das referências precisam ser mantidos no repositório, com links permanentes, para permitir consultas futuras pelo ChatGPT e por outras IAs.
> Não deixe essas informações somente na memória desta sessão.
> 19. DOCUMENTAÇÃO DA VERSÃO 0.9-ALPHA
> Atualize toda documentação afetada pela entrega:
>
> * `README.md`.
> * `docs/CHANGELOG.md`.
> * `docs/ROADMAP.md`.
> * `docs/TECNICO.md`.
> * `docs/IA/CONTINUIDADE.md`.
> * Documento Mestre de Sistemas.
> * Catálogos de dados.
> * Decisões técnicas necessárias.
> * Relatório técnico.
> * Estudo comparativo de referências.
> * Wiki de personagens.
> * Wiki de armas.
> * Wiki de habilidades.
> * Wiki de combate.
> * Wiki de itens.
> * Wiki de inimigos.
> * Wiki de chefes.
> * Wiki de biomas.
> * Wiki de progressão.
> * Wiki de desenvolvimento.
> * Histórico de versões.
> * Histórico de prompts.
>
> Atualize metadados e arquivos de configuração do site quando apropriado.
> Inspecione o gerador da Wiki antes de criar páginas. Não altere os arquivos gerados em vez de suas fontes.
> Não apague conteúdo anterior nem substitua documentos inteiros sem necessidade.
> Preserve o histórico das versões.
> README, Wiki, changelog e continuidade precisam apresentar informações coerentes.
> Regra de publicação
> Enquanto a 0.9-alpha estiver em desenvolvimento, a versão oficial continua sendo 0.8-alpha.
> A candidata deve ser identificada como `EM_DESENVOLVIMENTO` ou estado equivalente.
> Só marque 0.9-alpha como `PUBLICADO` depois de:
>
> 1. PR integrado à main pelo proprietário.
> 2. Workflow de publicação concluído com sucesso.
> 3. Jogo e Wiki publicados e verificados.
>
> Não antecipe a publicação nos metadados.
> 20. UTILIZE SUA CAPACIDADE MÁXIMA
> Trabalhe como uma equipe completa de desenvolvimento.
> Quando houver suporte, utilize subagentes especializados para tarefas independentes:
>
> * Arquitetura e auditoria técnica.
> * Pesquisa das wikis e referências.
> * Design de gameplay e builds.
> * Necromancia e invocações.
> * Classes, armas e sinergias.
> * Equipamentos e recompensas.
> * Inimigos, chefes e biomas.
> * Testes e balanceamento.
> * Interface e experiência mobile.
> * Documentação e Wiki.
> * Revisão de código e regressões.
>
> Distribua tarefas em paralelo quando for realmente útil.
> Evite que diferentes agentes modifiquem os mesmos arquivos simultaneamente.
> Faça revisão crítica do trabalho dos agentes. Não aceite código só porque um subagente afirmou que terminou.
> Utilize recursos de planejamento, análise, pesquisa, execução de testes, revisão e depuração disponíveis.
> Aproveite as ferramentas do repositório antes de criar outras.
> Se encontrar uma solução melhor do que a proposta, implemente-a quando respeitar a identidade, a arquitetura e as regras do projeto.
> Não desperdice a sessão apenas criando documentos, planos ou listas de tarefas.
> O resultado principal precisa ser um jogo mais completo e mais divertido.
> 21. REGRAS DE DESENVOLVIMENTO E SEGURANÇA
>
> 1. Nunca trabalhe diretamente na branch `main`.
> 2. Crie branch própria a partir da `main` atualizada.
> 3. Não faça merge.
> 4. Não altere saves existentes sem migração segura.
> 5. Não remova funcionalidades antigas para facilitar a implementação.
> 6. Não substitua sistemas existentes sem demonstrar necessidade.
> 7. Não crie conteúdo fictício apenas para aumentar contagens.
> 8. Não deixe funcionalidades parcialmente conectadas.
> 9. Não introduza dependências pagas.
> 10. Não adicione APIs ou serviços pagos.
> 11. Não invente resultados de testes.
> 12. Não declare implementado algo que esteja apenas no catálogo.
> 13. Não declare testado algo cujos testes não foram executados.
> 14. Não marque a versão como publicada antes do deploy.
> 15. Não ignore falhas de regressão.
> 16. Preserve save, exportação Web e desempenho mobile.
> 17. Mantenha prévias por Pull Request.
> 18. Evite disparar Actions desnecessariamente.
> 19. Respeite licenças de recursos externos.
> 20. Mantenha a documentação atualizada.
> 21. Não copie nomes, descrições, arte, ícones, textos, personagens, mapas ou conteúdo protegido das referências.
> 22. Registre as fontes usadas na pesquisa.
> 23. Registre divergências e limitações de acesso.
> 24. Não confunda número de entradas de Wiki com número de sistemas ou conteúdos realmente distintos.
>
> A autorização para implementar esta etapa não representa aprovação definitiva de cada mecânica experimental.
> Mantenha os estados `PROPOSTO_NAO_APROVADO`, `APROVADO`, `REJEITADO` e `SUBSTITUÍDO` conforme o Documento Mestre.
> O proprietário avaliará a prévia antes de decidir sobre a aprovação final.
> 22. ENTREGA OBRIGATÓRIA
> Ao concluir:
>
> 1. Jogo funcional na branch da nova etapa.
> 2. Necromancia com funcionamento real e builds variadas.
> 3. Invocações com comportamentos distintos.
> 4. Classes, armas, habilidades, relíquias e sinergias integradas.
> 5. Expansão concreta de inimigos, chefes e mundo.
> 6. Pelo menos um novo bioma jogável e integrado.
> 7. Sistemas antigos funcionando.
> 8. Save protegido.
> 9. Interface adaptada a mobile e desktop.
> 10. Testes executados e resultados documentados.
> 11. README com referências permanentes.
> 12. Wiki com referências e links para as wikis de origem.
> 13. Documento Mestre e continuidade atualizados.
> 14. Estudo comparativo com inventário quantitativo e análise de mecânicas.
> 15. Histórico de prompts atualizado com esta solicitação integral.
> 16. Prévia jogável disponível pelo Pull Request.
> 17. Relatório técnico completo.
>
> Crie um Pull Request direcionado à `main`.
> O PR deverá apresentar:
>
> * Objetivo.
> * Resumo das mudanças.
> * Funcionalidades implementadas.
> * Arquitetura e dados alterados.
> * Novos conteúdos.
> * Pesquisa realizada nas referências.
> * Principais oportunidades identificadas.
> * Alterações no save.
> * Resultados reais dos testes.
> * Limitações conhecidas.
> * Comparação de balanceamento.
> * Link da prévia jogável.
> * Link da Wiki da prévia.
> * Arquivos e sistemas principais modificados.
>
> Não faça merge.
> 23. CRITÉRIO FINAL DE QUALIDADE
> Não considere esta etapa concluída se o resultado for apenas:
>
> * Alguns esqueletos que seguem o jogador.
> * Uma habilidade nova.
> * Uma arma nova.
> * Um chefe com mais vida.
> * Um bioma que apenas muda a cor do cenário.
> * Itens que apenas aumentam dano.
> * Documentação sem implementação correspondente.
> * Uma pesquisa superficial que apenas lista links.
>
> Quero uma expansão coerente, conectando sistemas e criando novas possibilidades de gameplay.
> Quero que o jogador possa iniciar uma partida e descobrir construções diferentes, testar combinações, criar estratégias, obter recompensas relevantes e perceber que o jogo ganhou profundidade.
> Quero que a necromancia tenha identidade própria, que as outras classes ganhem novas possibilidades, que o arsenal evolua, que os itens tenham mais personalidade e que o mundo continue crescendo.
> Quero que a pesquisa das referências ajude a identificar oportunidades que talvez ainda não tenhamos imaginado.
> Não limite a criatividade ao conteúdo já listado.
> Faça uma entrega ambiciosa, integrada, testável e jogável.
> Comece atualizando a `main`, pesquise as referências, faça a auditoria, crie a branch da 0.9-alpha e avance até abrir o Pull Request com a prévia funcionando.
> Não pare no planejamento. Implemente a etapa.

- **Mensagem posterior na mesma conversa:** "Continue de onde parou" (enviada depois de uma reinicialização da sessão).
- **Resultado:**
  - relatório em `docs/versoes/0.9-alpha/RELATORIO.md`;
  - pesquisa em `docs/versoes/0.9-alpha/ESTUDO_COMPARATIVO_REFERENCIAS.md`;
  - referências permanentes em `docs/design/REFERENCIAS_DE_INSPIRACAO.md`.
