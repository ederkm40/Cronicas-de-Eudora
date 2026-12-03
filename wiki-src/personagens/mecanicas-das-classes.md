---
titulo: Mecânicas das classes
resumo: Recurso, habilidade e especializações das 12 classes (0.6-alpha).
estado: TESTADO
versao: 0.6-alpha
ordem: 22
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{TESTADO}**: novidade da **0.6-alpha**, implementada e coberta por testes automáticos. Ainda **não está publicada no site oficial**: aparece só na prévia do Pull Request. Valores de equilíbrio são provisórios.

Com classe, a partida ganha um **recurso** próprio (o medidor ao lado da esquiva). Ele enche com o que a classe faz de melhor: abates, reações elementais, esquivas, dano recebido, acertos, andar ou ficar parado. Cheio, a **habilidade da classe** dispara sozinha, sem botão (o Cavaleiro e outras classes de investida guardam a carga para a próxima esquiva). Entre dois usos há uma recarga mínima de 10 s. A habilidade fica mais forte nos níveis 1, 6, 12, 18 e 24 (posto 1 a 5), e abater um elite enche metade do recurso.

A **subclasse** escolhida no nível 8 traz uma **especialização**: troca a habilidade, muda o ganho do recurso ou acrescenta efeitos com gatilho (ao abater, ao reagir, ao esquivar, ao receber dano) e posturas (bônus parado ou em movimento). As habilidades usam os mesmos comportamentos das armas: nova, zona, cadeia, barreira, invocação temporária, transformação e outros. Sem classe, nada disso existe: a partida é a original.

Testes: `tests/suites/identidade_das_classes.gd`.

| Classe | Recurso | Enche com | Habilidade | Disparo | Especializações |
|---|---|---|---|---|---|
| [[personagens/classe-mago\|Mago]] | Sobrecarga | reação elemental, abate | Ruptura arcana | automático | Chuva de cinzas; Inverno eterno; Tempestade viva |
| [[personagens/classe-clerigo\|Clérigo]] | Fé | abate, dano recebido (por ponto) | Bênção | automático | Santuário; Exorcismo; Presságio |
| [[personagens/classe-assassino\|Assassino]] | Combo | esquiva, abate | Golpe das sombras | esquiva | Dança das lâminas; Nuvem tóxica; Sentença |
| [[personagens/classe-arqueiro\|Arqueiro]] | Foco | por segundo parado, abate, esquiva | Saraivada | automático | Tiro em movimento; Tiro certeiro; Matilha |
| [[personagens/classe-guerreiro\|Guerreiro]] | Fúria | acerto, dano recebido (por ponto), abate | Golpe giratório | automático | Frenesi; Muralha; Runa explosiva |
| [[personagens/classe-necromante\|Necromante]] | Almas | abate | Exército dos mortos | automático | Legião; Ceifa; Filactério |
| [[personagens/classe-paladino\|Paladino]] | Juramento | dano recebido (por ponto), abate | Consagração | automático | Julgamento; Bastião; Carga do cruzado |
| [[personagens/classe-engenheiro\|Engenheiro]] | Sucata | abate, dano recebido (por ponto) | Torre de emergência | automático | Criotorre; Campo minado; Bobina de Tesla |
| [[personagens/classe-monge\|Monge]] | Chi | esquiva, por segundo andando | Rajada de golpes | esquiva | Punho da maré; Equilíbrio interior; Passo espiritual |
| [[personagens/classe-barbaro\|Bárbaro]] | Sede | abate, dano recebido (por ponto) | Fúria | automático | Fúria sem fim; Garras; Terremoto |
| [[personagens/classe-cavaleiro\|Cavaleiro]] | Ímpeto | por segundo andando, abate | Investida | esquiva | Muro de escudos; Carga espectral; Ninhada |
| [[personagens/classe-druida\|Druida]] | Ciclo | abate, por segundo | Fúria da terra | automático | Casca de árvore; Forma do urso; Olho do furacão |
