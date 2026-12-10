extends Node

@onready var _window: Window = get_tree().root
var _previous_mode := Window.MODE_WINDOWED
var _previous_window_rect := Rect2i()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_window.min_size = _window.content_scale_size


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"toggle_fullscreen"):
		set_fullscreen(not is_fullscreen())
		get_viewport().set_input_as_handled()


func is_fullscreen() -> bool:
	return _window.mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]


## Entry point for the future graphics settings UI.
func set_fullscreen(enabled: bool) -> void:
	if _window.is_embedded() or enabled == is_fullscreen():
		return

	if enabled:
		_previous_mode = _window.mode
		if _previous_mode == Window.MODE_WINDOWED:
			_previous_window_rect = Rect2i(_window.position, _window.size)
		_window.mode = Window.MODE_FULLSCREEN
	else:
		_window.mode = _previous_mode
		if _previous_mode == Window.MODE_WINDOWED and _previous_window_rect.has_area():
			_window.size = _previous_window_rect.size
			_window.position = _previous_window_rect.position
