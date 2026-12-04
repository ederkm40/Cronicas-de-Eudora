class_name UiLayout
extends RefCounted
## Escolhe o arranjo da interface pelo tamanho real da tela (0.7-alpha): celular em pé,
## celular deitado, tablet e computador. A tela base do projeto é 720×1280 (em pé) com
## `stretch = canvas_items` e `aspect = expand`.
##
## O problema que isto resolve: com só o "expand", a tela deitada de um celular (915×412)
## vira uma área lógica de 2843×1280, e um texto de 34 fica com 11 pixels de verdade. Aqui a
## escala do conteúdo (`content_scale_factor`) é ajustada para a altura lógica da tela deitada
## ficar perto de `LANDSCAPE_HEIGHT` (celular) ou `WIDE_HEIGHT` (tablet e computador). Em pé,
## a largura lógica continua 720. Por cima disso vale a escala da interface escolhida pelo
## jogador (GameSettings "escala_interface").
##
## A área segura (entalhe, barra de navegação) vem do sistema quando existe; no navegador, o
## próprio navegador já mantém a página fora do entalhe (a página não usa viewport-fit=cover),
## então ela costuma ser zero. Há sempre uma margem mínima (`MIN_MARGIN`).

enum Mode { PHONE_PORTRAIT, PHONE_LANDSCAPE, TABLET, DESKTOP }

const BASE := Vector2(720, 1280)
const PHONE_SHORT_SIDE := 600.0  ## Lado curto (em pixels CSS) abaixo disto é celular.
const LANDSCAPE_HEIGHT := 720.0  ## Altura lógica do celular deitado.
const WIDE_HEIGHT := 860.0  ## Altura lógica do tablet e do computador deitados.
const MIN_MARGIN := 16.0
## Em pé, no celular, a largura lógica é 1,55 × a largura em pixels CSS, entre estes limites:
## numa tela de 320 a interface usa 560 de largura lógica (e não 720), e o texto de 20 fica
## com 11 pixels de verdade em vez de 9.
const PORTRAIT_WIDTH_PER_CSS := 1.55
const PORTRAIT_MIN_WIDTH := 560.0
const MODE_NAMES := ["celular_retrato", "celular_paisagem", "tablet", "computador"]


## Modo para uma tela de `css` pixels (tamanho da janela dividido pela densidade).
static func mode_for(css: Vector2, touch: bool = true) -> Mode:
	var short := minf(css.x, css.y)
	var landscape := css.x > css.y * 1.05
	if short < PHONE_SHORT_SIDE:
		return Mode.PHONE_LANDSCAPE if landscape else Mode.PHONE_PORTRAIT
	if landscape and not touch:
		return Mode.DESKTOP
	return Mode.TABLET


static func is_landscape(mode: Mode) -> bool:
	return mode == Mode.PHONE_LANDSCAPE or mode == Mode.DESKTOP


## Fator da escala de conteúdo para uma janela de `window` pixels (de verdade). Com 1,0 a
## tela em pé fica com 720 de largura lógica. `user_scale` é a escolha do jogador.
static func content_factor(
	window: Vector2, user_scale: float = 1.0, mode: Mode = Mode.PHONE_PORTRAIT, dpi: float = 1.0
) -> float:
	if window.x <= 0.0 or window.y <= 0.0:
		return user_scale
	var base_scale := minf(window.x / BASE.x, window.y / BASE.y)
	var factor := 1.0
	if window.x > window.y * 1.05:
		var target := LANDSCAPE_HEIGHT if mode == Mode.PHONE_LANDSCAPE else WIDE_HEIGHT
		# Altura lógica sem ajuste: window.y / base_scale. Queremos `target`.
		factor = (window.y / base_scale) / target
	elif mode == Mode.PHONE_PORTRAIT:
		var css_width := window.x / maxf(dpi, 0.1)
		var target := clampf(css_width * PORTRAIT_WIDTH_PER_CSS, PORTRAIT_MIN_WIDTH, BASE.x)
		factor = (window.x / base_scale) / target
	return maxf(0.5, factor * user_scale)


## Tamanho lógico (o que os Controls enxergam) de uma janela com o fator dado.
static func logical_size(window: Vector2, factor: float) -> Vector2:
	var base_scale := minf(window.x / BASE.x, window.y / BASE.y) * factor
	return window / maxf(base_scale, 0.0001)


## Aplica a escala à janela principal. Retorna o fator usado. `min_width` garante uma largura
## lógica mínima em pé (o menu, com colunas de 600, pede 640).
static func apply(window: Window, user_scale: float = 1.0, min_width: float = 0.0) -> float:
	if window == null:
		return 1.0
	var size := Vector2(window.size)
	var factor := content_factor(size, user_scale, current_mode(window), screen_density())
	var logical := logical_size(size, factor)
	if min_width > 0.0 and logical.x < min_width:
		factor *= logical.x / min_width
	if not is_equal_approx(window.content_scale_factor, factor):
		window.content_scale_factor = factor
	return factor


## Pixels de verdade por pixel CSS (1 sem tela, nos testes).
static func screen_density() -> float:
	if DisplayServer.get_name() == "headless":
		return 1.0
	return maxf(1.0, DisplayServer.screen_get_scale())


## Modo da janela principal agora.
static func current_mode(window: Window) -> Mode:
	var css := Vector2(window.size) / screen_density() if window else BASE
	return mode_for(css, DisplayServer.is_touchscreen_available())


## Margens seguras em unidades lógicas: [esquerda, cima, direita, baixo].
static func safe_margins(window: Window) -> Array[float]:
	var out: Array[float] = [MIN_MARGIN, MIN_MARGIN, MIN_MARGIN, MIN_MARGIN]
	# Só celulares nativos informam entalhe e barras; no computador a "área segura" do
	# sistema desconta a barra de tarefas, o que não tem a ver com a janela do jogo.
	if window == null or not (OS.has_feature("android") or OS.has_feature("ios")):
		return out
	var screen := Vector2(DisplayServer.screen_get_size())
	var safe := DisplayServer.get_display_safe_area()
	if safe.size.x <= 0 or safe.size.y <= 0 or screen.x <= 0.0:
		return out
	var logical := window.get_visible_rect().size
	var to_logical := logical.x / maxf(1.0, float(window.size.x))
	var insets := [
		safe.position.x,
		safe.position.y,
		screen.x - safe.end.x,
		screen.y - safe.end.y,
	]
	for i in 4:
		out[i] = maxf(MIN_MARGIN, float(insets[i]) * to_logical + MIN_MARGIN * 0.5)
	return out
