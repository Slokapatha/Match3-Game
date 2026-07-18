extends Node2D
const Rows=9
const Columns=9
const gem_scene= preload("res://Scenes/Gem.tscn")
const gem_size=50
const board_offset=Vector2(40,40)
var board=[]
var first_selected=null
var score = 0
var turns = 5
@onready var score_label = $"../CanvasLayer/ScoreLabel"
@onready var turns_label = $"../CanvasLayer/TurnsLabel"
@onready var game_over_label = $"../CanvasLayer/GameOverLabel"
func _ready():
	print(game_over_label)
	create_board()
	update_ui()
func create_board():
	print("Board is ready!")
	print("ROWS: ",Rows)
	for row in range(Rows):
		board.append([])
		for col in range(Columns):
			var color= get_random_color()
			var gem= gem_scene.instantiate()
			gem.gem_clicked.connect(_on_gem_clicked)
			gem.set_color(color)
			gem.set_position_data(row,col)
			gem.position=board_offset+Vector2(col*gem_size,row*gem_size)
			board[row].append(gem)
			add_child(gem)
	print(board)
func get_random_color():
	return randi()%5
func _on_gem_clicked(gem):
	if first_selected == null:
		first_selected=gem
		print("first gem selected")
		print("Row: ",gem.row, "Col:",gem.column)
	else:
		print("second gem selected")
		print("Row: ",gem.row, "Col:",gem.column)
		
		print("First Selected:", first_selected.row, first_selected.column)
		print("Second Selected:", gem.row, gem.column)
		print("Adjacent?", are_adjacent(first_selected, gem))
		
		if are_adjacent(first_selected, gem):
			if first_selected.is_bomb or gem.is_bomb:
				swap_gems(first_selected, gem)
				if first_selected.is_bomb:
					activate_bomb(first_selected)
				else:
					activate_bomb(gem)
				first_selected = null
				return
			swap_gems(first_selected, gem)
			var matches1 = find_match(first_selected)
			var matches2 = find_match(gem)
			var all_matches = []
			all_matches.append_array(matches1)
			for g in matches2:
				if not all_matches.has(g):
					all_matches.append(g)
			if all_matches.size() > 0:
				score += all_matches.size() * 10
				turns-=1
				update_ui()
				if turns<=0:
					game_over()
					return
				if all_matches.size() >= 4:
					var bomb = all_matches[0]
					bomb.is_bomb = true
					bomb.queue_redraw()
					all_matches.erase(bomb)
				remove_matches(all_matches)
				apply_gravity()
				new_spawn_gems()
			else:
				swap_gems(first_selected, gem)
		first_selected = null
func are_adjacent(gem1, gem2):
		var row_diff=abs(gem1.row-gem2.row)
		var col_diff=abs(gem1.column-gem2.column)
		return (row_diff==0 and col_diff==1) or (row_diff==1 and col_diff==0)
func swap_gems(gem1, gem2):
	var row1 = gem1.row
	var col1 = gem1.column
	var row2 = gem2.row
	var col2 = gem2.column
	
	var temp =board[row1][col1]
	board[row1][col1]=board[row2][col2]
	board[row2][col2]=temp	
	
	var temp_row=gem1.row
	gem1.row=gem2.row
	gem2.row=temp_row
	var temp_column=gem1.column
	gem1.column=gem2.column
	gem2.column=temp_column
	
	var temp_position = gem1.position
	gem1.position = gem2.position
	gem2.position = temp_position
	print("----- After Swap -----")
	print("Gem1:", gem1.row, gem1.column)
	print("Gem2:", gem2.row, gem2.column)

func find_match(gem):
	var hcount=1
	var vcount=1
	var current_color=gem.gem_color
	var current_column=gem.column-1
	var current_row=gem.row-1
	var hmatch=[gem]
	var vmatch=[gem]
	var matches = []
	while current_column >= 0 \
	and board[gem.row][current_column] != null \
	and board[gem.row][current_column].gem_color == current_color:
		hcount+=1
		hmatch.append(board[gem.row][current_column])
		current_column-=1
	current_column=gem.column+1
	while current_column < Columns \
	and board[gem.row][current_column] != null \
	and board[gem.row][current_column].gem_color == current_color:
		hcount+=1
		hmatch.append(board[gem.row][current_column])
		current_column+=1
	while current_row >= 0 \
	and board[current_row][gem.column] != null \
	and board[current_row][gem.column].gem_color == current_color:
		vcount += 1
		vmatch.append(board[current_row][gem.column])
		current_row -= 1
	current_row= gem.row+1
	while current_row < Rows \
	and board[current_row][gem.column] != null \
	and board[current_row][gem.column].gem_color == current_color:
		vcount += 1
		vmatch.append(board[current_row][gem.column])
		current_row += 1
	if hcount >= 3:
		matches.append_array(hmatch)
	if vcount >= 3:
		for g in vmatch:
			if not matches.has(g):
				matches.append(g)
	return matches
func remove_matches(matches):
	score+=matches.size()*10
	update_ui()
	print("Score: ", score)
	print("Removing", matches.size(), "gems")
	for gem in matches:
		board[gem.row][gem.column] = null
		gem.queue_free()
func apply_gravity():
	for column in range(Columns):
		var write_row = Rows - 1
		for row in range(Rows - 1, -1, -1):
			if board[row][column] != null:
				if row!=write_row:
					var gem=board[row][column]
					board[write_row][column]=gem
					board[row][column]=null
					gem.row=write_row
					gem.position = board_offset + Vector2(column * gem_size,write_row * gem_size)
				write_row-=1
func print_board():
	for row in range(Rows):
		var line = ""
		for column in range(Columns):
			if board[row][column] == null:
				line += "X "
			else:
				line += "O "
		print(line)
func new_spawn_gems():
	for row in range(Rows):
		for column in range(Columns):
			if board[row][column]==null:
				var color=get_random_color()
				var gem=gem_scene.instantiate()
				gem.gem_clicked.connect(_on_gem_clicked)
				gem.set_color(color)
				gem.set_position_data(row,column)
				gem.position= board_offset + Vector2(column*gem_size, row*gem_size)
				board[row][column]=gem
				add_child(gem)
func game_over():
	game_over_label.text = "GAME OVER\nFinal Score: " + str(score)
	game_over_label.visible = true
	hide()
func update_ui():
	score_label.text = "Score: " + str(score)
	turns_label.text = "Turns: " + str(turns)
func activate_bomb(bomb):
	var matches = []
	for c in range(Columns):
		if board[bomb.row][c] != null:
			matches.append(board[bomb.row][c])
	for r in range(Rows):
		if board[r][bomb.column] != null and !matches.has(board[r][bomb.column]):
			matches.append(board[r][bomb.column])
	score += matches.size() * 10
	update_ui()
	remove_matches(matches)
	apply_gravity()
	new_spawn_gems()
