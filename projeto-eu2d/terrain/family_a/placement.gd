@tool
class_name ElyndorSurface
extends Resource

@export_enum("A001", "A002", "A003", "A004", "A005", "A006", "A007", "A008")
var id: String = "A001":
	set(value):
		id = value
		emit_changed()

## Célula do canto superior esquerdo da caixa física.
@export var cell := Vector2i.ZERO:
	set(value):
		cell = value
		emit_changed()
