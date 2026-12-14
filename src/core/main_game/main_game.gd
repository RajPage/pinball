class_name MainGame
extends Node
## Main entry point for the game
## Responsible for setting up ther World layers and coordinating high-level systems.

#TODO: Test Level for prototype
const PLAYER_SCENE_UID : String = "uid://gibberish_for_now"

#var player : Player = null
var player = null
#var balls : Array of Balls = []
#var _current_level : BaseLevel = null
var _current_level = null

# Game World root nodes
@onready var level_root  : Node2D = %LevelRoot
@onready var entity_root : Node2D = %EntityRoot
@onready var effect_root : Node2D = %EffectRoot

# UI Root Nodes
@onready var hud_root        : Control = %HudRoot
@onready var pause_root      : Control = %PauseRoot
@onready var transition_root : Control = %TransitionRoot

## Instantiates the player and adds it to the entity layer
# Player = Paddle?
func _init_player() -> void:
	var player_scene : PackedScene = ResourceLoader.load(PLAYER_SCENE_UID) as PackedScene
	if player_scene == null:
		push_error("Could not load player scene: " + PLAYER_SCENE_UID)
		return
	
	player = player_scene.instantiate() # as Player
	if player == null:
		push_error("Loaded player scene does not extend player or DNE: " + PLAYER_SCENE_UID)
		return
	
	entity_root.add_child(player)

## Called for loading a level scene.
## NOTE: The input level_scene must extend BaseLevel
func load_level(level_scene: String) -> void:
	# Make sure this is called during idle time
	_deferred_load_level.call_deferred(level_scene)
	
func _deferred_load_level(level_scene_uid: String) -> void:
	if _current_level != null:
		_current_level.queue_free()
