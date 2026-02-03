extends Node

signal pair_selected(a: Vector2i, b: Vector2i)
signal pair_invalid(reason: String)

@export var tile_scene: PackedScene
@export var tile_size := Vector2(80, 80)
@export var gap := Vector2(10, 10)
@export var origin := Vector2(100, 100)

var grid: Array = []             # 2D array of ints
var tiles := {}                  # Dictionary: Vector2i -> Tile node
var selected_a: Vector2i = Vector2i(-1, -1)

func _ready() -> void:
	# TEMP TEST LEVEL (Person 2/3 will replace with LevelData later)
	load_grid([
		[2, 8, 4, 6],
		[2, 8, 4, 6],
	])


func load_grid(new_grid: Array) -> void:
	_clear_board()
	grid = new_grid
	_spawn_tiles()

func _spawn_tiles() -> void:
	origin = _compute_grid_origin()
	for r in range(grid.size()):
		for c in range(grid[r].size()):
			var v: int = grid[r][c]
			if v == 0:
				continue
			var t = tile_scene.instantiate()
			add_child(t)
			var pos := Vector2i(r, c)
			t.setup(pos, v)
			t.position = origin + Vector2(c, r) * (tile_size + gap)
			t.size = tile_size
			t.connect("tile_clicked", Callable(self, "_on_tile_clicked"))
			tiles[pos] = t

func _on_tile_clicked(pos: Vector2i) -> void:
	# Ignore clicks on removed/empty tiles
	if not tiles.has(pos):
		return

	if selected_a == Vector2i(-1, -1):
		selected_a = pos
		_set_selected_visual(pos, true)
		return

	# Clicking same tile again -> deselect
	if pos == selected_a:
		_set_selected_visual(selected_a, false)
		selected_a = Vector2i(-1, -1)
		return

	var a := selected_a
	var b := pos

	# clear selection visuals immediately (Person 3 can improve feedback later)
	_set_selected_visual(a, false)
	selected_a = Vector2i(-1, -1)

	if is_adjacent(a, b):
		emit_signal("pair_selected", a, b)
	else:
		emit_signal("pair_invalid", "not_adjacent")

func is_adjacent(a: Vector2i, b: Vector2i) -> bool:
	var dr = abs(a.x - b.x)
	var dc = abs(a.y - b.y)
	return (dr + dc) == 1

func remove_tiles_visual(a: Vector2i, b: Vector2i) -> void:
	# Called later after a successful match (Person 2/3)
	_remove_tile(a)
	_remove_tile(b)

func _remove_tile(pos: Vector2i) -> void:
	if tiles.has(pos):
		tiles[pos].queue_free()
		tiles.erase(pos)

func _set_selected_visual(pos: Vector2i, selected: bool) -> void:
	# Simple visual: change modulation
	if tiles.has(pos):
		tiles[pos].modulate = Color(1, 1, 1) if not selected else Color(0.7, 0.9, 1)

func _clear_board() -> void:
	for k in tiles.keys():
		tiles[k].queue_free()
	tiles.clear()
	selected_a = Vector2i(-1, -1)

func _compute_grid_origin() -> Vector2:
	var rows = grid.size()
	var cols = grid[0].size()

	var total_width  = cols * tile_size.x + (cols - 1) * gap.x
	var total_height = rows * tile_size.y + (rows - 1) * gap.y

	var screen_center = get_viewport().get_visible_rect().size / 2
	return screen_center - Vector2(total_width, total_height) / 2
