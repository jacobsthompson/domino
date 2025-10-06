extends CharacterBody2D

var grid_size = 16

@onready var dom_sprite: Sprite2D = $DominoSprite

@onready var top_col: CollisionShape2D = $TopCollision
@onready var bot_col: CollisionShape2D = $BottomCollision

@onready var TLCast: RayCast2D = $TopCollision/TopLCast
@onready var TRCast: RayCast2D = $TopCollision/TopRCast
@onready var TMCast: RayCast2D = $TopCollision/TopMCast
@onready var BLCast: RayCast2D = $BottomCollision/BotLCast
@onready var BRCast: RayCast2D = $BottomCollision/BotRCast
@onready var BMCast: RayCast2D = $BottomCollision/BotMCast

@onready var OverlapCast: RayCast2D = $OverlapCast

var moving = false;
var clickable = false;

var side = -1

var top_pip = 0
var bot_pip = 0

var top_pip_color = Color("black")
var bot_pip_color = Color("black")

func _ready() -> void:
	randomize()
	top_pip = randi_range(0,6)
	bot_pip = randi_range(0,6)
	dom_sprite.set_pips(top_pip,bot_pip)
	dom_sprite.set_pip_colors(top_pip_color,bot_pip_color)

func _process(delta):
	var mouse_position = get_global_mouse_position()
	dom_sprite.domino_rotation(rotation_degrees)
	
	if moving:
		var target_position = Vector2(
			(round((mouse_position.x - 8) / grid_size) * grid_size) + 8,
			(round((mouse_position.y - 8) / grid_size) * grid_size) + 8
		)
	
		position = target_position
		top_level = true
	else:
		top_level = false

func toggle_moving():
	if not moving and not GlobalMoving.is_any_domino_moving:
		change_side_emphasis(side)
		moving = !moving
		GlobalMoving.is_any_domino_moving = true
		dom_sprite.moving_animation()
	elif moving:
		if collision_check() == false:
			change_side_emphasis(side)
			moving = !moving
			GlobalMoving.is_any_domino_moving = false
			dom_sprite.stop_animation()

func change_side_emphasis(id):
	dom_sprite.side_emphasis(id)
	if id == 0:
		top_col.position.y = 0
		bot_col.position.y = 16
		OverlapCast.position.y = -4
	if id == 1:
		top_col.position.y = -16
		bot_col.position.y = 0
		OverlapCast.position.y = -20

func _on_mouse_entered() -> void:
	clickable = true

func _on_mouse_exited() -> void:
	clickable = false

func _on_mouse_shape_entered(shape_idx: int) -> void:
	side = shape_idx

func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if InputEventMouseButton:
		if event.is_action_pressed("left_click") and clickable:
			toggle_moving()
		if event.is_action_pressed("right_click") and moving:
			rotation_degrees += 90
			if rotation_degrees == 360:
				rotation_degrees = 0

func collision_response(Cast: RayCast2D) -> int:
	print_debug(BMCast.get_collider_shape())
	if (TMCast.is_colliding() and TMCast.get_collider() == Cast) or (TRCast.is_colliding() and TRCast.get_collider() == Cast) or (TLCast.is_colliding() and TLCast.get_collider() == Cast):
		return top_pip
	elif (BMCast.is_colliding() and BMCast.get_collider() == Cast) or (BRCast.is_colliding() and BRCast.get_collider() == Cast) or (BLCast.is_colliding() and BLCast.get_collider() == Cast):
		return bot_pip
	return -1

func get_collision_check(Cast: RayCast2D, currentpip: int) -> bool:
	if Cast.is_colliding():
		var cobject = Cast.get_collider()
		var cshape = Cast.get_collider_shape()
		var space_state = get_world_2d().direct_space_state
		var shape_owner = cobject.sha
		
		if cobject is CharacterBody2D:
			var otherpip = cobject.collision_response(Cast)
			print_debug(otherpip)
			if otherpip == currentpip or otherpip == 0 or currentpip == 0:
				return false
			else:
				return true
	return false

func overlap_check() -> bool:
	if OverlapCast.is_colliding():
		var cobject = OverlapCast.get_collider();
		if cobject is CharacterBody2D:
			if cobject.OverlapCast.is_colliding():
				return true
	return false

func collision_check() -> bool:
	if overlap_check():
		return true
	elif get_collision_check(TLCast, top_pip):
		return true
	elif get_collision_check(TRCast, top_pip):
		return true
	elif get_collision_check(TMCast, top_pip):
		return true
	elif get_collision_check(BLCast, top_pip):
		return true
	elif get_collision_check(BRCast, top_pip):
		return true
	elif get_collision_check(BMCast, top_pip):
		return true
	return false


func _on_top_domino_tile_collided_with(other_tile: Node) -> void:
	pass # Replace with function body.
