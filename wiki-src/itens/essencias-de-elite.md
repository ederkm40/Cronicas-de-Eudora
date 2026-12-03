---
titulo: Baú de elite e essências
resumo: A recompensa dos elites nas partidas com classe (0.6-alpha).
estado: TESTADO
versao: 0.6-alpha
ordem: 15
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{TESTADO}**: novidade da **0.6-alpha**, implementada e coberta por testes automáticos. Ainda **não está publicada no site oficial**: aparece só na prévia do Pull Request. Valores de equilíbrio são provisórios.

Nas partidas **com classe**, todo elite abatido deixa um **baú de elite** no lugar onde morreu (sem classe, o elite dá só a recompensa original: orbes e cura). O baú abre ao encostar e oferece **três escolhas de natureza diferente**, para a decisão ter peso:

1. uma **essência** do tipo do elite (ou, se as essências desse tipo já foram pegas ou os 3 espaços estão cheios, o **Eco da elite**: dispara na hora a habilidade da classe);
2. **+1 nível** numa arma que o jogador já tem;
3. um **equipamento persistente**.

A raridade do baú segue o risco: **raro** nas dificuldades comuns e **épico** quando o multiplicador de recompensa da dificuldade é 1,3 ou mais. Abater o elite também enche metade do recurso da classe.

Cabem **3 essências** por partida, cada uma só uma vez. Três essências ativam a sinergia **Caçador de elites** ([[progressao/sinergias|sinergias]]). Testes: `tests/suites/builds_e_recompensas.gd`.

| Essência | Elite | Atributos | Efeitos | Descrição |
|---|---|---|---|---|
| Essência da pressa | veloz | +10% de velocidade; +6% de cadência | — | Velocidade e cadência maiores. |
| Essência do relâmpago | veloz | +4% de chance de esquiva | Ao esquivar, no máximo a cada 0,6 s: **Relâmpago** — Nova (explosão ao redor) de Raio — dano 30, raio (m) 2,6 — aplica Eletrizado (100%). | Esquiva mais e cada esquiva solta um raio em volta. |
| Essência da couraça | blindado | +4 de armadura; +4% de redução de dano | — | Armadura e redução de dano. |
| Essência do espinho | blindado | +0,6 de espinhos (dano); +20 de escudo | — | Espinhos e escudo: quem encosta se fere. |
| Essência da colmeia | gerador | +1 de invocações; +10% de duração | — | Um companheiro a mais em cada invocação, torre e armadilha; tudo dura mais. |
| Essência do eco | gerador | +10% de experiência | Recurso da classe: +0,3 por abate. | Mais experiência, e abates enchem o recurso da classe mais rápido. |
