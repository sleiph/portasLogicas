extends SceneTree
## Testes da cena principal, com eventos de mouse simulados.
## Rodar: godot --headless -s tests/test_main.gd

var _main: Node2D
var _failures := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	_main = load("res://scenes/main.tscn").instantiate()
	root.add_child(_main)
	await process_frame

	_test_placement()
	_test_wiring_and_values()
	_test_all_gates()
	_test_single_wire_per_input()
	_test_latch()
	await _test_menu()
	_test_delete()
	await _test_clear()

	print("OK" if _failures == 0 else "%d falha(s)" % _failures)
	quit(1 if _failures else 0)


func _test_placement() -> void:
	_drag(Vector2(240, 576), Vector2(320, 128))
	_check(_gates().size() == 1, "arrastar da barra cria uma porta")
	_check(_main.get_node("Toolbar/AND").position == Vector2(240, 576), "modelo volta para a barra")
	_drag(Vector2(400, 576), Vector2(330, 140))
	_check(_gates().size() == 1, "não coloca uma porta sobre outra")
	_drag(Vector2(400, 576), Vector2(400, 600))
	_check(_gates().size() == 1, "não coloca uma porta na barra")
	_drag(Vector2(320, 128), Vector2(64, 128))
	_check(_gates()[0].position == Vector2(320, 128), "mover para as fontes é desfeito")


func _test_wiring_and_values() -> void:
	_add_wire(Vector2(96, 80), Vector2(256, 112))
	_add_wire(Vector2(96, 128), Vector2(256, 144))
	var gate: Gate = _gates()[0]
	_check(gate.formula == "(A.B)", "fórmula da AND: " + gate.formula)
	_click(Vector2(64, 80))
	_check(not gate.value, "AND com uma entrada só fica apagada")
	_click(Vector2(64, 128))
	_check(gate.value, "AND com A e B ligadas acende")
	_click(Vector2(64, 128))
	_check(not gate.value, "desligar B apaga a AND")


func _test_all_gates() -> void:
	var expected := {
		"AND": [false, false, false, true], "OR": [false, true, true, true],
		"XOR": [false, true, true, false], "NAND": [true, true, true, false],
		"NOR": [true, false, false, false], "XNOR": [true, false, false, true],
		"NOT": [true, false],
	}
	for kind: String in expected:
		var gate := Gate.new()
		gate.kind = kind
		for row in expected[kind].size():
			var inputs: Array[bool] = [row & 2 > 0, row & 1 > 0]
			if kind == "NOT":
				inputs = [row == 1]
			_check(gate.compute(inputs) == expected[kind][row], "tabela verdade %s linha %d" % [kind, row])
		gate.free()


func _test_single_wire_per_input() -> void:
	_add_wire(Vector2(96, 176), Vector2(256, 112))
	var last: Wire = _main.get_node("Wires").get_children().back()
	_check(last.end == Vector2(240, 128), "segundo conector na mesma entrada é empurrado")


func _test_latch() -> void:
	_clear()
	# Latch SR com duas NOR: S = A, R = B.
	_drag(Vector2(880, 576), Vector2(448, 128))
	_drag(Vector2(880, 576), Vector2(448, 288))
	_add_wire(Vector2(96, 128), Vector2(384, 112))  # R -> NOR de cima
	_add_wire(Vector2(96, 80), Vector2(384, 304))   # S -> NOR de baixo
	_add_wire(Vector2(512, 128), Vector2(384, 272))
	_add_wire(Vector2(512, 288), Vector2(384, 144))
	var q: Gate = _gates()[0]
	_set_source("A", true)
	_set_source("A", false)
	_check(q.value, "latch lembra o set")
	_set_source("B", true)
	_set_source("B", false)
	_check(not q.value, "latch lembra o reset")
	_check(q.formula == "", "circuito realimentado não gera fórmula infinita")


func _test_menu() -> void:
	_click(Vector2(1127, 32))
	_check(_main.get_node("Menu/Quit").visible, "engrenagem mostra os botões")
	await process_frame
	_click(Vector2(1030, 32))
	_check(not _gates()[0].show_formula, "botão de fórmulas esconde as fórmulas")
	_click(Vector2(982, 32))
	_check(_main.get_node("Menu/AboutPanel").visible, "botão @ abre o sobre")
	_click(Vector2(1127, 32))
	_check(not _main.get_node("Menu/AboutPanel").visible, "fechar o menu esconde o sobre")


func _test_delete() -> void:
	_clear()
	_drag(Vector2(240, 576), Vector2(320, 128))
	_add_wire(Vector2(96, 80), Vector2(256, 112))
	_add_wire(Vector2(96, 128), Vector2(256, 144))
	_set_source("A", true)
	_set_source("B", true)
	var gate: Gate = _gates()[0]

	_right_click(Vector2(64, 80))
	_right_click(Vector2(240, 576))
	_right_click(Vector2(700, 300))
	_check(_gates().size() == 1 and _wires().size() == 2, "fonte, barra e vazio não apagam nada")

	# No meio do trecho, longe das pontas.
	_right_click(Vector2(128, 80))
	_check(_wires().size() == 1, "botão direito no conector apaga o conector")
	_check(not gate.value and gate.formula == "", "a porta apaga sem o conector")

	_right_click(Vector2(320, 128))
	_check(_gates().is_empty() and _wires().size() == 1, "botão direito na porta apaga só a porta")


func _test_clear() -> void:
	_drag(Vector2(240, 576), Vector2(320, 128))
	_click(Vector2(1127, 32))
	await process_frame
	_click(Vector2(934, 32))
	_check(_gates().is_empty() and _wires().is_empty(), "limpar tira portas e conectores")
	var on := _main.get_node("Sources").get_children().filter(func(s: Source) -> bool: return s.value)
	_check(on.is_empty(), "limpar desliga as fontes")
	_check(_main.get_node("Toolbar").get_child_count() > 0, "limpar mantém a barra")
	_drag(Vector2(240, 576), Vector2(320, 128))
	_check(_gates().size() == 1, "dá para montar de novo depois de limpar")


func _wires() -> Array[Node]:
	return _main.get_node("Wires").get_children()


func _right_click(at: Vector2) -> void:
	_motion(at)
	_button(at, true, MOUSE_BUTTON_RIGHT)
	_button(at, false, MOUSE_BUTTON_RIGHT)


func _gates() -> Array[Node]:
	return _main.get_node("Gates").get_children()


func _set_source(letter: String, value: bool) -> void:
	var source: Source = _main.get_node("Sources/" + letter)
	if source.value != value:
		_click(source.position)


func _clear() -> void:
	for node in _gates() + _main.get_node("Wires").get_children():
		node.free()
	for source: Source in _main.get_node("Sources").get_children():
		source.value = false


## Cria um conector a partir da barra e leva cada ponta ao seu lugar.
func _add_wire(a: Vector2, b: Vector2) -> void:
	var parking := Vector2(800, 448)
	_drag(Vector2(80, 544), parking)
	_drag(parking + Vector2(-32, 0), a)
	_drag(parking + Vector2(32, 0), b)


func _click(at: Vector2) -> void:
	_motion(at)
	_button(at, true)
	_button(at, false)


func _drag(from: Vector2, to: Vector2) -> void:
	_motion(from)
	_button(from, true)
	_motion(to)
	_button(to, false)


func _button(at: Vector2, pressed: bool, index := MOUSE_BUTTON_LEFT) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = index
	event.pressed = pressed
	event.position = at
	event.global_position = at
	root.push_input(event, true)


func _motion(at: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = at
	event.global_position = at
	root.push_input(event, true)


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures += 1
		printerr("FALHOU: " + message)
