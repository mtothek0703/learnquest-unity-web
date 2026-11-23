extends Node3D
## Curated Kenney CC0 futuristic set dressing. These are REAL pre-modelled
## glTF meshes with their source materials, never replacement BoxMeshes.
## File source: https://kenney.nl/assets/space-kit (Creative Commons CC0).
## An asset download is pinned by git-blob hashes in tools/ci/.
## If offline assets are missing, base adventure still remains playable.
const VENDOR := "res://assets/vendor/kenney_space_kit/"
var imported_asset_count := 0
var artistic_fidelity: String = "base"

func _ready() -> void:
    name = "NeonCityArtistEnvironment"
    # Silhouette layers: detailed structures around the upper rooftop.
    # All props are deliberately visual only, collision = none. They do not
    # alter the existing player control, quests, robot attack or runner HUD.
    _model("EastHangar", "hangar-largea", Vector3(12.6, -0.55, 4.6), 5.8, -18.0)
    _model("WestHangar", "hangar-smalla", Vector3(-12.8, -0.55, -4.8), 4.7, 18.0)
    _model("BridgeGate", "gate-complex", Vector3(0.0, 0.0, -8.85), 4.1, 0.0)
    _model("WestRelay", "satellitedish-detailed", Vector3(-7.35, 0.0, -7.2), 2.25, 40.0)
    _model("WestSignal", "machine-wireless", Vector3(-7.2, 0.0, 1.9), 1.8, -25.0)
    _model("EastPowerCore", "machine-generator", Vector3(7.2, 0.0, 2.5), 2.1, 15.0)
    _model("EasternRoofGuard", "turret-single", Vector3(13.1, 1.1, 1.2), 1.8, 25.0)
    var scout := _model("FlyingScout", "craft-speedera", Vector3(8.5, 7.0, -9.9), 3.3, 18.0)
    if scout != null:
        scout.rotation_degrees.z = -9.0
    _sign("Hangar01", "NOVA BAY", Vector3(12.1, 3.65, 3.2), Color("#86fff3"))
    _sign("LandingPad", "CITY TRANSIT", Vector3(-10.0, 2.3, -5.3), Color("#ff9bdc"))
    artistic_fidelity = "Kenney CC0 imported" if imported_asset_count >= 8 else "base"

func _model(title: String, file: String, place: Vector3, width: float, yaw: float) -> Node3D:
    var asset_path := VENDOR + file + ".glb"
    if not ResourceLoader.exists(asset_path):
        return null
    var packed := load(asset_path) as PackedScene
    if packed == null:
        push_warning("Artist asset could not load: " + file)
        return null
    var source := packed.instantiate() as Node3D
    if source == null:
        return null
    var bounds := _bounds(source, Transform3D.IDENTITY)
    var length := maxf(bounds.size.x, maxf(bounds.size.y, bounds.size.z))
    if length < 0.05:
        source.queue_free()
        return null
    var factor := width / length
    var center := bounds.position + bounds.size * 0.5
    var anchor := Node3D.new()
    anchor.name = title
    anchor.position = place
    anchor.rotation_degrees.y = yaw
    source.name = "KenneyArtMesh"
    source.scale = Vector3.ONE * factor
    source.position = Vector3(-center.x * factor, -bounds.position.y * factor, -center.z * factor)
    anchor.add_child(source)
    add_child(anchor)
    imported_asset_count += 1
    return anchor

func _bounds(node: Node3D, parent: Transform3D) -> AABB:
    var transform := parent * node.transform
    var result := AABB()
    var found := false
    if node is MeshInstance3D:
        var mesh_node := node as MeshInstance3D
        if mesh_node.mesh != null:
            result = transform * mesh_node.mesh.get_aabb()
            found = true
    for child in node.get_children():
        if child is Node3D:
            var box := _bounds(child as Node3D, transform)
            if box.size.length_squared() > 0.00001:
                result = result.merge(box) if found else box
                found = true
    return result if found else AABB()

func _sign(title: String, words: String, place: Vector3, tint: Color) -> void:
    var text := Label3D.new()
    text.name = title
    text.text = words
    text.font_size = 52
    text.pixel_size = 0.009
    text.outline_size = 10
    text.modulate = tint
    text.outline_modulate = Color("#08152a")
    text.position = place
    add_child(text)
