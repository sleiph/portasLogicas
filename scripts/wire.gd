class_name Wire
extends Node2D
## Conector com duas pontas livres, desenhado em ângulos retos.
## As pontas são guardadas em coordenadas da tela; o nó fica na origem.

@export var start := Vector2.ZERO
@export var end := Vector2(64, 0)

var invalid := false


func get_end(index: int) -> Vector2:
	return start if index == 0 else end


func set_end(index: int, point: Vector2) -> void:
	if index == 0:
		start = point
	else:
		end = point
	queue_redraw()


func move_to(center: Vector2) -> void:
	var offset := center - (start + end) / 2.0
	start += offset
	end += offset
	queue_redraw()


## Área usada para pegar o conector inteiro (só na barra de ferramentas).
func body() -> Rect2:
	return Rect2(start, Vector2.ZERO).expand(end).grow(9)


## Se o ponto está em cima de algum trecho do conector.
func touches(point: Vector2) -> bool:
	var points := path()
	for i in points.size() - 1:
		var closest := Geometry2D.get_closest_point_to_segment(point, points[i], points[i + 1])
		if closest.distance_to(point) <= 6.0:
			return true
	return false


func path() -> PackedVector2Array:
	var middle := snappedf((start.x + end.x) / 2.0, Grid.CELL)
	return PackedVector2Array([start, Vector2(middle, start.y), Vector2(middle, end.y), end])


func _draw() -> void:
	var color := Grid.RED if invalid else Grid.WHITE
	var points := path()
	for i in points.size() - 1:
		if not points[i].is_equal_approx(points[i + 1]):
			draw_line(points[i], points[i + 1], color, 2.5, true)
	for point in [start, end]:
		draw_circle(point, 2.8, color, true, -1.0, true)
