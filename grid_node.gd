extends Node2D

@onready var domino_bag: Button = $DominoBag
@onready var score_label: Label = $ScoreLabel
@export var domino_scene: PackedScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

func _process(delta: float) -> void:
	score_label.text = str(GameManager.score)

func _on_domino_bag_pressed() -> void:
	GridManager.start_scoring()
