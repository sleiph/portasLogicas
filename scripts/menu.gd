extends CanvasLayer
## Botões do canto: configurações, sair, fórmulas, sobre e limpar.

signal formulas_toggled(shown: bool)
signal clear_requested

const HOVER := Color.WHITE
const IDLE := Color(1, 1, 1, 0.25)
const PRESSED := Color("fcc200")

@onready var _config: TextureButton = $Config
@onready var _quit: TextureButton = $Quit
@onready var _formulas: TextureButton = $Formulas
@onready var _about: TextureButton = $About
@onready var _clear: TextureButton = $Clear
@onready var _about_panel: Control = $AboutPanel


func _ready() -> void:
	for button: TextureButton in [_config, _quit, _formulas, _about, _clear]:
		var idle := Grid.RED if button == _quit else IDLE
		var hover := PRESSED if button == _quit else HOVER
		button.self_modulate = idle
		button.mouse_entered.connect(button.set_self_modulate.bind(hover))
		button.mouse_exited.connect(button.set_self_modulate.bind(idle))
		button.button_down.connect(button.set_self_modulate.bind(PRESSED))
		button.button_up.connect(button.set_self_modulate.bind(hover))

	_config.toggled.connect(_on_config_toggled)
	_about.toggled.connect(func(_on: bool) -> void: _update_about())
	_formulas.toggled.connect(formulas_toggled.emit)
	_clear.pressed.connect(clear_requested.emit)
	_quit.pressed.connect(get_tree().quit)


func _on_config_toggled(open: bool) -> void:
	for button: TextureButton in [_quit, _formulas, _about, _clear]:
		button.visible = open
	_update_about()


func _update_about() -> void:
	_about_panel.visible = _config.button_pressed and _about.button_pressed
