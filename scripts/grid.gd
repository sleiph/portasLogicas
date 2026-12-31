class_name Grid
## Medidas e cores compartilhadas pelo circuito.

## Lado de um quadrado da grade, em pixels. Tudo se encaixa em múltiplos disso.
const CELL := 16.0

const WHITE := Color.WHITE
const RED := Color("d23c32")

const FONT := preload("res://assets/fonts/FiraCode-Regular.ttf")


static func snap(point: Vector2) -> Vector2:
	return point.snapped(Vector2(CELL, CELL))


static func cell(point: Vector2) -> Vector2i:
	return Vector2i((point / CELL).round())


## Escreve o texto centralizado em `center`.
static func draw_centered(item: CanvasItem, text: String, center: Vector2, size: int) -> void:
	var box := FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size)
	var baseline := (FONT.get_ascent(size) - FONT.get_descent(size)) / 2.0
	item.draw_string(FONT, center + Vector2(-box.x / 2.0, baseline), text,
			HORIZONTAL_ALIGNMENT_LEFT, -1, size)
