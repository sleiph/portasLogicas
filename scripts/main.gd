extends Node2D
## Arrastar e soltar: liga o mouse aos componentes do circuito.

enum Drag { NONE, NEW_GATE, NEW_WIRE, GATE, WIRE_END }

## Onde as portas podem ficar: à direita das fontes e acima da barra.
const GATE_AREA := Rect2(112, 0, 1040, 512)
## Conectores novos também podem alcançar os pinos das fontes.
const WIRE_AREA := Rect2(96, 0, 1056, 512)
## Limite para as pontas arrastadas não sumirem da tela.
const END_LIMIT := Rect2(16, 16, 1120, 480)
const END_RADIUS := 9.0

var _drag := Drag.NONE
var _dragged: Node2D
var _origin := Vector2.ZERO
var _grab := Vector2.ZERO
var _end_index := 0
var _show_formulas := true

@onready var _sources: Node2D = $Sources
@onready var _gates: Node2D = $Gates
@onready var _wires: Node2D = $Wires
@onready var _toolbar: Node2D = $Toolbar
@onready var _menu: CanvasLayer = $Menu


func _ready() -> void:
	_menu.formulas_toggled.connect(_on_formulas_toggled)
	_menu.clear_requested.connect(_clear_workspace)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var at: Vector2 = make_input_local(event).position
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_press(at)
			else:
				_release()
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			_delete_at(at)
	elif event is InputEventMouseMotion and _drag != Drag.NONE:
		_move(make_input_local(event).position)


func _press(at: Vector2) -> void:
	if _drag != Drag.NONE:
		return

	for wire: Wire in _reversed(_wires):
		for index in [1, 0]:
			if wire.get_end(index).distance_to(at) <= END_RADIUS:
				_end_index = index
				_start_drag(Drag.WIRE_END, wire, wire.get_end(index), at)
				return

	for source: Source in _sources.get_children():
		if source.position.distance_to(at) <= Source.RADIUS:
			source.toggle()
			_evaluate()
			return

	for gate: Gate in _reversed(_gates):
		if gate.body().has_point(at):
			_start_drag(Drag.GATE, gate, gate.position, at)
			return

	for item in _toolbar.get_children():
		if item is Gate and item.body().has_point(at):
			_start_drag(Drag.NEW_GATE, item, item.position, at)
			return
		if item is Wire and item.body().has_point(at):
			_start_drag(Drag.NEW_WIRE, item, (item.start + item.end) / 2.0, at)
			return


func _start_drag(mode: Drag, node: Node2D, origin: Vector2, at: Vector2) -> void:
	_drag = mode
	_dragged = node
	_origin = origin
	_grab = origin - at
	node.z_index = 1


func _move(at: Vector2) -> void:
	var target := Grid.snap(at + _grab)
	match _drag:
		Drag.GATE, Drag.NEW_GATE:
			_dragged.position = target
			_dragged.invalid = not _can_place_gate(_dragged)
		Drag.NEW_WIRE:
			_dragged.move_to(target)
			_dragged.invalid = not _can_place_wire(_dragged)
		Drag.WIRE_END:
			_dragged.set_end(_end_index, target.clamp(END_LIMIT.position, END_LIMIT.end))
	_dragged.queue_redraw()
	_evaluate()


func _release() -> void:
	match _drag:
		Drag.NONE:
			return
		Drag.GATE:
			if not _can_place_gate(_dragged):
				_dragged.position = _origin
		Drag.NEW_GATE:
			# O modelo volta para a barra e uma cópia fica na área de trabalho.
			if _can_place_gate(_dragged):
				var gate := Gate.new()
				gate.kind = _dragged.kind
				gate.position = _dragged.position
				gate.show_formula = _show_formulas
				_gates.add_child(gate)
			_dragged.position = _origin
		Drag.NEW_WIRE:
			if _can_place_wire(_dragged):
				var wire := Wire.new()
				wire.start = _dragged.start
				wire.end = _dragged.end
				_wires.add_child(wire)
			_dragged.move_to(_origin)
		Drag.WIRE_END:
			_keep_inputs_single(_dragged, _end_index)

	if _dragged is Gate or _dragged is Wire:
		_dragged.invalid = false
	_dragged.z_index = 0
	_dragged.queue_redraw()
	_drag = Drag.NONE
	_dragged = null
	_evaluate()


## Apaga o conector ou a porta sob o mouse. Os conectores ficam por cima.
func _delete_at(at: Vector2) -> void:
	if _drag != Drag.NONE:
		return
	for wire: Wire in _reversed(_wires):
		if wire.touches(at):
			_remove(wire)
			_evaluate()
			return
	for gate: Gate in _reversed(_gates):
		if gate.body().has_point(at):
			_remove(gate)
			_evaluate()
			return


## Tira todas as peças e desliga as fontes.
func _clear_workspace() -> void:
	if _drag != Drag.NONE:
		return
	for node in _gates.get_children() + _wires.get_children():
		_remove(node)
	for source: Source in _sources.get_children():
		if source.value:
			source.toggle()


## Sai da árvore na hora, para não entrar na próxima avaliação do circuito.
func _remove(node: Node) -> void:
	node.get_parent().remove_child(node)
	node.queue_free()


func _can_place_gate(gate: Gate) -> bool:
	var body := gate.body()
	if not GATE_AREA.encloses(body):
		return false
	for other: Gate in _gates.get_children():
		if other != gate and other.body().intersects(body):
			return false
	# Os pinos ficam fora desta faixa, então dá para soltar em cima de uma ponta.
	var core := body.grow_individual(-11, 0, -11, 0)
	for wire: Wire in _wires.get_children():
		if core.has_point(wire.start) or core.has_point(wire.end):
			return false
	return true


func _can_place_wire(wire: Wire) -> bool:
	for index in 2:
		var point := wire.get_end(index)
		if not WIRE_AREA.grow(0.5).has_point(point) or _is_input_taken(point, wire):
			return false
	var area := wire.body().grow(-4)
	for gate: Gate in _gates.get_children():
		if gate.body().grow_individual(-11, -4, -11, -4).intersects(area):
			return false
	for other: Wire in _wires.get_children():
		if area.has_point(other.start) or area.has_point(other.end):
			return false
	return true


## Cada entrada de porta aceita um conector só; o excedente é empurrado de lado.
func _keep_inputs_single(wire: Wire, index: int) -> void:
	while _is_input_taken(wire.get_end(index), wire, index):
		wire.set_end(index, wire.get_end(index) + Vector2(-Grid.CELL, Grid.CELL))


func _is_input_taken(point: Vector2, wire: Wire, index := -1) -> bool:
	var target := Grid.cell(point)
	var is_input := false
	for gate: Gate in _gates.get_children():
		for offset in gate.input_offsets():
			is_input = is_input or Grid.cell(gate.position + offset) == target
	if not is_input:
		return false
	for other: Wire in _wires.get_children():
		for i in 2:
			if not (other == wire and i == index) and Grid.cell(other.get_end(i)) == target:
				return true
	return false


func _evaluate() -> void:
	# A porta que está sendo arrastada da barra ainda não faz parte do circuito.
	Circuit.evaluate(_sources.get_children(), _gates.get_children(), _wires.get_children())


func _on_formulas_toggled(shown: bool) -> void:
	_show_formulas = shown
	for gate: Gate in _gates.get_children():
		gate.show_formula = shown
		gate.queue_redraw()


func _reversed(parent: Node) -> Array[Node]:
	var children := parent.get_children()
	children.reverse()
	return children
