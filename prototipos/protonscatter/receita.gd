class_name ReceitaNecropole
extends RefCounted
## A mesma receita de cenário para os dois métodos (ProtonScatter e alternativa própria):
## área, áreas proibidas e grupos de peças. Mudou aqui, muda nos dois.

## Área quadrada de demonstração (metros), centrada na origem.
const LADO := 48.0
## Clareira central (o lugar do combate): nada nasce aqui.
const CLAREIRA_RAIO := 6.0
## Caminho que corta a área no eixo Z (largura em metros): nada nasce aqui.
const CAMINHO_LARGURA := 3.0

## Grupos. "poisson" = espaçamento mínimo entre peças (`raio`); "aleatorio" = `quantidade` pontos.
## `pecas`: peça -> proporção. `escala`: variação extra (0,3 = até 30% maior).
const GRUPOS := [
	{
		"nome": "grandes",
		"metodo": "poisson",
		"raio": 1.7,
		"escala": 0.35,
		"pecas": {"lapide": 34, "cruz": 12, "pedra": 14, "arvore_morta": 6, "coluna_quebrada": 4},
	},
	{
		"nome": "detalhes",
		"metodo": "aleatorio",
		"quantidade": 420,
		"escala": 0.5,
		"pecas": {"grama_seca": 60, "ossos": 22, "vela": 8, "pedra": 10},
	},
]


static func area() -> Rect2:
	return Rect2(-LADO / 2.0, -LADO / 2.0, LADO, LADO)


## A posição (no chão) está numa área proibida?
static func proibido(p: Vector2) -> bool:
	if p.length() < CLAREIRA_RAIO:
		return true
	return absf(p.x) < CAMINHO_LARGURA / 2.0
