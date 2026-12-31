class_name Source
extends Node2D
## Fonte de valor: um clique liga e desliga. Tem três pinos de saída iguais.

const OUTLINE := preload("res://assets/sprites/fonteContorno.png")
const RADIUS := 17.0

@export var letter := "A"

var value := false


func toggle() -> void:
	value = not value
	queue_redraw()


func output_offsets() -> Array[Vector2]:
	return [Vector2(32, -16), Vector2(32, 0), Vector2(32, 16)]


func _draw() -> void:
	if value:
		draw_circle(Vector2.ZERO, 15.5, Grid.RED, true, -1.0, true)
	var size := Vector2.ONE * RADIUS * 2.0
	draw_texture_rect(OUTLINE, Rect2(-size / 2.0, size), false)
	for pin in output_offsets():
		var start := 16.0 if pin.y == 0 else 0.0
		# Os pinos de cima e de baixo saem da borda do círculo.
		if pin.y != 0:
			start = sqrt(15.5 * 15.5 - 15.0 * 15.0)
		draw_line(Vector2(start, pin.y), pin, Grid.WHITE, 2.0, true)
		draw_circle(pin, 2.6, Grid.WHITE, true, -1.0, true)
	Grid.draw_centered(self, letter, Vector2.ZERO, 22)
