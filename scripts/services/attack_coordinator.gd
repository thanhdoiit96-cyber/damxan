class_name AttackCoordinator
extends Node

@export var gap_s: float = 0.25
var holder: Node
var gap_left: float = 0.0

func _physics_process(delta: float) -> void:
	gap_left = maxf(0.0, gap_left - delta)
	if not is_instance_valid(holder):
		holder = null

func acquire(actor: Node) -> bool:
	if holder == actor:
		return true
	if holder != null or gap_left > 0.0:
		return false
	holder = actor
	return true

func release(actor: Node) -> void:
	if holder == actor:
		holder = null
		gap_left = gap_s

func reset() -> void:
	holder = null
	gap_left = 0.0
