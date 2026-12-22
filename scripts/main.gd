extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const CITY_BLOCKS := 6
const BLOCK_SIZE := 34.0
const ROAD_WIDTH := 12.0

var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.seed = 20261222
	_create_environment()
	_create_ground()
	_create_roads()
	_create_city()
	_create_player()

func _create_environment() -> void:
	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.12, 0.27, 0.48)
	sky_material.sky_horizon_color = Color(0.72, 0.78, 0.82)
	sky_material.ground_bottom_color = Color(0.12, 0.14, 0.16)
	sky_material.ground_horizon_color = Color(0.38, 0.42, 0.43)
	environment.sky.sky_material = sky_material
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.65, 0.70, 0.78)
	environment.ambient_light_energy = 0.65
	world_env.environment = environment
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

func _create_ground() -> void:
	var ground := _make_box("Ground", Vector3(0, -0.6, 0), Vector3(260, 1, 260), Color(0.20, 0.25, 0.22), true)
	add_child(ground)

func _create_roads() -> void:
	var road_material := _material(Color(0.075, 0.085, 0.10))
	var line_material := _material(Color(0.88, 0.78, 0.42))
	var sidewalk_material := _material(Color(0.42, 0.44, 0.43))
	var extent := float(CITY_BLOCKS) * BLOCK_SIZE

	for i in range(-CITY_BLOCKS, CITY_BLOCKS + 1):
		var offset := float(i) * BLOCK_SIZE
		_add_visual_box("Road_NS", Vector3(offset, -0.04, 0), Vector3(ROAD_WIDTH, 0.12, extent * 2.0 + BLOCK_SIZE), road_material)
		_add_visual_box("Road_EW", Vector3(0, -0.035, offset), Vector3(extent * 2.0 + BLOCK_SIZE, 0.12, ROAD_WIDTH), road_material)
		_add_visual_box("Sidewalk_NS_A", Vector3(offset - ROAD_WIDTH * 0.58, 0.02, 0), Vector3(1.6, 0.22, extent * 2.0 + BLOCK_SIZE), sidewalk_material)
		_add_visual_box("Sidewalk_NS_B", Vector3(offset + ROAD_WIDTH * 0.58, 0.02, 0), Vector3(1.6, 0.22, extent * 2.0 + BLOCK_SIZE), sidewalk_material)
		_add_visual_box("Sidewalk_EW_A", Vector3(0, 0.02, offset - ROAD_WIDTH * 0.58), Vector3(extent * 2.0 + BLOCK_SIZE, 0.22, 1.6), sidewalk_material)
		_add_visual_box("Sidewalk_EW_B", Vector3(0, 0.02, offset + ROAD_WIDTH * 0.58), Vector3(extent * 2.0 + BLOCK_SIZE, 0.22, 1.6), sidewalk_material)
		_add_visual_box("CenterLine_NS", Vector3(offset, 0.035, 0), Vector3(0.16, 0.025, extent * 2.0), line_material)
		_add_visual_box("CenterLine_EW", Vector3(0, 0.035, offset), Vector3(extent * 2.0, 0.025, 0.16), line_material)

func _create_city() -> void:
	var palettes := [
		Color(0.62, 0.57, 0.48), Color(0.48, 0.54, 0.60),
		Color(0.68, 0.66, 0.60), Color(0.39, 0.45, 0.49),
		Color(0.72, 0.61, 0.48)
	]
	for x in range(-CITY_BLOCKS, CITY_BLOCKS):
		for z in range(-CITY_BLOCKS, CITY_BLOCKS):
			if abs(x) <= 1 and abs(z) <= 1:
				continue
			var center := Vector3((float(x) + 0.5) * BLOCK_SIZE, 0, (float(z) + 0.5) * BLOCK_SIZE)
			if rng.randf() < 0.08:
				_create_park(center)
			else:
				var count := rng.randi_range(1, 3)
				for n in range(count):
					var width := rng.randf_range(8.0, 13.0)
					var depth := rng.randf_range(8.0, 13.0)
					var height := rng.randf_range(9.0, 34.0)
					var local_x := rng.randf_range(-8.0, 8.0)
					var local_z := rng.randf_range(-8.0, 8.0)
					var building := _make_box(
						"Building",
						center + Vector3(local_x, height * 0.5, local_z),
						Vector3(width, height, depth),
						palettes[rng.randi_range(0, palettes.size() - 1)],
						true
					)
					add_child(building)
					_add_windows(building.position, width, height, depth)

func _create_park(center: Vector3) -> void:
	_add_visual_box("Park", center + Vector3(0, 0.1, 0), Vector3(25, 0.3, 25), _material(Color(0.16, 0.34, 0.20)))
	for i in range(8):
		var p := center + Vector3(rng.randf_range(-10, 10), 1.6, rng.randf_range(-10, 10))
		var trunk := _make_box("TreeTrunk", p, Vector3(0.7, 3.2, 0.7), Color(0.25, 0.16, 0.10), false)
		add_child(trunk)
		var crown := _make_box("TreeCrown", p + Vector3(0, 2.2, 0), Vector3(3.2, 3.2, 3.2), Color(0.12, 0.30, 0.15), false)
		add_child(crown)

func _add_windows(pos: Vector3, width: float, height: float, depth: float) -> void:
	var glass := _material(Color(0.12, 0.23, 0.30))
	var floors := int(height / 3.2)
	for floor_index in range(1, floors):
		for side in [-1.0, 1.0]:
			var window := MeshInstance3D.new()
			var mesh := BoxMesh.new()
			mesh.size = Vector3(width * 0.62, 0.85, 0.06)
			window.mesh = mesh
			window.position = pos + Vector3(0, -height * 0.5 + float(floor_index) * 3.0, side * (depth * 0.5 + 0.035))
			window.material_override = glass
			add_child(window)

func _create_player() -> void:
	var player := CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0, 1.5, 0)
	add_child(player)

func _add_visual_box(box_name: String, pos: Vector3, size: Vector3, mat: Material) -> void:
	var box := _make_box(box_name, pos, size, mat, false)
	add_child(box)

func _make_box(box_name: String, pos: Vector3, size: Vector3, color: Color, collision: bool) -> Node3D:
	var root := StaticBody3D.new() if collision else Node3D.new()
	root.name = box_name
	root.position = pos
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.material_override = _material(color)
	root.add_child(mesh_instance)
	if collision:
		var shape_node := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		shape_node.shape = shape
		root.add_child(shape_node)
	return root

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.88
	return mat
