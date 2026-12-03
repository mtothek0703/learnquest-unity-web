extends Node3D
## Visual-only actor lighting and grounded shadow for the Neon City walk hero.
## No collision, movement changes, extra renderer passes or camera replacement.
## Built to remain legible on iPhone landscape under Godot Compatibility.
const ContactShadowShader = preload("res://adventure/neon_hero_contact_shadow.gdshader")
var actor: CharacterBody3D
var contact_shadow: MeshInstance3D
var contact_material: ShaderMaterial

func _ready() -> void:
    name = "NeonHeroPortraitLighting"
    var cool_key := OmniLight3D.new()
    cool_key.name = "SoftCyanPortraitKey"
    cool_key.position = Vector3(-1.15, 1.45, 0.8)
    cool_key.light_color = Color("#98e4ff")
    cool_key.light_energy = 0.72
    cool_key.omni_range = 3.45
    cool_key.shadow_enabled = false
    add_child(cool_key)
    var warm_rim := OmniLight3D.new()
    warm_rim.name = "PinkShoulderRim"
    warm_rim.position = Vector3(0.95, 1.45, -1.05)
    warm_rim.light_color = Color("#e9a1f2")
    warm_rim.light_energy = 0.66
    warm_rim.omni_range = 2.75
    warm_rim.shadow_enabled = false
    add_child(warm_rim)
    contact_shadow = MeshInstance3D.new()
    contact_shadow.name = "SoftGroundContactShadow"
    var disk := PlaneMesh.new()
    disk.size = Vector2(1.40, 1.05)
    contact_shadow.mesh = disk
    contact_material = ShaderMaterial.new()
    contact_material.shader = ContactShadowShader
    contact_shadow.material_override = contact_material
    contact_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    contact_shadow.visible = false
    add_child(contact_shadow)
    set_physics_process(true)

func _physics_process(_delta: float) -> void:
    if not is_instance_valid(actor):
        return
    global_position = actor.global_position
    # Ground contact must follow real elevated platforms, not guessed floor Y.
    # A single ray is cheaper than an additional shadow-map cascade on WebGL.
    var origin := actor.global_position + Vector3.UP * 0.16
    var target := actor.global_position + Vector3.DOWN * 5.0
    var ray := PhysicsRayQueryParameters3D.create(origin, target)
    ray.exclude = [actor.get_rid()]
    var floor_hit := get_world_3d().direct_space_state.intersect_ray(ray)
    contact_shadow.visible = not floor_hit.is_empty()
    if floor_hit.is_empty():
        return
    contact_shadow.global_position = (floor_hit["position"] as Vector3) + Vector3.UP * 0.024
    var air_distance := maxf(0.0, actor.global_position.y - float((floor_hit["position"] as Vector3).y) - 0.9)
    contact_material.set_shader_parameter("strength", clampf(0.34 - air_distance * 0.09, 0.10, 0.34))
    var size_factor := 1.0 + minf(0.22, air_distance * 0.10)
    contact_shadow.scale = Vector3(size_factor, 1.0, size_factor)
