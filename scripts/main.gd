extends Node3D

@export var fighter_scene: PackedScene
var player: CharacterBody3D
var enemy: CharacterBody3D
var camera_rig: Node3D
var status_label: Label
var player_hp: ProgressBar
var enemy_hp: ProgressBar
var selected_style := 0
var selected_stage := 0
var style_names := ["MANW WARRIOR", "VOLT STRIKER", "SHADOW FIGHTER", "CRIMSON DRAGON", "FROST BLADE", "SOLAR GUARDIAN", "VOID REAPER", "EMERALD PHANTOM"]
var style_colors := [Color(0.08, 0.35, 1.0), Color(0.05, 0.95, 0.75), Color(0.72, 0.18, 1.0), Color(0.95, 0.08, 0.12), Color(0.45, 0.82, 1.0), Color(1.0, 0.68, 0.12), Color(0.22, 0.12, 0.38), Color(0.08, 0.78, 0.32)]

func _ready() -> void:
	_apply_mobile_performance_profile()
	status_label = $HUD/Status
	_build_arena()
	player = fighter_scene.instantiate()
	player.position = Vector3(-3, 0, 0)
	player.is_player = true
	player.fighter_name = style_names[selected_style]
	add_child(player)
	player.base_color = style_colors[selected_style]
	_set_fighter_color(player, style_colors[selected_style])
	enemy = fighter_scene.instantiate()
	enemy.position = Vector3(3, 0, -3)
	enemy.is_player = false
	enemy.fighter_name = "RIVAL"
	add_child(enemy)
	_set_fighter_color(enemy, Color(1.0, 0.12, 0.16))
	player.target = enemy
	enemy.target = player
	camera_rig = $CameraRig
	status_label = $HUD/Status
	player_hp = $HUD/PlayerHP
	enemy_hp = $HUD/EnemyHP
	status_label.text = "SOLO BATTLE  •  " + player.fighter_name + "  VS  RIVAL"
	_build_mobile_controls()

func _apply_mobile_performance_profile() -> void:
	# Prioritize stable frame pacing on Android mid-range devices.
	var viewport := get_viewport()
	viewport.msaa_3d = Viewport.MSAA_DISABLED
	viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	var sun := get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if sun:
		sun.shadow_enabled = false
	for fighter_path in ["Player", "Enemy"]:
		var fighter := get_node_or_null(fighter_path)
		if fighter:
			var aura := fighter.get_node_or_null("Aura") as OmniLight3D
			if aura:
				aura.shadow_enabled = false

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.keycode == KEY_T:
		_toggle_transformation()
	elif event.keycode >= KEY_1 and event.keycode <= KEY_3:
		_select_fighter(event.keycode - KEY_1)

func _process(delta: float) -> void:
	if is_instance_valid(player):
		var target_pos := player.global_position + Vector3(0, 3.0, 10.0)
		camera_rig.global_position = camera_rig.global_position.lerp(target_pos, delta * 3.0)
		camera_rig.look_at(player.global_position + Vector3(0, 1.2, 0), Vector3.UP)
	if is_instance_valid(enemy) and is_instance_valid(player):
		player_hp.value = player.health
		enemy_hp.value = enemy.health

func _select_fighter(index: int) -> void:
	if not is_instance_valid(player) or index < 0 or index >= style_names.size():
		return
	selected_style = index
	player.fighter_name = style_names[index]
	player.base_color = style_colors[index]
	_set_fighter_color(player, style_colors[index])
	if player.transformed:
		player.transformed = false
		player.move_speed = 8.0
		player.boost_speed = 15.0
	status_label.text = "FIGHTER SELECTED: " + style_names[index]

func _toggle_transformation() -> void:
	if not is_instance_valid(player):
		return
	player.transform_fighter()
	status_label.text = player.fighter_name + ("  •  TRANSFORMED!" if player.transformed else "  •  NORMAL FORM")

func _set_fighter_color(fighter: Node3D, tint: Color) -> void:
	if fighter.has_method("set_fighter_tint"):
		fighter.set_fighter_tint(tint)
	var body_mesh := fighter.get_node_or_null("BodyMesh") as MeshInstance3D
	if body_mesh:
		var material := StandardMaterial3D.new()
		material.albedo_color = tint
		material.metallic = 0.18
		material.roughness = 0.32
		material.emission_enabled = true
		material.emission = tint * 0.18
		body_mesh.material_override = material
	var aura := fighter.get_node_or_null("Aura") as OmniLight3D
	if aura:
		aura.shadow_enabled = false
		aura.light_color = tint

func _build_arena() -> void:
	_build_namek_stage()

func _clear_stage() -> void:
	var arena := get_node_or_null("Arena")
	if arena:
		for child in arena.get_children():
			child.queue_free()

func _stage_material(color: Color, emission: Color = Color.BLACK) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.82
	if emission != Color.BLACK:
		mat.emission_enabled = true
		mat.emission = emission
		mat.emission_energy_multiplier = 0.6
	return mat

func _add_stage_box(parent: Node3D, pos: Vector3, size: Vector3, material: Material) -> void:
	var mesh := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = size
	mesh.mesh = shape
	mesh.position = pos
	mesh.material_override = material
	parent.add_child(mesh)

func _add_stage_sphere(parent: Node3D, pos: Vector3, scale_value: Vector3, material: Material) -> void:
	var mesh := MeshInstance3D.new()
	var shape := SphereMesh.new()
	mesh.mesh = shape
	mesh.position = pos
	mesh.scale = scale_value
	mesh.material_override = material
	parent.add_child(mesh)

func _build_namek_stage() -> void:
	_clear_stage()
	var arena: Node3D = $Arena
	var water := MeshInstance3D.new()
	var water_mesh := PlaneMesh.new()
	water_mesh.size = Vector2(180, 180)
	water.mesh = water_mesh
	water.position.y = -0.18
	water.material_override = _stage_material(Color(0.025, 0.36, 0.42), Color(0.01, 0.12, 0.16))
	arena.add_child(water)
	var island_mat := _stage_material(Color(0.55, 0.68, 0.32))
	var rock_mat := _stage_material(Color(0.34, 0.48, 0.22))
	var ground := MeshInstance3D.new()
	var ground_mesh := CylinderMesh.new()
	ground_mesh.top_radius = 17.0
	ground_mesh.bottom_radius = 19.0
	ground_mesh.height = 1.2
	ground.mesh = ground_mesh
	ground.position.y = -0.65
	ground.material_override = island_mat
	arena.add_child(ground)
	for i in range(13):
		var angle := TAU * float(i) / 13.0
		var rock := MeshInstance3D.new()
		var rock_mesh := CylinderMesh.new()
		rock_mesh.top_radius = randf_range(0.8, 2.0)
		rock_mesh.bottom_radius = randf_range(1.2, 2.5)
		rock_mesh.height = randf_range(1.8, 5.5)
		rock.mesh = rock_mesh
		rock.position = Vector3(cos(angle) * randf_range(18, 27), rock_mesh.height * 0.35 - 0.3, sin(angle) * randf_range(18, 27))
		rock.material_override = rock_mat
		arena.add_child(rock)
	for i in range(7):
		var tree_pos := Vector3(randf_range(-13, 13), 0, randf_range(-13, 13))
		if Vector2(tree_pos.x, tree_pos.z).length() < 5.5:
			continue
		_add_stage_box(arena, tree_pos + Vector3(0, 1.0, 0), Vector3(0.45, 2.0, 0.45), _stage_material(Color(0.3, 0.2, 0.1)))
		_add_stage_sphere(arena, tree_pos + Vector3(0, 2.8, 0), Vector3(1.3, 1.7, 1.3), _stage_material(Color(0.18, 0.55, 0.22)))
	_add_stage_sphere(arena, Vector3(-38, 24, -65), Vector3(10, 10, 10), _stage_material(Color(0.55, 0.76, 0.32)))
	var floor_body := StaticBody3D.new()
	var floor_shape := CollisionShape3D.new()
	var floor_collision := CylinderShape3D.new()
	floor_collision.radius = 17.0
	floor_collision.height = 1.2
	floor_shape.shape = floor_collision
	floor_shape.position.y = -0.65
	floor_body.add_child(floor_shape)
	arena.add_child(floor_body)
	_set_stage_lighting(Color(0.42, 0.72, 0.76), Color(0.8, 0.92, 0.7))
	status_label.text = "PLANET NAMEK  •  BATTLE ZONE"

func _build_tournament_stage() -> void:
	_clear_stage()
	var arena: Node3D = $Arena
	_add_stage_box(arena, Vector3(0, -0.45, 0), Vector3(24, 0.9, 24), _stage_material(Color(0.78, 0.72, 0.56)))
	_add_stage_box(arena, Vector3(0, -0.98, 0), Vector3(28, 0.2, 28), _stage_material(Color(0.22, 0.2, 0.18)))
	for x in [-10.0, 10.0]:
		for z in [-10.0, 10.0]:
			_add_stage_box(arena, Vector3(x, 1.2, z), Vector3(0.7, 3.2, 0.7), _stage_material(Color(0.85, 0.8, 0.65)))
	_set_stage_lighting(Color(0.42, 0.62, 0.82), Color(0.95, 0.82, 0.62))
	status_label.text = "WORLD MARTIAL ARTS TOURNAMENT"

func _build_destroyed_city_stage() -> void:
	_clear_stage()
	var arena: Node3D = $Arena
	_add_stage_box(arena, Vector3(0, -0.55, 0), Vector3(80, 1, 80), _stage_material(Color(0.22, 0.22, 0.25)))
	for i in range(22):
		var x := randf_range(-32, 32)
		var z := randf_range(-32, 32)
		var h := randf_range(3.0, 15.0)
		_add_stage_box(arena, Vector3(x, h * 0.5, z), Vector3(randf_range(2.0, 5.0), h, randf_range(2.0, 5.0)), _stage_material(Color(0.28, 0.29, 0.33)))
	_set_stage_lighting(Color(0.22, 0.25, 0.36), Color(0.5, 0.12, 0.1))
	status_label.text = "DESTROYED CITY  •  SURVIVAL"

func _set_stage_lighting(sky_color: Color, light_color: Color) -> void:
	var env_node := get_node_or_null("WorldEnvironment") as WorldEnvironment
	if env_node and env_node.environment:
		env_node.environment.background_mode = Environment.BG_SKY
		var sky := Sky.new()
		var sky_mat := ProceduralSkyMaterial.new()
		sky_mat.sky_top_color = sky_color.darkened(0.28)
		sky_mat.sky_horizon_color = sky_color
		sky_mat.ground_bottom_color = sky_color.darkened(0.55)
		sky_mat.ground_horizon_color = sky_color.darkened(0.25)
		sky.sky_material = sky_mat
		env_node.environment.sky = sky
	var sun := get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if sun:
		sun.light_color = light_color
func _build_mobile_controls() -> void:
	var layer := $HUD
	var controls := [
		{"text":"◀", "action":"move_left", "x":0.055, "y":0.82, "w":0.075, "h":0.105},
		{"text":"▶", "action":"move_right", "x":0.205, "y":0.82, "w":0.075, "h":0.105},
		{"text":"▲", "action":"move_forward", "x":0.13, "y":0.70, "w":0.075, "h":0.105},
		{"text":"▼", "action":"move_back", "x":0.13, "y":0.90, "w":0.075, "h":0.09},
		{"text":"FLY +", "action":"fly_up", "x":0.33, "y":0.73, "w":0.09, "h":0.09},
		{"text":"FLY -", "action":"fly_down", "x":0.33, "y":0.85, "w":0.09, "h":0.09},
		{"text":"BOOST", "action":"boost", "x":0.73, "y":0.88, "w":0.10, "h":0.09},
		{"text":"HIT", "action":"attack", "x":0.84, "y":0.78, "w":0.11, "h":0.13},
		{"text":"KI BLAST", "action":"blast", "x":0.86, "y":0.60, "w":0.12, "h":0.13},
		{"text":"TRANSFORM", "action":"transform", "x":0.70, "y":0.59, "w":0.14, "h":0.09},
		{"text":"NEXT MAP", "action":"next_stage", "x":0.43, "y":0.04, "w":0.14, "h":0.075}
	]
	for item in controls:
		var button := Button.new()
		button.text = item.text
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_font_size_override("font_size", 16)
		button.modulate = Color(1, 1, 1, 0.9)
		button.set_meta("layout", item)
		if item.action == "transform":
			button.pressed.connect(_toggle_transformation)
		elif item.action == "next_stage":
			button.pressed.connect(_cycle_stage)
		else:
			var action_name: String = item.action
			button.button_down.connect(func(): Input.action_press(action_name))
			button.button_up.connect(func(): Input.action_release(action_name))
		layer.add_child(button)
	_layout_mobile_controls()
	get_viewport().size_changed.connect(_layout_mobile_controls)

func _layout_mobile_controls() -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	for child in $HUD.get_children():
		if child is Button and child.has_meta("layout"):
			var item: Dictionary = child.get_meta("layout")
			child.position = Vector2(viewport_size.x * item.x, viewport_size.y * item.y)
			child.size = Vector2(viewport_size.x * item.w, viewport_size.y * item.h)

func _cycle_stage() -> void:
	selected_stage = (selected_stage + 1) % 3
	if selected_stage == 0:
		_build_namek_stage()
	elif selected_stage == 1:
		_build_tournament_stage()
	else:
		_build_destroyed_city_stage()
