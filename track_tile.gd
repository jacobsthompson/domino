extends Area2D

@export var track_tile: bool = true
@export var pip_value: int = 0
@export var pip_color: Color = Color("transparent")

func get_pip_value() -> int:
	return pip_value

func get_color_value() -> Color:
	return pip_color

func remove_one_pip():
	pass
