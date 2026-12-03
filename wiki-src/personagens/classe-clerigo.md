---
titulo: Classe: Clérigo
resumo: Sustentação e dano sagrado. Sobrevive por desgaste e cura com a luz.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 31
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: disponível na versão oficial 0.5-alpha e coberto por testes automáticos (`tests/suites/`). A publicação não representa aprovação de design; as novas mecânicas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Valores de equilíbrio são provisórios.

Guardião da chama clara do Eco. Cura, protege e pune quem se aproxima.

| Campo | Valor |
|---|---|
| Papel | Sustentação e dano sagrado |
| Estilo | Sobrevive por desgaste e cura com a luz. |
| Elementos | Luz, Água |
| Atributos | +0,8 de regeneração (vida/s); +12% de dano de Luz; +10 de escudo |
| Arma inicial | Aura sagrada |
| Armas afins | Aura sagrada, Raio de luz, Julgamento, Égide sagrada, Espírito de luz, Maré crescente |
| Passiva | **Graça**: Recupera 3 de vida a cada 25 abates. |
| Desbloqueio | livre desde o início |

**Efeitos da classe:**

- {"tipo": "a_cada_abates", "n": 25, "cura": 3}

**Sinergias:**

- Luz + Sombra: Eclipse.
- Escudo e regeneração com relíquias defensivas.

## Subclasses

### Sacerdote da Luz

A luz cura mais e o escudo se recompõe mais forte.

- Estilo: Cura e escudo
- Elementos: Luz
- Atributos: +1 de regeneração (vida/s); +25 de escudo
- Arma de assinatura: Espírito de luz
- Desbloqueio: livre
- Efeito: Ao receber dano: , onda de Luz de 20 em 2,6 m.
- Sinergia: Égide sagrada.

### Exorcista

Golpes de luz amaldiçoam menos e punem mais.

- Estilo: Purificação ofensiva
- Elementos: Luz, Sombra
- Atributos: +30% de dano de Luz; +25% de dano das reações
- Arma de assinatura: Julgamento
- Desbloqueio: maestria 2 em Clérigo
- Efeito: Ao acertar: 12% de chance de aplicar Vulnerável.
- Sinergia: Eclipse com armas de Sombra.

### Oráculo

Vê o caminho das recompensas: mais sorte e mais experiência.

- Estilo: Sorte e visão
- Elementos: Luz, Arcano
- Atributos: +30% de sorte; +15% de experiência; +5% de chance de crítico
- Arma de assinatura: Feixe arcano
- Desbloqueio: maestria 4 em Clérigo
- Sinergia: Baús melhores com sorte.

## Nota de equilíbrio

Dano menor; o ganho está em sobreviver ao chefe. (vida relativa planejada: 1×).
