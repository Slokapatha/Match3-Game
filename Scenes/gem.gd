extends Node2D
signal gem_clicked(gem)
var gem_color= Color.WHITE
const gem_radius=18
var row=-1
var column=-1
var is_bomb = false
func set_color(color_id):
	match color_id:
		0:
			gem_color=Color.RED
		1:
			gem_color=Color.GREEN
		2:
			gem_color=Color.BLUE
		3:
			gem_color=Color.YELLOW
		4:
			gem_color=Color(0.6,0.2,0.9)
	queue_redraw()
func _ready():
	queue_redraw()
func _draw():
	if is_bomb:
		draw_circle(Vector2.ZERO, gem_radius + 4, Color.WHITE)
	draw_circle(Vector2.ZERO,gem_radius,gem_color)
func set_position_data(r, c):
	row = r
	column = c
func _on_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		gem_clicked.emit(self)
