@tool
extends Node2D

@export_range(0.0, 3.0, 0.05) var flow_speed := 1.1:
	set(value):
		flow_speed = value
		_update_flow()
@export_range(0.0, 0.012, 0.001) var turbulence := 0.006:
	set(value):
		turbulence = value
		_update_flow()
@export var spray_enabled := true:
	set(value):
		spray_enabled = value
		_update_spray()
@export_range(0.0, 1.0, 0.05) var spray_opacity := 0.65:
	set(value):
		spray_opacity = value
		_update_spray()

func _ready() -> void:
	_update_flow()
	_update_spray()

func _update_flow() -> void:
	var sprite := get_node_or_null("Cascade") as Sprite2D
	if sprite != null and sprite.material is ShaderMaterial:
		sprite.material.set_shader_parameter("flow_speed", flow_speed)
		sprite.material.set_shader_parameter("turbulence", turbulence)

func _update_spray() -> void:
	var spray := get_node_or_null("Spray") as Node2D
	if spray == null:
		return
	spray.modulate.a = spray_opacity
	for emitter in spray.get_children():
		if emitter is CPUParticles2D:
			emitter.emitting = spray_enabled
