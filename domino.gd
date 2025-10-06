extends Node2D

@onready var dom_sprite: Node2D = $DominoSprite
@onready var top_tile: Area2D = $TopDomino
@onready var bot_tile: Area2D = $BottomDomino

@export var moving: bool = false;
var top_clickable: bool = false;
var bot_clickable: bool = false;

@export var top_pip: int = 0
@export var bot_pip: int = 0
@export var top_color: Color = Color("black")
@export var bot_color: Color = Color("black")

@export var top_cell: Vector2i
@export var bot_cell: Vector2i

func _ready() -> void:
	randomize()
	top_pip = randi_range(0,6)
	bot_pip = randi_range(0,6)
	top_tile.set_up_tile(top_pip,top_color)
	bot_tile.set_up_tile(bot_pip,bot_color)

	top_cell = GridManager.world_to_cell(top_tile.global_position)
	bot_cell = GridManager.world_to_cell(bot_tile.global_position)

## SET UP DOMINO
func domino_setup(top_p: int, bot_p: int, top_c: Color, bot_c: Color):
	top_cell = GridManager.world_to_cell(top_tile.global_position)
	bot_cell = GridManager.world_to_cell(bot_tile.global_position)
	top_pip = top_p
	bot_pip = bot_p
	top_color = top_c
	bot_color = bot_c
	top_tile.set_up_tile(top_pip,top_color)
	bot_tile.set_up_tile(bot_pip,bot_color)

## GET PIP FUNCTIONS

func get_top_pip() -> int:
	return top_tile.get_pip_value()

func get_bot_pip() -> int:
	return bot_tile.get_pip_value()

## GET GRID FUNCTIONS

func get_top_cell() -> Vector2i:
	return top_cell

func get_bot_cell() -> Vector2i:
	return bot_cell

### TILE MOVEMENT

func pick_up():
	top_level = true
	moving = true
	GridManager.is_any_domino_moving = true
	dom_sprite.moving_animation()
	GridManager.remove_domino(self)
	GridManager.start_movement(self)

func put_down():
	if GridManager.can_place_domino(self):
		top_level = false
		moving = false
		GridManager.is_any_domino_moving = false
		
		dom_sprite.stop_animation()
		top_cell = GridManager.world_to_cell(top_tile.global_position)
		bot_cell = GridManager.world_to_cell(bot_tile.global_position)
		GridManager.place_domino(self)
		GridManager.stop_movement()
	else:
		print_debug(GridManager.error_message)

func toggle_moving():
	if not moving and not GridManager.is_any_domino_moving:
		pick_up()
	elif moving:
		put_down()

## CLICKING ON TILES

func _on_top_domino_mouse_entered() -> void:
	top_clickable = true

func _on_top_domino_mouse_exited() -> void:
	top_clickable = false

func _on_bottom_domino_mouse_entered() -> void:
	bot_clickable = true

func _on_bottom_domino_mouse_exited() -> void:
	bot_clickable = false

func _on_top_domino_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.is_action_pressed("left_click") and top_clickable:
			if not GridManager.is_any_domino_moving:
				dom_sprite.side_emphasis("top")
				top_tile.position.y = 0
				bot_tile.position.y = 16
			toggle_moving()
		elif event.is_action_pressed("right_click") and moving:
			rotation_degrees += 90
			if rotation_degrees >= 360:
				rotation_degrees = 0

func _on_bottom_domino_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.is_action_pressed("left_click") and bot_clickable:
			if not GridManager.is_any_domino_moving:
				dom_sprite.side_emphasis("bot")
				top_tile.position.y = -16
				bot_tile.position.y = 0
			toggle_moving()
		elif event.is_action_pressed("right_click") and moving:
			rotation_degrees += 90
			if rotation_degrees >= 360:
				rotation_degrees = 0

## MAIN LOOP

func _process(delta):
	var mouse_pos = get_global_mouse_position()
	dom_sprite.domino_rotation(rotation_degrees)

	if moving:
		var target_cell = GridManager.world_to_cell(mouse_pos)
		global_position = GridManager.cell_to_world(target_cell)
