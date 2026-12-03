---
titulo: Classe: Paladino
resumo: Tanque sagrado. Protege e pune com luz e escudo.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 36
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: disponível na versão oficial 0.5-alpha e coberto por testes automáticos (`tests/suites/`). A publicação não representa aprovação de design; as novas mecânicas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Valores de equilíbrio são provisórios.

Juramentado da Vigília. Combina armadura pesada com fé.

| Campo | Valor |
|---|---|
| Papel | Tanque sagrado |
| Estilo | Protege e pune com luz e escudo. |
| Elementos | Luz, Físico |
| Atributos | +2 de armadura; +20 de escudo; +10% de dano de Luz |
| Arma inicial | Raio de luz |
| Armas afins | Raio de luz, Égide sagrada, Aura sagrada, Julgamento, Espada rúnica, Martelo sísmico |
| Passiva | **Juramento**: Ao receber dano, solta luz ao redor (recarga de 3 s). |
| Desbloqueio | 90 Ecos no menu |

**Efeitos da classe:**

- Ao receber dano: , onda de Luz de 14 em 2,4 m.

**Sinergias:**

- Escudo + espinhos.
- Eclipse.

## Subclasses

### Inquisidor

Luz que expõe e queima os amaldiçoados.

- Estilo: Punição
- Elementos: Luz, Fogo
- Atributos: +25% de dano de Luz; +10% de dano de Fogo
- Arma de assinatura: Julgamento
- Desbloqueio: livre
- Efeito: Ao acertar: 10% de chance de aplicar Vulnerável.
- Sinergia: Eclipse.

### Bastião Sagrado

Escudo enorme e redução de dano.

- Estilo: Fortaleza
- Elementos: Luz, Terra
- Atributos: +40 de escudo; +10% de redução de dano
- Arma de assinatura: Muralha de pedra
- Desbloqueio: maestria 2 em Paladino
- Sinergia: Égide.

### Cruzado

Ataca com lâmina e luz, ganhando vida a cada abate.

- Estilo: Avanço
- Elementos: Físico, Luz
- Atributos: +12% de dano; +6% de velocidade
- Arma de assinatura: Espada rúnica
- Desbloqueio: maestria 4 em Paladino
- Efeito: {"tipo": "a_cada_abates", "n": 20, "cura": 5}
- Sinergia: Espinhos.

## Nota de equilíbrio

Defesa alta; dano apoiado em luz. (vida relativa planejada: 1,15×).
