extends Button

signal tile_clicked(pos: Vector2i)

var grid_pos: Vector2i
var value: int = 0

func setup(p: Vector2i, v: int) -> void:
	grid_pos = p
	value = v
	text = str(v)

func _pressed() -> void:
	emit_signal("tile_clicked", grid_pos)
