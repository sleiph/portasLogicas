class_name Gate
extends Node2D
## Uma porta lógica: sabe calcular o próprio valor e se desenhar.

const AND_OUTLINE := preload("res://assets/sprites/pandContorno.png")
const AND_FILL := preload("res://assets/sprites/pandPreenchimento.png")
const OR_OUTLINE := preload("res://assets/sprites/porContorno.png")
const OR_FILL := preload("res://assets/sprites/porPreenchimento.png")
const NOT_OUTLINE := preload("res://assets/sprites/pnot.png")
const NOT_FILL := preload("res://assets/sprites/pnotPreenchimento.png")
const XOR_CURVE := preload("res://assets/sprites/x.png")
const BUBBLE_OUTLINE := preload("res://assets/sprites/nContorno.png")
const BUBBLE_FILL := preload("res://assets/sprites/nPreenchimento.png")

## Os sprites foram feitos a 100 px por unidade, e a tela usa 64.
const SPRITE_SCALE := 0.5 * 0.64

const SYMBOLS := {
	"NOT": "!", "AND": ".", "OR": "+", "XOR": "⊕",
	"NAND": ".", "NOR": "+", "XNOR": "⊕",
}

@export_enum("NOT", "AND", "OR", "XOR", "NAND", "NOR", "XNOR") var kind := "AND"

var value := false
var formula := ""
var show_formula := true
## Verdadeiro enquanto é arrastada para um lugar onde não pode ficar.
var invalid := false


func is_negated() -> bool:
	return kind in ["NOT", "NAND", "NOR", "XNOR"]


func compute(inputs: Array[bool]) -> bool:
	match kind:
		"NOT":
			return not inputs[0]
		"AND":
			return inputs[0] and inputs[1]
		"OR":
			return inputs[0] or inputs[1]
		"XOR":
			return inputs[0] != inputs[1]
		"NAND":
			return not (inputs[0] and inputs[1])
		"NOR":
			return not (inputs[0] or inputs[1])
		"XNOR":
			return inputs[0] == inputs[1]
	return false


func compose_formula(inputs: Array[String]) -> String:
	if kind == "NOT":
		return "!" + inputs[0]
	var prefix := "!" if is_negated() else ""
	return "%s(%s%s%s)" % [prefix, inputs[0], SYMBOLS[kind], inputs[1]]


func input_offsets() -> Array[Vector2]:
	if kind == "NOT":
		return [Vector2(-48, 0)]
	return [Vector2(-64, -16), Vector2(-64, 16)]


func output_offset() -> Vector2:
	return Vector2(48 if kind == "NOT" else 64, 0)


## Área ocupada pela porta, usada para cliques e colisões.
func body(at := position) -> Rect2:
	var size := Vector2(102, 38) if kind == "NOT" else Vector2(134, 70)
	return Rect2(at - size / 2.0, size)


func _draw() -> void:
	var line := Grid.RED if invalid else Grid.WHITE
	var output := output_offset()

	# A saída vai primeiro para aparecer "atravessando" a bolinha vazia.
	draw_line(Vector2(19 if kind == "NOT" else 42, 0), output, line, 2.0, true)

	var outline := AND_OUTLINE
	var fill := AND_FILL
	var stub_end := -42.0
	match kind:
		"NOT":
			outline = NOT_OUTLINE
			fill = NOT_FILL
			stub_end = -17.0
		"OR", "NOR", "XOR", "XNOR":
			outline = OR_OUTLINE
			fill = OR_FILL
			stub_end = -33.0

	if value:
		_draw_sprite(fill, Vector2.ZERO, Grid.RED)
	_draw_sprite(outline, Vector2.ZERO, line)
	if kind in ["XOR", "XNOR"]:
		_draw_sprite(XOR_CURVE, Vector2(-45, 0), line)

	for pin in input_offsets():
		draw_line(pin, Vector2(stub_end, pin.y), line, 2.0, true)
		draw_circle(pin, 2.6, Grid.WHITE, true, -1.0, true)
	draw_circle(output, 2.6, Grid.WHITE, true, -1.0, true)

	if is_negated():
		var center := Vector2(22 if kind == "NOT" else 48, 0)
		# A bolinha preenchida mostra a negação "esperando": acende com a saída baixa.
		if not value:
			_draw_sprite(BUBBLE_FILL, center, Grid.RED)
		_draw_sprite(BUBBLE_OUTLINE, center, line)

	if show_formula and not formula.is_empty():
		Grid.draw_centered(self, formula, Vector2(0, -23 if kind == "NOT" else -40), 12)


func _draw_sprite(texture: Texture2D, center: Vector2, color: Color) -> void:
	var size := texture.get_size() * SPRITE_SCALE
	draw_texture_rect(texture, Rect2(center - size / 2.0, size), false, color)
