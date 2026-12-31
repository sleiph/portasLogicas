extends Node2D
## Fundo quadriculado e barra de ferramentas.

const GRID_COLOR := Color("4650be")
const TOOLBAR_COLOR := Color("2a2a2a")
const TOOLBAR_TOP := 512.0


func _draw() -> void:
	var size := get_viewport_rect().size
	for x in range(0, int(size.x) + 1, int(Grid.CELL)):
		draw_line(Vector2(x, 0), Vector2(x, TOOLBAR_TOP), GRID_COLOR, 1.0)
	for y in range(0, int(TOOLBAR_TOP), int(Grid.CELL)):
		draw_line(Vector2(0, y), Vector2(size.x, y), GRID_COLOR, 1.0)
	draw_rect(Rect2(0, TOOLBAR_TOP, size.x, size.y - TOOLBAR_TOP), TOOLBAR_COLOR)
