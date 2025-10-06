extends Node2D

## GRID SIZING

@export var grid_size: int = 16
@export var grid_width: int = 16
@export var grid_height: int = 9

## DOMINO PIECES

@onready var track_tile_scene: PackedScene
@onready var domino_scene: PackedScene
@onready var train_scene: PackedScene

## CARDINAL DIRECTIONS

const directions = [
	Vector2i(1,0),
	Vector2i(-1,0),
	Vector2i(0,1),
	Vector2i(0,-1)
]

const square_offsets = [
	[Vector2i(0,0), Vector2i(1,0), Vector2i(0,1), Vector2i(1,1)],
	[Vector2i(0,0), Vector2i(-1,0), Vector2i(0,1), Vector2i(-1,1)],
	[Vector2i(0,0), Vector2i(1,0), Vector2i(0,-1), Vector2i(1,-1)],
	[Vector2i(0,0), Vector2i(-1,0), Vector2i(0,-1), Vector2i(-1,-1)]
]

const colors = [Color("black"),Color("red"),Color("orange"),Color("yellow"),Color("green"),Color("blue"),Color("purple"),Color("pink")]

## GRID ARRAY

@export var domino_grid := {}
@export var start_tile: Vector2i = Vector2i(0,grid_height/2)
@export var goal_tile: Vector2i = Vector2i(grid_width-1,grid_height/2)

## DOMINO PLACEMENT

var is_any_domino_moving = false
var moving_domino: Node2D = null
var error_message: String = ""

## SCORING

var is_scoring = false
var last_score = 0

## LOAD IN STARTING PIECES

func _ready() -> void:
	track_tile_scene = preload("res://track_tile.tscn")
	domino_scene = preload("res://domino.tscn")
	train_scene = preload("res://train.tscn")
	initial_set_up()

## GRID CONVERSIONS

func world_to_cell(pos: Vector2) -> Vector2i:
	return Vector2i(floor(pos.x / grid_size), floor(pos.y / grid_size))

func cell_to_world(cell: Vector2i) -> Vector2:
	return Vector2(cell.x * grid_size + grid_size/2, cell.y * grid_size + grid_size/2)

## INITIAL SET UP

func initial_set_up():
	set_up_goalposts(start_tile,goal_tile)
	set_up_tutorial_dominos()

func set_up_goalposts(start_cell: Vector2i, goal_cell: Vector2i):
	place_track_tile(start_cell)
	place_track_tile(goal_cell)

func set_up_test_dominos():
	if domino_scene:
		for i in range(16):
			var domino = domino_scene.instantiate()
			add_child(domino)
			var cell = Vector2i(i,grid_height-2)
			domino.global_position = cell_to_world(cell)
			var top_pip = 5
			var bot_pip = 5
			domino.domino_setup(top_pip,bot_pip,Color("black"),Color("black"))
			#domino.scale = Vector2(2,2)
			place_domino(domino)

func set_up_tutorial_dominos():
	if domino_scene:
		for i in range(7):
			var domino = domino_scene.instantiate()
			add_child(domino)
			var cell = Vector2i(i+i+2,grid_height/2)
			domino.global_position = cell_to_world(cell)
			var top_pip = i+1 if i < 6 else i-6
			var bot_pip = i if i <= 6 else i-6
			domino.domino_setup(top_pip,bot_pip,Color("red"),Color("red"))
			domino.rotation_degrees = 90
			#domino.scale = Vector2(2,2)
			place_domino(domino)
	
func place_track_tile(cell: Vector2i):
	if track_tile_scene:
		var tile = track_tile_scene.instantiate()
		add_child(tile)
		#tile.scale = Vector2(2,2)
		tile.global_position = cell_to_world(cell)
		tile.pip_value = 0
		domino_grid[cell] = tile

## MOVING PIECE

func start_movement(domino: Node2D):
	moving_domino = domino

func stop_movement():
	moving_domino = null

### PLACEMENT RULES

# 0: Tile within grid
func is_cell_on_grid(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < grid_width and cell.y >= 0 and cell.y < grid_height

# 1: Tiles cannot overlap
func is_cell_free(cell: Vector2i) -> bool:
	return not domino_grid.has(cell)

# 2: Tiles can only touch tiles with equal or zero pip value (NO DIAGONALS)
func has_valid_neighbor(cell: Vector2i, pip_value: int) -> bool:
	for dir in directions:
		var neighbor = cell + dir
		if domino_grid.has(neighbor):
			var neighbor_tile = domino_grid[neighbor]
			var neighbor_pip = neighbor_tile.get_pip_value()
			if pip_value == neighbor_pip or neighbor_pip == 0 or pip_value == 0:
				return true
	return false

# 3: Dominoes cannot be placed parallel or cause any 2x2 squares
func square_check(cell: Vector2i, moving_grid: Dictionary) -> bool:
	for twobytwo in square_offsets:
		var square = true
		for offset in twobytwo:
			if not moving_grid.has(cell + offset):
				square = false
				break
		if square:
			return true
	return false

## PLACEMENT CHECK

func can_place_domino(domino: Node2D) -> bool:
	
	# Get potential position
	var top_cell = moving_domino.get_top_cell()
	var bot_cell = moving_domino.get_bot_cell()
	
	#Rule 0
	if not is_cell_on_grid(top_cell) or not is_cell_on_grid(bot_cell):
		error_message = "Fails rule 0"
		return false
	
	# Rule 1
	if not is_cell_free(top_cell) or not is_cell_free(bot_cell):
		error_message = "Fails rule 1"
		return false
	
	# Rule 2
	if not (has_valid_neighbor(top_cell, moving_domino.get_top_pip()) or has_valid_neighbor(bot_cell, moving_domino.get_bot_pip())):
		error_message = "Fails rule 2"
		return false
	
	# Rule 3
	# Create temp grid with moving piece in it
	var moving_grid = domino_grid.duplicate()
	moving_grid[top_cell] = moving_domino.top_tile
	moving_grid[bot_cell] = moving_domino.bot_tile
	
	if square_check(top_cell, moving_grid) or square_check(bot_cell, moving_grid):
		error_message = "Fails rule 3"
		return false
	
	return true

## DOMINO PLACEMENT

func place_domino(domino: Node2D) -> void:
	var top_cell = domino.get_top_cell()
	var bot_cell = domino.get_bot_cell()
	
	domino.top_cell = top_cell
	domino.bot_cell = bot_cell
	
	domino_grid[top_cell] = domino.top_tile
	domino_grid[bot_cell] = domino.bot_tile

func remove_domino(domino: Node2D) -> void:
	if domino_grid.has(domino.top_cell) and domino_grid[domino.top_cell] == domino.top_tile:
		domino_grid.erase(domino.top_cell)
	if domino_grid.has(domino.bot_cell) and domino_grid[domino.bot_cell] == domino.bot_tile:
		domino_grid.erase(domino.bot_cell)

## DRAW

func _draw() -> void:
	if moving_domino != null:
		moving_domino.top_cell = world_to_cell(moving_domino.top_tile.global_position)
		moving_domino.bot_cell = world_to_cell(moving_domino.bot_tile.global_position)
		var color = Color(0,1,0,0.5) if can_place_domino(moving_domino) else Color(1,0,0,0.5)
		var top_pos = cell_to_world(moving_domino.top_cell)
		var bot_pos = cell_to_world(moving_domino.bot_cell)
		
		var top_rect_pos = top_pos - Vector2(grid_size/2, grid_size/2)
		var bot_rect_pos = bot_pos - Vector2(grid_size/2, grid_size/2)
		
		draw_rect(Rect2(top_rect_pos, Vector2(grid_size, grid_size)), color)
		draw_rect(Rect2(bot_rect_pos, Vector2(grid_size, grid_size)), color)

func print_grid():
	var output := ""
	for y in range(grid_height):
		for x in range(grid_width):
			var cell = Vector2i(x, y)
			if domino_grid.has(cell):
				var tile = domino_grid[cell]
				if tile.has_method("get_pip_value"):
					output += "[" + str(tile.get_pip_value()) + "]"
				else:
					output += "[?]" # fallback if no pip value
			else:
				output += "[ ]"
		output += "\n"
	print(output)

func _process(delta: float) -> void:
	queue_redraw()

### SCORING

func find_domino_path(start_cell: Vector2i, goal_cell: Vector2i) -> Array:
	var queue = [ [start_cell] ]
	var visited = { start_cell: true }
	
	while not queue.is_empty():
		var path = queue.pop_front()
		var cell = path.back()
		
		if cell == goal_cell:
			return path
		
		for dir in directions:
			var neighbor = cell + dir
			if domino_grid.has(neighbor) and not visited.has(neighbor):
				visited[neighbor] = true
				queue.append(path + [neighbor])
	return []

func start_scoring():
	if is_scoring:
		print("Already Scoring")
		return
	
	var path = find_domino_path(start_tile, goal_tile)
	if path.is_empty():
		print("No Valid Path")
		return
	
	is_scoring = true
	
	var train = train_scene.instantiate()
	add_child(train)
	
	train.global_position = cell_to_world(start_tile)
	train.start_path(path, domino_grid, self)
