extends Node2D

@onready var base_sprite: Sprite2D = $BaseSprite
@onready var top_sprite: Sprite2D = $BaseSprite/TopPipSprite
@onready var bot_sprite: Sprite2D = $BaseSprite/BotPipSprite
@onready var rim_sprite: Sprite2D = $RimSprite

var pip_pos = [0,12,24,36,48,60,72]
var moving = false

## SET PIP VALUES

func set_top_pip(top_pip: int):
	top_sprite.region_rect = Rect2(0,pip_pos[top_pip],12,12)


func set_bot_pip(bot_pip: int):
	bot_sprite.region_rect = Rect2(0,pip_pos[bot_pip],12,12)

func set_pips(top_pip,bot_pip):
	top_sprite.region_rect = Rect2(0,pip_pos[top_pip],12,12)
	bot_sprite.region_rect = Rect2(0,pip_pos[bot_pip],12,12)

## SET PIP COLORS

func set_top_col(top_color: Color):
	top_sprite.self_modulate = Color(top_color)

func set_bot_col(bot_color: Color):
	bot_sprite.self_modulate = Color(bot_color)

func set_pip_colors(top_pip_color,bot_pip_color):
	top_sprite.self_modulate = Color(top_pip_color)
	bot_sprite.self_modulate = Color(bot_pip_color)

## TOP/BOTTOM SIDE ADJUSTMENT

func side_emphasis(side):
	if side == "top":
		base_sprite.offset.y = 0
		top_sprite.offset.y = 0
		bot_sprite.offset.y = 0
		rim_sprite.offset.y = 0
	if side == "bot":
		base_sprite.offset.y = -16
		top_sprite.offset.y = -16
		bot_sprite.offset.y = -16
		rim_sprite.offset.y = -16

## ROTATION ADJUSTMENT

func domino_rotation(degrees):
	if degrees == 0:
			rim_sprite.flip_h = false
			rim_sprite.flip_v = false
			if !moving:
				base_sprite.position = Vector2(0,0)
				rim_sprite.position = Vector2(0,0)
			else:
				base_sprite.position = Vector2(-3,-3)
				rim_sprite.position = Vector2(-3,-3)
	elif degrees == 90:
			rim_sprite.flip_h = false
			rim_sprite.flip_v = true
			if !moving:
				base_sprite.position = Vector2(0,1)
				rim_sprite.position = Vector2(0,0)
			else:
				base_sprite.position = Vector2(-3,4)
				rim_sprite.position = Vector2(-3,3)
	elif degrees == 180:
			rim_sprite.flip_h = true
			rim_sprite.flip_v = true
			if !moving:
				base_sprite.position = Vector2(2,1)
				rim_sprite.position = Vector2(0,0)
			else:
				base_sprite.position = Vector2(5,4)
				rim_sprite.position = Vector2(3,3)
	elif degrees == 270:
			rim_sprite.flip_h = true
			rim_sprite.flip_v = false
			if !moving:
				base_sprite.position = Vector2(2,0)
				rim_sprite.position = Vector2(0,0)
			else:
				base_sprite.position = Vector2(5,-3)
				rim_sprite.position = Vector2(3,-3)

## PICKED UP / PUT DOWN ANIMATION TOGGLE

func moving_animation():
	moving = true

func stop_animation():
	moving = false
