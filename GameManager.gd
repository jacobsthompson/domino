extends Node2D

@export var money: int = 0
@export var score: int = 0
@export var plays: int = 3
@export var redraws: int = 3

func save_last_score(last_score: int):
	score += last_score
