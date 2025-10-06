extends Node2D

var score: int = 0
var path: Array = []
var current_step: int = 0
@export var hop_delay: float = 0.5

var grid_ref
var manager_ref

@onready var train_sprite: Sprite2D = $TrainSprite

func start_path(p_path: Array, p_grid: Dictionary, p_manager: Node2D):
	path = p_path
	grid_ref = p_grid
	manager_ref = p_manager
	current_step = 0
	score = 0
	hop_to_next_tile()

func hop_to_next_tile():
	GameManager.save_last_score(score)
	if current_step >= path.size()-1:
		print("Train reached goal! Final score:", score)
		manager_ref.is_scoring = false
		queue_free()
		return
	
	var current_cell = path[current_step]
	var next_cell = path[current_step+1]
	
	var dir = next_cell - current_cell
	#sprite_direction(dir)
	
	var next_pos = manager_ref.cell_to_world(next_cell)
	
	global_position = next_pos
	await get_tree().create_timer(hop_delay).timeout
	
	if grid_ref.has(current_cell):
		var tile = grid_ref[current_cell]
		tile_aftermath(tile)
	
	if grid_ref.has(next_cell):
		var tile = grid_ref[next_cell]
		tile_scoring(tile)
	
	current_step += 1
	hop_to_next_tile()
	
func sprite_direction(dir: Vector2i):
	if dir == Vector2i(1, 0):
		train_sprite.region_rect = Rect2(0,0,16,16)
		train_sprite.scale.x = 1
	if dir == Vector2i(0, 1):
		train_sprite.region_rect = Rect2(0,16,16,16)
		train_sprite.scale.x = 1
	if dir == Vector2i(-1, 0): 
		train_sprite.region_rect = Rect2(0,0,16,16)
		train_sprite.scale.x = -1
	if dir == Vector2i(0, -1):
		train_sprite.region_rect = Rect2(0,16,16,16)
		train_sprite.scale.x = -1

func tile_scoring(tile: Node2D):
	match tile.get_color_value():
		Color("black"):
			score += tile.get_pip_value()
		Color("red"):
			score += tile.get_pip_value()
			score *= 2
		Color("orange"):
			score += tile.get_pip_value() * 1.5
		Color("yellow"):
			#gain 1 dollar
			score += tile.get_pip_value()
		Color("blue"):
			score += tile.get_pip_value()
		Color("purple"):
			#reverse train
			score += tile.get_pip_value()
		Color("pink"):
			#move pip to other tile
			score += tile.get_pip_value()

func tile_aftermath(tile: Node2D):
	match tile.get_color_value():
		Color("black"):
			tile.remove_pip(1)
		Color("red"):
			tile.remove_pip(tile.get_pip_value())
		Color("orange"):
			tile.remove_pip(1)
		Color("yellow"):
			tile.remove_pip(1)
		Color("blue"):
			pass
		Color("purple"):
			tile.remove_pip(1)
		Color("pink"):
			tile.remove_pip(1)
