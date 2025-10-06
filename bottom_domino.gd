extends Area2D

@export var bottom_tile: bool = true
@export var pip_value: int = 0
@export var pip_color: Color = Color("black")

@onready var dom_sprite = get_parent().get_node("DominoSprite")

func set_up_tile(value: int, color: Color):
	pip_value = value
	pip_color = color
	if dom_sprite:
		dom_sprite.set_bot_pip(pip_value)
		dom_sprite.set_bot_col(pip_color)

func get_pip_value() -> int:
	return pip_value

func get_color_value() -> Color:
	return pip_color

func remove_pip(amount: int):
	pip_value -= amount
	if pip_value < 0:
		pip_value = 0
	dom_sprite.set_bot_pip(pip_value)
